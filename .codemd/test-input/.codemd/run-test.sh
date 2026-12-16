#!/usr/bin/env bash
root="$(pwd)"
target="${1:-all}"
status=0
mkdir -p "$root/codemd-reports" "$root/.codemd/test-results"
if [ "$target" = "finalize" ]; then
  if [ ! -f "$root/.codemd/test-results/0.exit" ]; then echo "CODEMD_TIMEOUT 0"; echo "CODEMD_RESULT 0 124"; else code="$(cat "$root/.codemd/test-results/0.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/1.exit" ]; then echo "CODEMD_TIMEOUT 1"; echo "CODEMD_RESULT 1 124"; else code="$(cat "$root/.codemd/test-results/1.exit")"; fi
  exit "$status"
fi
codemd_base_paths=(superset-frontend/packages/superset-ui-core/src/components/Radio/index.tsx superset/models/helpers.py)
codemd_base_run() {
  local index="$1" folder="$2" command="$3" out bcode p
  if ! git -C "$root" cat-file -e a7cfda2ee52ebaa6fa35d48d804be8d10801323f^{commit} 2>/dev/null && ! git -C "$root" fetch --no-tags --quiet --depth=1 origin a7cfda2ee52ebaa6fa35d48d804be8d10801323f >/dev/null 2>&1; then echo "CODEMD_BASE $index unavailable"; return 0; fi
  for p in "${codemd_base_paths[@]}"; do
    ( cd "$root" && { git checkout --quiet a7cfda2ee52ebaa6fa35d48d804be8d10801323f -- "$p" 2>/dev/null || rm -f -- "$p"; } )
  done
  echo "CODEMD_BASE_OUTPUT $index"
  out="$( cd "$root" && cd "$folder" && timeout 300 bash -c "$command" 2>&1 )"; bcode=$?
  printf "%s\n" "$out" | tail -n 80
  for p in "${codemd_base_paths[@]}"; do
    ( cd "$root" && if git cat-file -e "HEAD:$p" 2>/dev/null; then git checkout --quiet HEAD -- "$p"; else rm -f -- "$p"; fi )
  done
  echo "CODEMD_BASE $index $bcode"
}
if [ "$target" = "all" ] || [ "$target" = "0" ]; then { echo '### CodeMD: changed-line coverage'; echo; echo 'Lines this change touched that the tests ran. The raw reports are in the **codemd-coverage-reports** zip under Artifacts, kept 90 days.'; echo; echo '| File | Changed lines run | Not run |'; echo '|---|---|---|'; } >> "${GITHUB_STEP_SUMMARY:-/dev/null}"; fi
if [ "$target" = "all" ] || [ "$target" = "0" ]; then
code=0; ( cd . && eval 'python -m coverage run -m pytest -q tests/unit_tests/models/helpers_test.py' ) || code=$?
echo "$code" > "$root/.codemd/test-results/0.exit"
echo "CODEMD_RESULT 0 $code"
( cd . && eval 'python -m coverage json -q -o .codemd-coverage.json' ) >/dev/null 2>&1
( cd . && [ -f .codemd-coverage.json ] && cp .codemd-coverage.json "$root/codemd-reports/"0-coverage.py-codemd-coverage.json ) || true
( cd . && eval 'python -m coverage xml -q -o .codemd-cobertura.xml' >/dev/null 2>&1 && [ -s .codemd-cobertura.xml ] && cp .codemd-cobertura.xml "$root/codemd-reports/0-cobertura.xml" ) || true
( cd . && python3 "$root/.codemd/coverage_summary.py" coverage.py .codemd-coverage.json superset/models/helpers.py 1411 1530 0 1411,1412,1413,1414,1437,1438,1439,1440,1441,1442,1443,1444,1445,1446,1447,1448,1449,1466,1473,1514,1515,1516,1517,1518,1519,1520,1521,1522,1523,1524,1525,1526,1527,1528,1529,1530 ) || true
( cd . && python3 "$root/.codemd/coverage_summary.py" coverage.py .codemd-coverage.json superset/models/helpers.py 1440 1473 0.f0 1440,1441,1442,1443,1444,1445,1446,1447,1448,1449,1466,1473 ) || true
( cd . && python3 "$root/.codemd/coverage_summary.py" coverage.py .codemd-coverage.json superset/models/helpers.py 1515 1530 0.f1 1515,1516,1517,1518,1519,1520,1521,1522,1523,1524,1525,1526,1527,1528,1529,1530 ) || true
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd . && timeout 300 bash -c 'python -m coverage run -m pytest -q tests/unit_tests/models/helpers_test.py' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 0 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 0 . 'python -m coverage run -m pytest -q tests/unit_tests/models/helpers_test.py'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "1" ]; then
code=0; ( cd . && eval 'python -m pytest -q tests/unit_tests/models/helpers_test.py' ) || code=$?
echo "$code" > "$root/.codemd/test-results/1.exit"
echo "CODEMD_RESULT 1 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd . && timeout 300 bash -c 'python -m pytest -q tests/unit_tests/models/helpers_test.py' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 1 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 1 . 'python -m pytest -q tests/unit_tests/models/helpers_test.py'; fi
fi
exit "$status"
