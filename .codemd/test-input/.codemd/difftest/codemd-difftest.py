"""Codemd differential test (Python): old vs. new behavior on real test inputs.

Builds a complete pre-change tree (``git archive <base>``) next to the
post-change tree, runs the same test files in both with
codemd_difftest_plugin recording every call to the watched functions, then
matches the two recordings on (test, function, call number) and reports
what changed:

  * output   — same inputs, different return value / exception: a behavior
               change in this function (or something it calls).
  * state    — same inputs and result, but the call left its receiver
               (self) or a mutable argument in a different state.
  * input    — the function was called with different arguments: the change
               is upstream of it.
  * only_old / only_new — the call happened in one tree only: control flow
               changed (or a test could not run in one tree).

Tests with an output difference are re-run once in the new tree; a value
that differs between two runs of the same code is reported as flaky and not
as a change.

Both trees must be disposable: the engine copies test files between them so
the same test drives both (the pre-change version of a test file when it
exists, since it describes the old contract). Never point --new-tree at a
working copy you care about; the extension always passes an isolated clone.

Writes <work>/result.json and prints ``CODEMD_DIFFTEST_RESULT <path>``.
"""
import argparse
import difflib
import json
import os
import re
import shutil
import subprocess
import sys
import tarfile
import time

PLUGIN_DIR = os.path.dirname(os.path.abspath(__file__))
MAX_EXAMPLES = 5
MAX_PATTERNS = 8
MAX_PATHS = 4
MAX_RERUN_NODES = 30


def log(message):
    print(message, flush=True)


def extract_tree(repo, ref, dest):
    os.makedirs(dest, exist_ok=True)
    archive = dest.rstrip("/\\") + ".tar"
    result = subprocess.run(
        ["git", "-c", "core.longpaths=true", "archive", "--format=tar", "-o", archive, ref],
        cwd=repo, capture_output=True, text=True,
    )
    if result.returncode != 0:
        raise RuntimeError(f"git archive {ref} failed: {result.stderr.strip()}")
    with tarfile.open(archive) as tar:
        if hasattr(tarfile, "data_filter"):
            tar.extractall(dest, filter="data")
        else:
            tar.extractall(dest)
    os.remove(archive)


def _copy(src, dest):
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    shutil.copyfile(src, dest)


def _same_file(a, b):
    with open(a, "rb") as fa, open(b, "rb") as fb:
        return fa.read().replace(b"\r\n", b"\n") == fb.read().replace(b"\r\n", b"\n")


def _copy_conftests(rel, dest_tree, source_tree):
    """A test that only exists after the change (a Codemd probe, a test the
    change added) may rely on conftest.py files from its own folders; give
    the old tree the same ones where it has none."""
    folder = os.path.dirname(rel)
    while True:
        conftest = os.path.join(folder, "conftest.py")
        source = os.path.join(source_tree, conftest)
        if os.path.isfile(source) and not os.path.isfile(os.path.join(dest_tree, conftest)):
            _copy(source, os.path.join(dest_tree, conftest))
        if not folder:
            break
        folder = os.path.dirname(folder)


def align_test_files(tests, old_tree, new_tree, extra_root=""):
    """Puts the same test files in both trees so the same tests drive both.

    A test file that exists before the change runs in its pre-change form
    (the old contract). When the change also edited it, the post-change
    version runs too, in both trees, under a second name: tests added with a
    change are often the only ones that reach the changed code, and running
    them against the old code (import errors there are tolerated — those
    calls just show up as "only after") is what exposes the difference.
    A test in neither tree (a Codemd probe under .codemd/, which git never
    archives) is copied from extra_root into both.
    Returns (pytest targets, notes).
    """
    notes = []
    usable = []
    for rel in tests:
        old_path = os.path.join(old_tree, rel)
        new_path = os.path.join(new_tree, rel)
        has_old, has_new = os.path.isfile(old_path), os.path.isfile(new_path)
        if has_old and has_new and not _same_file(old_path, new_path):
            alt = os.path.join(os.path.dirname(rel), "test_codemd_newver_" + os.path.basename(rel)).replace("\\", "/")
            _copy(new_path, os.path.join(old_tree, alt))
            _copy(new_path, os.path.join(new_tree, alt))
            _copy(old_path, new_path)
            notes.append({"test": rel, "version": "pre-change"})
            notes.append({"test": alt, "version": "post-change (edited by this change)"})
            usable += [rel, alt]
        elif has_old:
            _copy(old_path, new_path)
            notes.append({"test": rel, "version": "pre-change" if has_new else "pre-change (deleted by this change)"})
            usable.append(rel)
        elif has_new:
            _copy(new_path, old_path)
            _copy_conftests(rel, old_tree, new_tree)
            notes.append({"test": rel, "version": "new in this change"})
            usable.append(rel)
        elif extra_root and os.path.isfile(os.path.join(extra_root, rel)):
            for tree in (old_tree, new_tree):
                _copy(os.path.join(extra_root, rel), os.path.join(tree, rel))
                _copy_conftests(rel, tree, extra_root)
            notes.append({"test": rel, "version": "Codemd probe"})
            usable.append(rel)
        else:
            notes.append({"test": rel, "version": "missing"})
    return usable, notes


