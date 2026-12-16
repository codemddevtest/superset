#!/usr/bin/env bash
root="$(pwd)"
target="${1:-all}"
status=0
mkdir -p "$root/codemd-reports" "$root/.codemd/test-results"
if [ "$target" = "finalize" ]; then
  if [ ! -f "$root/.codemd/test-results/0.exit" ]; then echo "CODEMD_TIMEOUT 0"; echo "CODEMD_RESULT 0 124"; else code="$(cat "$root/.codemd/test-results/0.exit")"; fi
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
if [ "$target" = "all" ] || [ "$target" = "0" ]; then
code=0; ( cd superset-frontend && eval 'npx jest "packages/superset-ui-core/src/components/Radio/Radio.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/0.exit"
echo "CODEMD_RESULT 0 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'npx jest "packages/superset-ui-core/src/components/Radio/Radio.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 0 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 0 superset-frontend 'npx jest "packages/superset-ui-core/src/components/Radio/Radio.test.tsx"'; fi
fi
exit "$status"
