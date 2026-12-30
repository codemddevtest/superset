"""Prints the differential test's result.json into the GitHub Actions log for CodeMD to read.

The result is trimmed (a few examples per kind of difference, each value clipped), compressed
and printed in chunks as "CODEMD_DIFFTEST_DATA <n>/<total> <base64>". The recorded values stay
in this repository's own Actions log; CodeMD reads them to judge the change and keeps only
names, paths and counts.
"""
import base64
import json
import sys
import zlib

MAX_EXAMPLES = 2
MAX_VALUE_CHARS = 1500
MAX_DETAIL_CHARS = 2000
CHUNK = 3000
MAX_CHUNKS = 40


def clip(value, limit=MAX_VALUE_CHARS):
    text = json.dumps(value, sort_keys=True, default=str)
    if len(text) <= limit:
        return value
    return {"clipped": text[:limit]}


def trim_example(example):
    return {key: (clip(value) if key not in ("test", "call", "old_call") else value) for key, value in example.items()}


def trim(result):
    for function in (result.get("functions") or {}).values():
        examples = function.get("examples") or {}
        for kind in list(examples):
            examples[kind] = [trim_example(e) for e in examples[kind][:MAX_EXAMPLES]]
        for pattern in function.get("patterns") or []:
            if isinstance(pattern.get("example"), dict):
                pattern["example"] = trim_example(pattern["example"])
    for change in result.get("outcome_changes") or []:
        for key in ("detail", "old_detail"):
            if change.get(key):
                change[key] = str(change[key])[-MAX_DETAIL_CHARS:]
    for side in (result.get("probe_outcomes") or {}).values():
        for outcome in side.values():
            if outcome.get("detail"):
                outcome["detail"] = str(outcome["detail"])[-MAX_DETAIL_CHARS:]
    for run in (result.get("runs") or {}).values():
        run["output_tail"] = str(run.get("output_tail") or "")[-MAX_DETAIL_CHARS:]
    for side in (result.get("load_errors") or {}).values():
        for error in side:
            error["error"] = str(error.get("error") or "")[:400]
    for item in result.get("after_only_tests") or []:
        if item.get("detail"):
            item["detail"] = str(item["detail"])[-MAX_DETAIL_CHARS:]
    result.pop("imported_outside", None)
    return result


def main(path):
    try:
        with open(path, encoding="utf-8") as f:
            result = json.load(f)
    except (OSError, ValueError) as exc:
        print(f"CODEMD_DIFFTEST_DATA none {type(exc).__name__}")
        return 0
    data = base64.b64encode(zlib.compress(json.dumps(trim(result), sort_keys=True, default=str).encode("utf-8"), 9)).decode("ascii")
    chunks = [data[i:i + CHUNK] for i in range(0, len(data), CHUNK)] or [""]
    if len(chunks) > MAX_CHUNKS:
        # Too big even trimmed: drop the examples, keep the counts and patterns.
        for function in (result.get("functions") or {}).values():
            function["examples"] = {}
            for pattern in function.get("patterns") or []:
                pattern.pop("example", None)
        data = base64.b64encode(zlib.compress(json.dumps(result, sort_keys=True, default=str).encode("utf-8"), 9)).decode("ascii")
        chunks = [data[i:i + CHUNK] for i in range(0, len(data), CHUNK)][:MAX_CHUNKS]
    for number, chunk in enumerate(chunks, 1):
        print(f"CODEMD_DIFFTEST_DATA {number}/{len(chunks)} {chunk}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "result.json"))
