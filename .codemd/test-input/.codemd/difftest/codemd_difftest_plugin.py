"""Codemd differential-test recorder: a pytest plugin.

Loaded with ``-p codemd_difftest_plugin`` by scripts/codemd-difftest.py, once
in the pre-change tree and once in the post-change tree. It watches a fixed
list of functions (CODEMD_DIFFTEST_WATCH) and records, for every call made
while the real test suite runs: which test made it, its call number within
that test, the normalized arguments, and the normalized return value (or the
exception it raised). For the receiver (``self``) and every mutable argument
it also records the state before and after the call (``pre`` / ``post``), so a
method that only changes its object or an argument shows up as well. The engine then matches the two recordings on
(test, function, call number) and diffs them.

Functions are matched by code location (file relative to the tree root plus
qualified name), not by patching module attributes, so methods and
``from x import f`` aliases are caught without touching analyzed source.

Values are normalized so two runs of the same code compare equal: memory
addresses are stripped, sets and dict keys are sorted, objects are reduced
to their type plus public attributes, and everything is depth/size capped.
"""
import dis
import inspect
import json
import os
import re
import sys
import threading

import pytest

_WATCH = json.loads(os.environ.get("CODEMD_DIFFTEST_WATCH", "[]") or "[]")
_OUT = os.environ.get("CODEMD_DIFFTEST_OUT", "")
_ROOT = os.path.normcase(os.path.realpath(os.environ.get("CODEMD_DIFFTEST_ROOT", os.getcwd())))

MAX_CALLS_PER_TEST = 50
MAX_RECORDS = 20000
MAX_DEPTH = 4
MAX_ITEMS = 30
MAX_STR = 400
MAX_VALUE_CHARS = 3000
MAX_FAILURES = 50
MAX_FAILURE_CHARS = 4000

_ADDR_RE = re.compile(r" at 0x[0-9a-fA-F]+")


def _root_pattern(root):
    # The two trees live at different paths, and tracebacks or file paths
    # inside values embed them — raw, \-escaped (repr) and / forms.
    real = os.path.realpath(root)
    forms = {real, real.replace("\\", "\\\\"), real.replace("\\", "/")}
    return re.compile("|".join(re.escape(f) for f in sorted(forms, key=len, reverse=True) if f), re.IGNORECASE)


_ROOT_RE = _root_pattern(_ROOT)


def _clean(text):
    return _ROOT_RE.sub("<root>", _ADDR_RE.sub("", text))
_GEN_FLAGS = inspect.CO_GENERATOR | inspect.CO_ASYNC_GENERATOR
_CORO_FLAGS = inspect.CO_COROUTINE | inspect.CO_ITERABLE_COROUTINE
_SUSPEND_OPS = {"YIELD_VALUE", "YIELD_FROM", "SEND"}

_by_path = {}
for _entry in _WATCH:
    _path = os.path.normcase(str(_entry.get("path", "")).replace("/", os.sep))
    _by_path.setdefault(_path, []).append(_entry)

# Changed lines of this tree ({path: [line, ...]}): which of them the tests
# actually ran tells whether they reached the change at all.
_LINES = {
    os.path.normcase(str(p).replace("/", os.sep)): set(int(n) for n in lines)
    for p, lines in (json.loads(os.environ.get("CODEMD_DIFFTEST_LINES", "{}") or "{}")).items()
}
_hits = {}

_code_cache = {}
_frames = {}
_records = []
_counters = {}
_outcomes = {}
_collect_errors = {}
_failures = {}
_outside = {}
_lock = threading.Lock()
_current_test = "<collect>"