def import_roots(tree, watch):
    """Folders besides the tree itself that must be on sys.path for the watched
    files to import as packages: the parent of each file's top-level package,
    e.g. ``src`` in a src layout (``src/pkg/mod.py`` imports as ``pkg.mod``).
    """
    roots = []
    for entry in watch:
        rel = str(entry.get("path") or "").replace("\\", "/")
        if not rel.endswith(".py") or str(entry.get("id", "")).startswith("probe:"):
            continue
        parts = rel.split("/")[:-1]
        depth = len(parts)
        while depth > 0 and os.path.isfile(os.path.join(tree, *parts[:depth], "__init__.py")):
            depth -= 1
        root = os.path.join(tree, *parts[:depth]) if depth else tree
        if root != tree and root not in roots:
            roots.append(root)
    return roots


def run_pytest(tree, targets, watch, out_file, timeout, label, lines=None):
    env = dict(os.environ)
    env["PYTHONPATH"] = os.pathsep.join(p for p in [PLUGIN_DIR, tree, *import_roots(tree, watch), env.get("PYTHONPATH", "")] if p)
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    env["PYTHONHASHSEED"] = "0"
    env["PYTHONIOENCODING"] = "utf-8"
    env["CODEMD_DIFFTEST_WATCH"] = json.dumps(watch)
    env["CODEMD_DIFFTEST_OUT"] = out_file
    env["CODEMD_DIFFTEST_ROOT"] = tree
    env["CODEMD_DIFFTEST_LINES"] = json.dumps(lines or {})
    command = [
        sys.executable, "-m", "pytest", *targets,
        "-p", "codemd_difftest_plugin",
        "-p", "no:cacheprovider",
        # The project's own addopts can start coverage (which replaces the
        # tracer this recorder needs) or xdist (whose workers would each
        # record separately) — run plain.
        "-o", "addopts=",
        # A test file that cannot import (often one that needs the change,
        # run against the code before it) must not stop the other files:
        # without this pytest exits 2 and runs nothing at all.
        "--continue-on-collection-errors",
        "-q", "--tb=line", "-rN",
    ]
    log(f"[{label}] {' '.join(command[1:])}")
    started = time.time()
    try:
        proc = subprocess.run(command, cwd=tree, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout)
        status, output = proc.returncode, (proc.stdout or "") + (proc.stderr or "")
    except subprocess.TimeoutExpired as exc:
        status, output = None, f"timed out after {timeout}s\n" + str(exc.stdout or "")
    lines = output.strip().splitlines()
    summary = next((line for line in reversed(lines) if re.search(r"\b(passed|failed|error|no tests ran)\b", line)), lines[-1] if lines else "")
    log(f"[{label}] exit {status} in {time.time() - started:.1f}s - {summary.strip()}")
    records = {}
    try:
        with open(out_file, encoding="utf-8") as f:
            for line in f:
                rec = json.loads(line)
                records[(rec["t"], rec["w"], rec["n"])] = rec
    except FileNotFoundError:
        pass
    meta = {}
    try:
        with open(out_file + ".meta.json", encoding="utf-8") as f:
            meta = json.load(f)
    except (FileNotFoundError, ValueError):
        pass
    return {"status": status, "output_tail": output[-3000:], "records": records, "meta": meta}


def outcome_of(rec):
    return {"exc": rec["exc"]} if rec.get("exc") else {"ret": rec.get("ret")}


