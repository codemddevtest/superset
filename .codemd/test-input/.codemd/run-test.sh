#!/usr/bin/env bash
root="$(pwd)"
target="${1:-all}"
status=0
mkdir -p "$root/codemd-reports" "$root/.codemd/test-results"
if [ "$target" = "finalize" ]; then
  if [ ! -f "$root/.codemd/test-results/0.exit" ]; then if [ -f "$root/.codemd/test-results/0.started" ]; then echo "CODEMD_TIMEOUT 0"; else echo "CODEMD_NOT_REACHED 0"; fi; echo "CODEMD_RESULT 0 124"; else code="$(cat "$root/.codemd/test-results/0.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/1.exit" ]; then if [ -f "$root/.codemd/test-results/1.started" ]; then echo "CODEMD_TIMEOUT 1"; else echo "CODEMD_NOT_REACHED 1"; fi; echo "CODEMD_RESULT 1 124"; else code="$(cat "$root/.codemd/test-results/1.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/2.exit" ]; then if [ -f "$root/.codemd/test-results/2.started" ]; then echo "CODEMD_TIMEOUT 2"; else echo "CODEMD_NOT_REACHED 2"; fi; echo "CODEMD_RESULT 2 124"; else code="$(cat "$root/.codemd/test-results/2.exit")"; fi
  exit "$status"
fi
if [ "$target" = "difftest" ]; then
  work="${RUNNER_TEMP:-/tmp}/codemd-difftest"; rm -rf "$work"
  if ! git -C "$root" cat-file -e 8d35312cc61daf27ec526f873c8a504d89e0de54^{commit} 2>/dev/null && ! git -C "$root" fetch --no-tags --quiet --depth=1 origin 8d35312cc61daf27ec526f873c8a504d89e0de54 >/dev/null 2>&1; then echo "CODEMD_DIFFTEST_UNAVAILABLE base"; exit 0; fi
  ( cd . && { python -m pytest --version >/dev/null 2>&1 || python -m pip install -q pytest >/dev/null 2>&1; } ) || true
  ( cd . && timeout 810 python "$root/.codemd/difftest/codemd-difftest.py" --repo "$root" --base 8d35312cc61daf27ec526f873c8a504d89e0de54 --target HEAD --work "$work" --watch-file "$root/.codemd/difftest/watch.json" --tests '["tests/integration_tests/security/guest_token_security_tests.py", "tests/unit_tests/charts/test_schemas.py", "tests/unit_tests/connectors/sqla/rls_reaches_every_table_test.py"]' --extra-root "$root" --timeout 300 ) || true
  ( cd . && python "$root/.codemd/difftest/report.py" "$work/result.json" ) 2>/dev/null || python3 "$root/.codemd/difftest/report.py" "$work/result.json" || echo "CODEMD_DIFFTEST_DATA none"
  exit 0