def _match(code):
    """(watch entry or None, (rel path, changed lines) or None) for a code object."""
    try:
        return _code_cache[code]
    except KeyError:
        pass
    found = None
    lines = None
    filename = code.co_filename
    if filename and not filename.startswith("<"):
        real = os.path.normcase(os.path.realpath(filename))
        rel = os.path.relpath(real, _ROOT) if real.startswith(_ROOT) else None
        qualname = getattr(code, "co_qualname", None)
        if rel and rel in _LINES:
            lines = (rel.replace(os.sep, "/"), _LINES[rel])
        candidates = _by_path.get(rel, []) if rel else []
        for entry in candidates:
            want = str(entry.get("qualname", ""))
            if qualname is not None:
                if qualname == want:
                    found = entry
                    break
            elif code.co_name == want.rsplit(".", 1)[-1]:
                found = entry
                break
        if found is None and rel is None:
            # Same module loaded from outside this tree (site-packages, an
            # editable install of the real repo): the recording for this
            # tree would silently be empty, so remember why.
            for path, entries in _by_path.items():
                if real.endswith(os.sep + path):
                    for entry in entries:
                        want = str(entry.get("qualname", ""))
                        if (qualname or code.co_name) in (want, want.rsplit(".", 1)[-1]):
                            _outside.setdefault(entry["id"], real)
    _code_cache[code] = (found, lines)
    return found, lines


def _hit(lines, lineno):
    if lineno in lines[1]:
        _hits.setdefault(lines[0], set()).add(lineno)


def _type_name(value):
    cls = value if isinstance(value, type) else type(value)
    return f"{getattr(cls, '__module__', '?')}.{getattr(cls, '__qualname__', cls.__name__)}"


def _norm(value, depth=0):
    try:
        if value is None or isinstance(value, (bool, int)):
            return value
        if isinstance(value, float):
            return float(f"{value:.9g}")
        if isinstance(value, str):
            value = _clean(value)
            return value if len(value) <= MAX_STR else value[:MAX_STR] + "…"
        if isinstance(value, (bytes, bytearray)):
            return {"__bytes__": bytes(value[:MAX_STR]).hex(), "len": len(value)}
        if depth >= MAX_DEPTH:
            return f"<{_type_name(value)}>"
        if isinstance(value, BaseException):
            return {"__exc__": _type_name(value), "msg": _clean(str(value))[:MAX_STR]}
        if isinstance(value, dict):
            # Keys are cleaned like values: a key such as a function object
            # (a dependency cache) would otherwise carry its memory address.
            items = sorted(((_clean(str(k)), v) for k, v in value.items()), key=lambda kv: kv[0])
            out = {k: _norm(v, depth + 1) for k, v in items[:MAX_ITEMS]}
            if len(items) > MAX_ITEMS:
                out["…"] = len(items)
            return out
        if isinstance(value, (list, tuple)):
            out = [_norm(v, depth + 1) for v in value[:MAX_ITEMS]]
            if len(value) > MAX_ITEMS:
                out.append(f"…{len(value)}")
            return out
        if isinstance(value, (set, frozenset)):
            return sorted((json.dumps(_norm(v, depth + 1), sort_keys=True, default=str) for v in value), key=str)[:MAX_ITEMS]
        if isinstance(value, type) or inspect.isroutine(value) or inspect.ismodule(value):
            return f"<{getattr(value, '__module__', '')}.{getattr(value, '__qualname__', getattr(value, '__name__', '?'))}>"
        enum_value = getattr(value, "_value_", None)
        if enum_value is not None and hasattr(type(value), "__members__"):
            return f"{_type_name(value)}.{getattr(value, '_name_', enum_value)}"
        dump = getattr(value, "model_dump", None)
        if callable(dump) and not isinstance(value, type):
            return {"__type__": _type_name(value), "data": _norm(dump(), depth + 1)}
        fields = getattr(value, "__dataclass_fields__", None)
        if isinstance(fields, dict):
            return {"__type__": _type_name(value), **{name: _norm(getattr(value, name, None), depth + 1) for name in list(fields)[:MAX_ITEMS]}}
        attrs = getattr(value, "__dict__", None)
        if isinstance(attrs, dict):
            public = {k: v for k, v in attrs.items() if not k.startswith("_")}
            return {"__type__": _type_name(value), **{k: _norm(v, depth + 1) for k, v in sorted(public.items())[:MAX_ITEMS]}}
        return _clean(repr(value))[:MAX_STR]
    except Exception as exc:  # A value that can't be inspected must never break the test run.
        return f"<unreadable {type(value).__name__}: {type(exc).__name__}>"


def _capped(value):
    text = json.dumps(value, sort_keys=True, default=str)
    return value if len(text) <= MAX_VALUE_CHARS else {"__truncated__": text[:MAX_VALUE_CHARS]}