def _group(records):
    groups = {}
    for (test, wid, _), rec in records.items():
        groups.setdefault((test, wid), []).append(rec)
    for calls in groups.values():
        calls.sort(key=lambda r: r["n"])
    return groups


def _args_key(rec):
    return json.dumps(rec["args"], sort_keys=True, default=str)


def state_change(old, new):
    """The fields of self / mutable arguments that ended differently, when
    the call started from the same state on both sides; None otherwise (no
    state recorded, a different starting state, or the same end state)."""
    if "post" not in old and "post" not in new:
        return None
    if old.get("pre") != new.get("pre"):
        return None
    a, b = old.get("post") or {}, new.get("post") or {}
    if a == b:
        return None
    changed_old, changed_new = {}, {}
    for name in sorted(set(a) | set(b)):
        x, y = a.get(name), b.get(name)
        if x == y:
            continue
        if isinstance(x, dict) and isinstance(y, dict):
            keys = [k for k in sorted(set(x) | set(y)) if x.get(k) != y.get(k)]
            changed_old[name] = {k: x.get(k) for k in keys if k in x}
            changed_new[name] = {k: y.get(k) for k in keys if k in y}
        else:
            changed_old[name], changed_new[name] = x, y
    return {"old": changed_old, "new": changed_new}


def compare(old_records, new_records):
    """Aligns each (test, function) call sequence by arguments, not by call
    number: a call added or removed early would otherwise shift every later
    call and report each one as changed."""
    per = {}
    old_groups, new_groups = _group(old_records), _group(new_records)
    for test, wid in sorted(set(old_groups) | set(new_groups), key=lambda k: (k[1], k[0])):
        bucket = per.setdefault(wid, {
            "calls_old": 0, "calls_new": 0, "matched": 0,
            "output": [], "state": [], "input": [], "only_old": [], "only_new": [], "flaky": 0,
        })
        a = old_groups.get((test, wid), [])
        b = new_groups.get((test, wid), [])
        bucket["calls_old"] += len(a)
        bucket["calls_new"] += len(b)
        matcher = difflib.SequenceMatcher(a=[_args_key(r) for r in a], b=[_args_key(r) for r in b], autojunk=False)
        for tag, i1, i2, j1, j2 in matcher.get_opcodes():
            if tag == "equal":
                for old, new in zip(a[i1:i2], b[j1:j2]):
                    state = state_change(old, new)
                    if outcome_of(old) != outcome_of(new):
                        bucket["output"].append({"test": test, "call": new["n"], "old_call": old["n"], "args": new["args"], "old": outcome_of(old), "new": outcome_of(new),
                                                 **({"state": state} if state else {})})
                    elif state:
                        bucket["state"].append({"test": test, "call": new["n"], "old_call": old["n"], "args": new["args"], "result": outcome_of(new),
                                                "old_state": state["old"], "new_state": state["new"]})
                    else:
                        bucket["matched"] += 1
            elif tag == "replace" and i2 - i1 == j2 - j1:
                for old, new in zip(a[i1:i2], b[j1:j2]):
                    bucket["input"].append({"test": test, "call": new["n"], "old_args": old["args"], "new_args": new["args"],
                                            "old": outcome_of(old), "new": outcome_of(new)})
            else:
                for old in a[i1:i2]:
                    bucket["only_old"].append({"test": test, "call": old["n"], "args": old["args"], "old": outcome_of(old)})
                for new in b[j1:j2]:
                    bucket["only_new"].append({"test": test, "call": new["n"], "args": new["args"], "new": outcome_of(new)})
    return per


def drop_flaky(per, old_rerun, new_rerun):
    """A value that differs between two runs of the same code (a timestamp,
    an unordered result) is noise, not a change."""
    for wid, bucket in per.items():
        kept = []
        for diff in bucket["output"]:
            old_again = old_rerun.get((diff["test"], wid, diff["old_call"]))
            new_again = new_rerun.get((diff["test"], wid, diff["call"]))
            if (old_again is not None and outcome_of(old_again) != diff["old"]) or (new_again is not None and outcome_of(new_again) != diff["new"]):
                bucket["flaky"] += 1
            else:
                kept.append(diff)
        bucket["output"] = kept
        kept = []
        for diff in bucket["state"]:
            old_again = old_rerun.get((diff["test"], wid, diff["old_call"]))
            new_again = new_rerun.get((diff["test"], wid, diff["call"]))
            if old_again is not None and new_again is not None and state_change(old_again, new_again) is None:
                bucket["flaky"] += 1
            else:
                kept.append(diff)
        bucket["state"] = kept