fi
codemd_base_paths=(UPDATING.md docs/developer_docs/extensions/components/index.mdx docs/developer_docs/extensions/dependencies.md docs/developer_docs/extensions/development.md docs/docs/using-superset/exploring-data.mdx docs/scripts/generate-if-changed.mjs docs/scripts/generate-superset-components.mjs docs/src/components/StorybookWrapper.jsx docs/static/resources/openapi.json superset-frontend/packages/superset-core/src/components/CodeSyntaxHighlighter/index.tsx superset-frontend/packages/superset-core/src/components/Dropdown/index.tsx superset-frontend/packages/superset-core/src/components/Dropdown/types.ts superset-frontend/packages/superset-core/src/components/Menu/index.tsx superset-frontend/packages/superset-core/src/components/Modal/Modal.tsx superset-frontend/packages/superset-core/src/components/Modal/index.ts superset-frontend/packages/superset-core/src/components/Modal/types.ts superset-frontend/packages/superset-core/src/components/Table/index.tsx superset-frontend/packages/superset-core/src/components/Tabs/index.tsx superset-frontend/packages/superset-core/src/components/index.ts superset-frontend/packages/superset-core/src/utils/copy.ts superset-frontend/packages/superset-core/src/utils/index.ts superset-frontend/packages/superset-core/types/react-syntax-highlighter.d.ts superset-frontend/packages/superset-ui-core/src/types/react-syntax-highlighter.d.ts superset-frontend/packages/superset-ui-core/src/components/AsyncAceEditor/index.tsx superset-frontend/packages/superset-ui-core/src/components/CodeSyntaxHighlighter/index.tsx superset-frontend/packages/superset-ui-core/src/components/Dropdown/index.tsx superset-frontend/packages/superset-ui-core/src/components/Dropdown/types.ts superset-frontend/packages/superset-ui-core/src/components/Grid/Grid.stories.tsx superset-frontend/packages/superset-ui-core/src/components/Menu/index.tsx superset-frontend/packages/superset-ui-core/src/components/Modal/Modal.tsx superset-frontend/packages/superset-ui-core/src/components/Modal/types.ts superset-frontend/packages/superset-ui-core/src/components/Table/index.tsx superset-frontend/packages/superset-ui-core/src/components/TableCollection/TableCollection.stories.tsx superset-frontend/packages/superset-ui-core/src/components/Tabs/Tabs.tsx superset-frontend/packages/superset-ui-core/src/utils/copy.ts superset-frontend/plugins/plugin-chart-country-map/src/countries/philippines.geojson superset-frontend/plugins/plugin-chart-echarts/src/Heatmap/transformProps.ts superset-frontend/plugins/plugin-chart-table/src/DataTable/types/react-table.d.ts superset-frontend/plugins/plugin-chart-table/src/TableChart.tsx superset-frontend/src/components/Tag/Tag.stories.tsx superset-frontend/src/features/home/SubMenu.tsx superset-frontend/src/features/subjects/SubjectPicker/SubjectPicker.stories.tsx superset-frontend/src/pages/AnnotationLayerList/index.tsx superset-frontend/src/pages/AnnotationList/index.tsx superset-frontend/src/pages/TaskList/index.tsx superset/charts/schemas.py superset/daos/dataset.py superset/db_engine_specs/impala.py superset/security/manager.py superset/translations/ar/LC_MESSAGES/messages.po superset/translations/ca/LC_MESSAGES/messages.po superset/translations/cs/LC_MESSAGES/messages.po superset/translations/de/LC_MESSAGES/messages.po superset/translations/en/LC_MESSAGES/messages.po superset/translations/es/LC_MESSAGES/messages.po superset/translations/fa/LC_MESSAGES/messages.po superset/translations/fi/LC_MESSAGES/messages.po superset/translations/fr/LC_MESSAGES/messages.po superset/translations/it/LC_MESSAGES/messages.po superset/translations/ja/LC_MESSAGES/messages.po superset/translations/ko/LC_MESSAGES/messages.po superset/translations/lv/LC_MESSAGES/messages.po superset/translations/messages.pot superset/translations/mi/LC_MESSAGES/messages.po superset/translations/nl/LC_MESSAGES/messages.po superset/translations/pl/LC_MESSAGES/messages.po superset/translations/pt/LC_MESSAGES/messages.po superset/translations/pt_BR/LC_MESSAGES/messages.po superset/translations/ro/LC_MESSAGES/messages.po superset/translations/ru/LC_MESSAGES/messages.po superset/translations/sk/LC_MESSAGES/messages.po superset/translations/sl/LC_MESSAGES/messages.po superset/translations/sr/LC_MESSAGES/messages.po superset/translations/sr_Latn/LC_MESSAGES/messages.po superset/translations/ta/LC_MESSAGES/messages.po superset/translations/th/LC_MESSAGES/messages.po superset/translations/tr/LC_MESSAGES/messages.po superset/translations/uk/LC_MESSAGES/messages.po superset/translations/zh/LC_MESSAGES/messages.po superset/translations/zh_TW/LC_MESSAGES/messages.po superset/utils/pandas_postprocessing/resample.py superset/utils/rison_filters.py superset/views/datasource/utils.py superset/views/datasource/views.py)
codemd_base_put() (
  cd "$root" || exit 1
  export GIT_LITERAL_PATHSPECS=1
  list="$(mktemp)" || exit 1
  trap 'rm -f -- "$list"' EXIT
  git ls-tree -z --name-only "$1" -- "${codemd_base_paths[@]}" >"$list" 2>/dev/null || exit 1
  present=()
  while IFS= read -r -d "" p; do present+=("$p"); done <"$list"
  git rm -r -f --cached --quiet --ignore-unmatch -- "${codemd_base_paths[@]}" >/dev/null 2>&1
  rm -f -- "${codemd_base_paths[@]}" 2>/dev/null
  [ "${#present[@]}" -eq 0 ] || git checkout --quiet "$1" -- "${present[@]}" 2>/dev/null
)
codemd_base_run() {
  local index="$1" folder="$2" command="$3" out bcode
  if ! git -C "$root" cat-file -e 8d35312cc61daf27ec526f873c8a504d89e0de54^{commit} 2>/dev/null && ! git -C "$root" fetch --no-tags --quiet --depth=1 origin 8d35312cc61daf27ec526f873c8a504d89e0de54 >/dev/null 2>&1; then echo "CODEMD_BASE $index unavailable"; return 0; fi
  if ! codemd_base_put 8d35312cc61daf27ec526f873c8a504d89e0de54; then codemd_base_put HEAD; echo "CODEMD_BASE $index unavailable"; return 0; fi
  echo "CODEMD_BASE_OUTPUT $index"
  out="$( cd "$root" && cd "$folder" && PYTHONPYCACHEPREFIX="$(mktemp -d 2>/dev/null)" timeout 300 bash -c "$command" 2>&1 )"; bcode=$?
  printf "%s\n" "$out" | tail -n 80
  codemd_base_put HEAD
  echo "CODEMD_BASE $index $bcode"
}
codemd_services() {
  local test_file="$1" dir name port image options ready pattern n
  [ -n "$test_file" ] && [ -f "$root/$test_file" ] && command -v docker >/dev/null 2>&1 || return 0
  dir="$(dirname "$root/$test_file")"
  local files=("$root/$test_file")
  case "$test_file" in *.go) files+=("$dir"/*_test.go);; esac
  [ -f "$dir/conftest.py" ] && files+=("$dir/conftest.py")
  while IFS=$'\t' read -r name port image options ready pattern; do
    grep -qEi -- "$pattern" "${files[@]}" 2>/dev/null || continue
    (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && continue
    [ "$options" = "-" ] && options=""
    echo "CodeMD: starting $name ($image) on port $port: this test names it and the run had none"
    docker run -d --name "codemd-$name" -p "$port:$port" $options "$image" >/dev/null 2>&1 || continue
    grep -qE "[[:space:]]$name([[:space:]]|$)" /etc/hosts || echo "127.0.0.1 $name" | sudo tee -a /etc/hosts >/dev/null 2>&1
    for n in $(seq 1 90); do docker exec "codemd-$name" $ready >/dev/null 2>&1 && break; sleep 1; done
    echo "CODEMD_SERVICE $name"
  done <<'CODEMD_SERVICES'
redis	6379	redis:7	-	redis-cli ping	\bredis\b
postgres	5432	postgres:16	-e POSTGRES_PASSWORD=postgres -e POSTGRES_USER=postgres -e POSTGRES_DB=test -e POSTGRES_HOST_AUTH_METHOD=trust	pg_isready -U postgres -h 127.0.0.1	postgres(ql)?://|:5432\b|psycopg|jackc/pgx|lib/pq\b|asyncpg|POSTGRES_(HOST|URL|DSN)
mysql	3306	mysql:8	-e MYSQL_ALLOW_EMPTY_PASSWORD=yes -e MYSQL_DATABASE=test	mysqladmin ping -h 127.0.0.1 --silent	mysql://|:3306\b|go-sql-driver/mysql|pymysql|MySQLdb|mysql2|MYSQL_(HOST|URL|DSN)
mongo	27017	mongo:7	-	mongosh --quiet --eval 1	mongodb://|:27017\b|mongo-driver|pymongo|mongoose|motor_asyncio
CODEMD_SERVICES
}
codemd_with_requirements() {
  local folder="$1" command="$2" log line n code=0 seen="|"
  if ! { [ -f "$root/requirements_all.txt" ] || [ -f "$root/requirements_test_all.txt" ]; }; then
    ( cd "$folder" && eval "$command" ) || code=$?
    return "$code"
  fi
  log="$(mktemp)"
  for n in $(seq 1 30); do
    code=0; ( cd "$folder" && eval "$command" ) >"$log" 2>&1 || code=$?
    [ "$code" -eq 0 ] && break
    line="$(cd "$root" && python3 -c 'ALIASES = {'"'"'yaml'"'"': '"'"'pyyaml'"'"', '"'"'pil'"'"': '"'"'pillow'"'"', '"'"'sklearn'"'"': '"'"'scikit-learn'"'"', '"'"'cv2'"'"': '"'"'opencv-python-headless'"'"', '"'"'bs4'"'"': '"'"'beautifulsoup4'"'"', '"'"'dateutil'"'"': '"'"'python-dateutil'"'"', '"'"'jwt'"'"': '"'"'pyjwt'"'"', '"'"'crypto'"'"': '"'"'pycryptodome'"'"', '"'"'serial'"'"': '"'"'pyserial'"'"', '"'"'usb'"'"': '"'"'pyusb'"'"', '"'"'paho'"'"': '"'"'paho-mqtt'"'"', '"'"'openssl'"'"': '"'"'pyopenssl'"'"'}
import glob, re, sys
missing = re.search(r"No module named '"'"'([A-Za-z0-9_]+)", open(sys.argv[1], errors="ignore").read())
if not missing:
    sys.exit()
found = {}
for name in sorted(glob.glob("requirements*.txt") + glob.glob("requirements/*.txt")):
    for line in open(name, errors="ignore"):
        m = re.match(r"\s*([A-Za-z0-9][A-Za-z0-9._-]*)(\[[^\]]*\])?\s*((?:==|>=|~=|<=|<|>|!=)[^#;\s]*)?", line)
        if m:
            found.setdefault(re.sub(r"[._]", "-", m.group(1).lower()), "".join(g or "" for g in m.groups()))
module = missing.group(1).lower().replace("_", "-")
for package in (ALIASES.get(module, module), module, "python-" + module, "py" + module):
    if package in found:
        print(found[package])
        break
' "$log" 2>/dev/null)"
    [ -n "$line" ] || break
    case "$seen" in *"|$line|"*) break;; esac
    seen="$seen$line|"
    python -m pip install -q "$line" >/dev/null 2>&1 || break
    echo "CodeMD: installed $line from this repository's requirements: the tests import it"
  done
  cat "$log"; rm -f "$log"
  return "$code"
}
if [ "$target" = "all" ] || [ "$target" = "0" ]; then
codemd_services tests/integration_tests/security/guest_token_security_tests.py
: > "$root/.codemd/test-results/0.started"
code=0; codemd_with_requirements . 'python -m pytest -q tests/integration_tests/security/guest_token_security_tests.py' || code=$?
echo "$code" > "$root/.codemd/test-results/0.exit"
echo "CODEMD_RESULT 0 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd . && timeout 300 bash -c 'python -m pytest -q tests/integration_tests/security/guest_token_security_tests.py' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 0 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 0 . 'python -m pytest -q tests/integration_tests/security/guest_token_security_tests.py'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "1" ]; then
codemd_services tests/unit_tests/charts/test_schemas.py
: > "$root/.codemd/test-results/1.started"
code=0; codemd_with_requirements . 'python -m pytest -q tests/unit_tests/charts/test_schemas.py' || code=$?
echo "$code" > "$root/.codemd/test-results/1.exit"
echo "CODEMD_RESULT 1 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd . && timeout 300 bash -c 'python -m pytest -q tests/unit_tests/charts/test_schemas.py' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 1 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 1 . 'python -m pytest -q tests/unit_tests/charts/test_schemas.py'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "2" ]; then
codemd_services tests/unit_tests/connectors/sqla/rls_reaches_every_table_test.py
: > "$root/.codemd/test-results/2.started"
code=0; codemd_with_requirements . 'python -m pytest -q tests/unit_tests/connectors/sqla/rls_reaches_every_table_test.py' || code=$?
echo "$code" > "$root/.codemd/test-results/2.exit"
echo "CODEMD_RESULT 2 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd . && timeout 300 bash -c 'python -m pytest -q tests/unit_tests/connectors/sqla/rls_reaches_every_table_test.py' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 2 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 2 . 'python -m pytest -q tests/unit_tests/connectors/sqla/rls_reaches_every_table_test.py'; fi
fi
exit "$status"