def _call_args(frame):
    code = frame.f_code
    count = code.co_argcount + code.co_kwonlyargcount
    names = list(code.co_varnames[:count])
    if code.co_flags & inspect.CO_VARARGS:
        names.append(code.co_varnames[count])
        count += 1
    if code.co_flags & inspect.CO_VARKEYWORDS:
        names.append(code.co_varnames[count])
    args = {}
    for index, name in enumerate(names):
        value = frame.f_locals.get(name)
        # The receiver of a method is identified by type only: its full state
        # is usually large framework plumbing, and a change in it shows up
        # in the return value anyway.
        args[name] = f"<{_type_name(value)}>" if index == 0 and name in ("self", "cls") else _norm(value)
    return _capped(args)


_IMMUTABLE = (type(None), bool, int, float, complex, str, bytes, tuple, frozenset, range)


def _state_targets(frame):
    """The objects a call can change in place: the receiver (self, not cls)
    and every argument that is mutable. (name, object) pairs; references are
    kept so the state after the call is read from the same objects even when
    the function rebinds the parameter name."""
    code = frame.f_code
    count = code.co_argcount + code.co_kwonlyargcount
    targets = []
    for index, name in enumerate(code.co_varnames[:count]):
        value = frame.f_locals.get(name)
        if index == 0 and name == "cls":
            continue
        if isinstance(value, _IMMUTABLE) or isinstance(value, type) or inspect.isroutine(value) or inspect.ismodule(value):
            continue
        if index == 0 and name == "self":
            targets.append((name, value))
        elif isinstance(value, (dict, list, set, bytearray)) or isinstance(getattr(value, "__dict__", None), dict):
            targets.append((name, value))
        if len(targets) >= 6:
            break
    return targets


def _state_of(name, value):
    # The receiver's own private fields (one level) are its state too: a
    # method that sets self._x is a change the caller can observe later.
    if name == "self":
        attrs = getattr(value, "__dict__", None)
        if isinstance(attrs, dict):
            fields = {k: v for k, v in attrs.items() if not k.startswith("__")}
            return {k: _norm(v, 1) for k, v in sorted(fields.items())[:MAX_ITEMS]}
    return _norm(value)


def _snapshot(targets):
    try:
        return _capped({name: _state_of(name, value) for name, value in targets})
    except Exception as exc:  # Reading state must never break the test run.
        return {"__unreadable__": type(exc).__name__}


def _suspended(frame):
    try:
        return dis.opname[frame.f_code.co_code[frame.f_lasti]] in _SUSPEND_OPS
    except Exception:
        return False


def _finish(state, frame, value):
    code = frame.f_code
    # An exception leaving through an await/yield also stops on that
    # instruction: with one pending, this is the call ending, not a pause.
    if code.co_flags & (_GEN_FLAGS | _CORO_FLAGS) and state["pending_exc"] is None and _suspended(frame):
        # A yield (generator) or an await (coroutine) — not the call's end.
        if code.co_flags & _GEN_FLAGS and len(state["yields"]) < MAX_ITEMS:
            state["yields"].append(_norm(value))
        state["pending_exc"] = None
        return
    _frames.pop(id(frame), None)
    record = state["record"]
    if record is None:
        return
    if state.get("targets"):
        record["post"] = _snapshot(state["targets"])
    exc = state["pending_exc"]
    if exc is not None:
        record["exc"] = {"type": _type_name(exc[0]), "msg": _clean(str(exc[1]))[:MAX_STR]}
    elif code.co_flags & _GEN_FLAGS:
        record["ret"] = _capped({"yields": state["yields"], "return": _norm(value)})
    else:
        record["ret"] = _capped(_norm(value))
    with _lock:
        if len(_records) < MAX_RECORDS:
            _records.append(record)