def _diff_paths(a, b, prefix="", depth=0, out=None):
    """Where two normalized values differ, as short paths: "+key" added,
    "-key" removed, "~key" changed. List positions collapse to "[]" so the
    same change on different elements reads the same."""
    out = [] if out is None else out
    if len(out) >= MAX_PATHS or a == b:
        return out
    if isinstance(a, dict) and isinstance(b, dict) and depth < 3:
        for key in sorted(set(a) | set(b)):
            path = f"{prefix}.{key}" if prefix else str(key)
            if key not in a:
                out.append("+" + path)
            elif key not in b:
                out.append("-" + path)
            else:
                _diff_paths(a[key], b[key], path, depth + 1, out)
            if len(out) >= MAX_PATHS:
                break
    elif isinstance(a, list) and isinstance(b, list) and len(a) == len(b) and depth < 3:
        for x, y in zip(a, b):
            _diff_paths(x, y, prefix + "[]", depth + 1, out)
    else:
        out.append("~" + (prefix or "(value)"))
    return list(dict.fromkeys(out))


def _kind(outcome):
    exc = outcome.get("exc")
    return f"raised {exc.get('type', '?')}" if exc else "returned"


def _pattern_key(kind, diff):
    """One label per kind of difference, so 1,400 calls that all gained the
    same argument read as one pattern, not 1,400 findings."""
    if kind == "input":
        return "arguments " + ", ".join(_diff_paths(diff["old_args"], diff["new_args"]))
    if kind == "state":
        return "state " + ", ".join(_diff_paths(diff["old_state"], diff["new_state"]))
    if kind == "output":
        old, new = diff["old"], diff["new"]
        if "ret" in old and "ret" in new:
            return "result " + ", ".join(_diff_paths(old["ret"], new["ret"]))
        return f"{_kind(old)} -> {_kind(new)}"
    side = "old" if kind == "only_old" else "new"
    return f"{'only before' if side == 'old' else 'only after'}, {_kind(diff[side])}, from {_test_file(diff['test'])}"


def patterns(bucket):
    groups = {}
    for kind in ("output", "state", "input", "only_old", "only_new"):
        for diff in bucket[kind]:
            key = (kind, _pattern_key(kind, diff))
            group = groups.setdefault(key, {"kind": kind, "pattern": key[1], "count": 0, "tests": set(), "example": diff})
            group["count"] += 1
            group["tests"].add(diff["test"])
    ranked = sorted(groups.values(), key=lambda g: -g["count"])[:MAX_PATTERNS]
    return [{**g, "tests": len(g["tests"])} for g in ranked]


def summarize(per):
    out = {}
    for wid, bucket in per.items():
        out[wid] = {
            "calls_old": bucket["calls_old"],
            "calls_new": bucket["calls_new"],
            "matched": bucket["matched"],
            "output_diffs": len(bucket["output"]),
            "state_diffs": len(bucket["state"]),
            "input_diffs": len(bucket["input"]),
            "only_old": len(bucket["only_old"]),
            "only_new": len(bucket["only_new"]),
            "flaky": bucket["flaky"],
            "patterns": patterns(bucket),
            "examples": {
                "output": bucket["output"][:MAX_EXAMPLES],
                "state": bucket["state"][:MAX_EXAMPLES],
                "input": bucket["input"][:MAX_EXAMPLES],
                "only_old": bucket["only_old"][:MAX_EXAMPLES],
                "only_new": bucket["only_new"][:MAX_EXAMPLES],
            },
        }
    return out


def line_coverage(lines, meta):
    """How many of this tree's changed lines the tests ran, and which not."""
    hit_by_path = meta.get("lines_hit", {})
    total = hit = 0
    missed = {}
    for path, wanted in (lines or {}).items():
        got = set(hit_by_path.get(path, []))
        total += len(wanted)
        hit += len(set(wanted) & got)
        rest = sorted(set(wanted) - got)
        if rest:
            missed[path] = rest
    return {"total": total, "hit": hit, "missed": missed}