def _global_trace(frame, event, arg):
    if event != "call":
        return None
    entry, lines = _match(frame.f_code)
    if entry is None:
        if lines is None:
            return None

        def _lines_only(frm, ev, payload):
            if ev == "line":
                _hit(lines, frm.f_lineno)
            return _lines_only

        return _lines_only
    state = _frames.get(id(frame))
    if state is None or state["frame"] is not frame:
        test = _current_test
        with _lock:
            key = (test, entry["id"])
            number = _counters.get(key, 0)
            _counters[key] = number + 1
        record = None
        targets = []
        if number < MAX_CALLS_PER_TEST:
            record = {"t": test, "w": entry["id"], "n": number, "args": _call_args(frame), "ret": None, "exc": None}
            targets = _state_targets(frame)
            if targets:
                record["pre"] = _snapshot(targets)
        state = {"frame": frame, "record": record, "pending_exc": None, "yields": [], "targets": targets}
        _frames[id(frame)] = state

    resumable = bool(frame.f_code.co_flags & (_GEN_FLAGS | _CORO_FLAGS))

    def _local(frm, ev, payload):
        if ev == "exception":
            # An awaited/yielded-from object finishing raises StopIteration
            # inside this frame, and with nothing after it on the same line
            # no "line" event clears it. It can never leave a generator or
            # coroutine (PEP 479 turns that into RuntimeError), so it is not
            # this call's outcome.
            if resumable and issubclass(payload[0], (StopIteration, StopAsyncIteration)):
                return _local
            state["pending_exc"] = (payload[0], payload[1])
        elif ev == "line":
            state["pending_exc"] = None
            if lines is not None:
                _hit(lines, frm.f_lineno)
        elif ev == "return":
            _finish(state, frm, payload)
        return _local

    return _local


def _write():
    if not _OUT:
        return
    with open(_OUT, "w", encoding="utf-8") as f:
        for record in _records:
            f.write(json.dumps(record, sort_keys=True, default=str) + "\n")
    with open(_OUT + ".meta.json", "w", encoding="utf-8") as f:
        json.dump({
            "outcomes": _outcomes,
            "collection_errors": _collect_errors,
            "failures": _failures,
            "imported_outside": _outside,
            "lines_hit": {path: sorted(hit) for path, hit in _hits.items()},
            "python": sys.version.split()[0],
            "truncated": len(_records) >= MAX_RECORDS,
        }, f, sort_keys=True)


def pytest_configure(config):
    if _WATCH or _LINES:
        sys.settrace(_global_trace)
        threading.settrace(_global_trace)


def pytest_runtest_logstart(nodeid, location):
    global _current_test
    _current_test = nodeid


def pytest_runtest_logreport(report):
    if report.when == "call" or report.outcome != "passed":
        previous = _outcomes.get(report.nodeid)
        if previous in (None, "passed"):
            _outcomes[report.nodeid] = report.outcome


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_makereport(item, call):
    # The run uses --tb=line, so the report's own text is one line; keep a
    # short traceback of each failing test (the assertion and the code it
    # went through) for the Coding Agent judging whether it is a bug.
    outcome = yield
    if call.excinfo is None or item.nodeid in _failures or len(_failures) >= MAX_FAILURES:
        return
    try:
        if not outcome.get_result().failed:
            return
        text = str(call.excinfo.getrepr(style="short", chain=True))
    except Exception as exc:  # Never let the recorder break the test run.
        text = f"{call.excinfo.typename}: {call.excinfo.value} (traceback unavailable: {type(exc).__name__})"
    text = _clean(text)
    _failures[item.nodeid] = text if len(text) <= MAX_FAILURE_CHARS else "…" + text[-MAX_FAILURE_CHARS:]


def _collect_error_line(longrepr):
    """The exception line of a collection failure ("ModuleNotFoundError: No
    module named 'x'"), not the whole traceback."""
    lines = [line.strip() for line in str(longrepr or "").splitlines() if line.strip()]
    marked = [line[1:].strip() for line in lines if line.startswith("E ")]
    return (marked[-1] if marked else lines[-1] if lines else "could not be collected")[:500]


def pytest_collectreport(report):
    # A file or folder that failed to import (pytest runs on with
    # --continue-on-collection-errors); the engine decides whether that was
    # expected (a test that needs the change) or a setup problem.
    if report.failed and report.nodeid:
        _collect_errors[report.nodeid] = _collect_error_line(report.longrepr)


def pytest_runtest_logfinish(nodeid, location):
    global _current_test
    _current_test = "<between-tests>"


def pytest_unconfigure(config):
    sys.settrace(None)
    threading.settrace(None)
    _write()