# Versions of a test file that may legitimately fail to load on the code
# before the change: they were written for the code after it.
NEEDS_CHANGE = {"new in this change", "post-change (edited by this change)"}


def _norm_rel(path):
    return str(path or "").replace("\\", "/").strip("/")


def _test_file(nodeid):
    return _norm_rel(str(nodeid).split("::")[0])


def load_errors(side, meta, usable, notes):
    """Test files or folders pytest could not import in one tree. One is
    expected (not a setup problem) when it is in the pre-change tree and
    every test file it covers was written for the post-change code."""
    version = {_norm_rel(n["test"]): n["version"] for n in notes}
    files = [_norm_rel(u) for u in usable]
    out = []
    for nodeid, error in sorted(meta.get("collection_errors", {}).items()):
        target = _norm_rel(nodeid)
        if target.endswith("conftest.py"):
            target = os.path.dirname(target).replace("\\", "/")
        covered = [f for f in files if f == target or not target or f.startswith(target + "/")]
        expected = side == "old" and bool(covered) and all(version.get(f) in NEEDS_CHANGE for f in covered)
        out.append({"path": _norm_rel(nodeid), "error": error, "expected": expected, "files": covered})
    return out


def drop_tests_in(records, files):
    return {key: rec for key, rec in records.items() if _test_file(key[0]) not in files}


def run_counts(meta):
    outcomes = list(meta.get("outcomes", {}).values())
    return {"tests": len(outcomes), "passed": outcomes.count("passed"),
            "failed": sum(1 for o in outcomes if o in ("failed", "error")), "skipped": outcomes.count("skipped")}


FAILED = ("failed", "error")


def outcome_changes(old_meta, new_meta):
    """Tests whose outcome differs; a test failing after the change carries
    its short traceback (and the one from before, when it failed there too)."""
    old = old_meta.get("outcomes", {})
    new = new_meta.get("outcomes", {})
    changed = []
    for t in sorted(set(old) | set(new)):
        if old.get(t) == new.get(t):
            continue
        change = {"test": t, "old": old.get(t, "not run"), "new": new.get(t, "not run")}
        if change["new"] in FAILED and new_meta.get("failures", {}).get(t):
            change["detail"] = new_meta["failures"][t]
        if change["old"] in FAILED and old_meta.get("failures", {}).get(t):
            change["old_detail"] = old_meta["failures"][t]
        changed.append(change)
    return changed


def main(argv=None):
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--repo", required=True, help="git repository to read the pre-change (and --target) tree from")
    parser.add_argument("--base", required=True, help="pre-change ref")
    parser.add_argument("--target", default="", help="post-change ref; empty = use --new-tree as-is (working tree)")
    parser.add_argument("--new-tree", default="", help="disposable post-change tree when --target is empty")
    parser.add_argument("--work", required=True, help="scratch directory for trees, recordings and result.json")
    parser.add_argument("--watch-file", required=True, help='JSON list of {"id","path","qualname"}')
    parser.add_argument("--tests", required=True, help="JSON list of repo-relative test files")
    parser.add_argument("--extra-root", default="", help="where to copy tests found in neither tree from (e.g. .codemd/ probes)")
    parser.add_argument("--lines", default="", help='JSON {"old": {path: [lines]}, "new": {path: [lines]}}: the changed lines of each tree')
    parser.add_argument("--timeout", type=int, default=600, help="seconds per pytest run")
    args = parser.parse_args(argv)

    work = os.path.abspath(args.work)
    os.makedirs(work, exist_ok=True)
    with open(args.watch_file, encoding="utf-8") as f:
        watch = json.load(f)
    tests = json.loads(args.tests)
    lines = json.loads(args.lines) if args.lines else {}
    result = {"version": 1, "base": args.base, "target": args.target or "working tree", "watch": watch, "status": "ok"}
    result_path = os.path.join(work, "result.json")
    try:
        old_tree = os.path.join(work, "old")
        log(f"Extracting pre-change tree ({args.base})...")
        extract_tree(args.repo, args.base, old_tree)
        if args.target:
            new_tree = os.path.join(work, "new")
            log(f"Extracting post-change tree ({args.target})...")
            extract_tree(args.repo, args.target, new_tree)
        elif args.new_tree:
            new_tree = os.path.abspath(args.new_tree)
        else:
            raise RuntimeError("Pass --target or a disposable --new-tree.")
        usable, notes = align_test_files(tests, old_tree, new_tree, args.extra_root)
        result["tests"] = notes
        if not usable:
            result["status"] = "no_tests"
            return finish(result, result_path)
        old_run = run_pytest(old_tree, usable, watch, os.path.join(work, "old.jsonl"), args.timeout, "old", lines.get("old"))
        new_run = run_pytest(new_tree, usable, watch, os.path.join(work, "new.jsonl"), args.timeout, "new", lines.get("new"))
        result["load_errors"] = {
            "old": load_errors("old", old_run["meta"], usable, notes),
            "new": load_errors("new", new_run["meta"], usable, notes),
        }
        # Files that could not load before the change only ran after it:
        # their calls are not a before/after comparison, so they are left
        # out of the diff and reported as new tests instead.
        after_only = {f for e in result["load_errors"]["old"] if e["expected"] for f in e["files"]}
        per = compare(old_run["records"], drop_tests_in(new_run["records"], after_only))
        flaky_nodes = sorted({d["test"] for b in per.values() for d in b["output"] + b["state"] if "::" in d["test"]})[:MAX_RERUN_NODES]
        if flaky_nodes:
            log(f"Re-running {len(flaky_nodes)} test(s) with an output difference to rule out flakiness...")
            old_rerun = run_pytest(old_tree, flaky_nodes, watch, os.path.join(work, "old-rerun.jsonl"), args.timeout, "old, rerun", lines.get("old"))
            new_rerun = run_pytest(new_tree, flaky_nodes, watch, os.path.join(work, "new-rerun.jsonl"), args.timeout, "new, rerun", lines.get("new"))
            drop_flaky(per, old_rerun["records"], new_rerun["records"])
        result["functions"] = summarize(per)
        result["runs"] = {
            "old": {"status": old_run["status"], **run_counts(old_run["meta"]), "output_tail": old_run["output_tail"]},
            "new": {"status": new_run["status"], **run_counts(new_run["meta"]), "output_tail": new_run["output_tail"]},
        }
        changes = outcome_changes(old_run["meta"], new_run["meta"])
        result["outcome_changes"] = [c for c in changes if _test_file(c["test"]) not in after_only]
        result["after_only_tests"] = [{"test": c["test"], "outcome": c["new"], **({"detail": c["detail"]} if c.get("detail") else {})}
                                      for c in changes if _test_file(c["test"]) in after_only]
        if lines:
            result["changed_lines"] = {
                "old": line_coverage(lines.get("old"), old_run["meta"]),
                "new": line_coverage(lines.get("new"), new_run["meta"]),
            }
        # Codemd's own probe/check files (.codemd/...): every test's outcome
        # on each side, not only the ones that changed — a check that fails
        # the same way before and after is a pre-existing bug, not "no change".
        probe_files = {_norm_rel(t) for t in usable if _norm_rel(t).startswith(".codemd/")}
        if probe_files:
            result["probe_outcomes"] = {
                side: {nodeid: {"outcome": outcome, **({"detail": run["meta"].get("failures", {})[nodeid]} if run["meta"].get("failures", {}).get(nodeid) else {})}
                       for nodeid, outcome in sorted(run["meta"].get("outcomes", {}).items()) if _test_file(nodeid) in probe_files}
                for side, run in (("old", old_run), ("new", new_run))
            }
        result["imported_outside"] = {**old_run["meta"].get("imported_outside", {}), **new_run["meta"].get("imported_outside", {})}
        result["truncated"] = bool(old_run["meta"].get("truncated") or new_run["meta"].get("truncated"))
        if not old_run["records"] and not new_run["records"]:
            result["status"] = "no_calls"
    except Exception as exc:
        result["status"] = "error"
        result["error"] = f"{type(exc).__name__}: {exc}"
    return finish(result, result_path)


def finish(result, result_path):
    with open(result_path, "w", encoding="utf-8") as f:
        json.dump(result, f, indent=1, sort_keys=True, default=str)
    log(f"CODEMD_DIFFTEST_RESULT {result_path}")
    return 0 if result["status"] != "error" else 1


if __name__ == "__main__":
    sys.exit(main())
