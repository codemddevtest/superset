#!/usr/bin/env bash
root="$(pwd)"
target="${1:-all}"
status=0
mkdir -p "$root/codemd-reports" "$root/.codemd/test-results"
if [ "$target" = "finalize" ]; then
  if [ ! -f "$root/.codemd/test-results/0.exit" ]; then if [ -f "$root/.codemd/test-results/0.started" ]; then echo "CODEMD_TIMEOUT 0"; else echo "CODEMD_NOT_REACHED 0"; fi; echo "CODEMD_RESULT 0 124"; else code="$(cat "$root/.codemd/test-results/0.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/1.exit" ]; then if [ -f "$root/.codemd/test-results/1.started" ]; then echo "CODEMD_TIMEOUT 1"; else echo "CODEMD_NOT_REACHED 1"; fi; echo "CODEMD_RESULT 1 124"; else code="$(cat "$root/.codemd/test-results/1.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/2.exit" ]; then if [ -f "$root/.codemd/test-results/2.started" ]; then echo "CODEMD_TIMEOUT 2"; else echo "CODEMD_NOT_REACHED 2"; fi; echo "CODEMD_RESULT 2 124"; else code="$(cat "$root/.codemd/test-results/2.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/3.exit" ]; then if [ -f "$root/.codemd/test-results/3.started" ]; then echo "CODEMD_TIMEOUT 3"; else echo "CODEMD_NOT_REACHED 3"; fi; echo "CODEMD_RESULT 3 124"; else code="$(cat "$root/.codemd/test-results/3.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/4.exit" ]; then if [ -f "$root/.codemd/test-results/4.started" ]; then echo "CODEMD_TIMEOUT 4"; else echo "CODEMD_NOT_REACHED 4"; fi; echo "CODEMD_RESULT 4 124"; else code="$(cat "$root/.codemd/test-results/4.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/5.exit" ]; then if [ -f "$root/.codemd/test-results/5.started" ]; then echo "CODEMD_TIMEOUT 5"; else echo "CODEMD_NOT_REACHED 5"; fi; echo "CODEMD_RESULT 5 124"; else code="$(cat "$root/.codemd/test-results/5.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/6.exit" ]; then if [ -f "$root/.codemd/test-results/6.started" ]; then echo "CODEMD_TIMEOUT 6"; else echo "CODEMD_NOT_REACHED 6"; fi; echo "CODEMD_RESULT 6 124"; else code="$(cat "$root/.codemd/test-results/6.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/7.exit" ]; then if [ -f "$root/.codemd/test-results/7.started" ]; then echo "CODEMD_TIMEOUT 7"; else echo "CODEMD_NOT_REACHED 7"; fi; echo "CODEMD_RESULT 7 124"; else code="$(cat "$root/.codemd/test-results/7.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/8.exit" ]; then if [ -f "$root/.codemd/test-results/8.started" ]; then echo "CODEMD_TIMEOUT 8"; else echo "CODEMD_NOT_REACHED 8"; fi; echo "CODEMD_RESULT 8 124"; else code="$(cat "$root/.codemd/test-results/8.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/9.exit" ]; then if [ -f "$root/.codemd/test-results/9.started" ]; then echo "CODEMD_TIMEOUT 9"; else echo "CODEMD_NOT_REACHED 9"; fi; echo "CODEMD_RESULT 9 124"; else code="$(cat "$root/.codemd/test-results/9.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/10.exit" ]; then if [ -f "$root/.codemd/test-results/10.started" ]; then echo "CODEMD_TIMEOUT 10"; else echo "CODEMD_NOT_REACHED 10"; fi; echo "CODEMD_RESULT 10 124"; else code="$(cat "$root/.codemd/test-results/10.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/11.exit" ]; then if [ -f "$root/.codemd/test-results/11.started" ]; then echo "CODEMD_TIMEOUT 11"; else echo "CODEMD_NOT_REACHED 11"; fi; echo "CODEMD_RESULT 11 124"; else code="$(cat "$root/.codemd/test-results/11.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/12.exit" ]; then if [ -f "$root/.codemd/test-results/12.started" ]; then echo "CODEMD_TIMEOUT 12"; else echo "CODEMD_NOT_REACHED 12"; fi; echo "CODEMD_RESULT 12 124"; else code="$(cat "$root/.codemd/test-results/12.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/13.exit" ]; then if [ -f "$root/.codemd/test-results/13.started" ]; then echo "CODEMD_TIMEOUT 13"; else echo "CODEMD_NOT_REACHED 13"; fi; echo "CODEMD_RESULT 13 124"; else code="$(cat "$root/.codemd/test-results/13.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/14.exit" ]; then if [ -f "$root/.codemd/test-results/14.started" ]; then echo "CODEMD_TIMEOUT 14"; else echo "CODEMD_NOT_REACHED 14"; fi; echo "CODEMD_RESULT 14 124"; else code="$(cat "$root/.codemd/test-results/14.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/15.exit" ]; then if [ -f "$root/.codemd/test-results/15.started" ]; then echo "CODEMD_TIMEOUT 15"; else echo "CODEMD_NOT_REACHED 15"; fi; echo "CODEMD_RESULT 15 124"; else code="$(cat "$root/.codemd/test-results/15.exit")"; fi
  if [ ! -f "$root/.codemd/test-results/16.exit" ]; then if [ -f "$root/.codemd/test-results/16.started" ]; then echo "CODEMD_TIMEOUT 16"; else echo "CODEMD_NOT_REACHED 16"; fi; echo "CODEMD_RESULT 16 124"; else code="$(cat "$root/.codemd/test-results/16.exit")"; fi
  exit "$status"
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
if [ "$target" = "all" ] || [ "$target" = "0" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/CodeSyntaxHighlighter/index.test.tsx
: > "$root/.codemd/test-results/0.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/CodeSyntaxHighlighter/index.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/0.exit"
echo "CODEMD_RESULT 0 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/CodeSyntaxHighlighter/index.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 0 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 0 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/CodeSyntaxHighlighter/index.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "1" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/Dropdown/Dropdown.test.tsx
: > "$root/.codemd/test-results/1.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Dropdown/Dropdown.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/1.exit"
echo "CODEMD_RESULT 1 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Dropdown/Dropdown.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 1 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 1 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Dropdown/Dropdown.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "2" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/Menu/Menu.test.tsx
: > "$root/.codemd/test-results/2.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Menu/Menu.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/2.exit"
echo "CODEMD_RESULT 2 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Menu/Menu.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 2 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 2 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Menu/Menu.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "3" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/Modal/Modal.resize.test.tsx
: > "$root/.codemd/test-results/3.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Modal/Modal.resize.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/3.exit"
echo "CODEMD_RESULT 3 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Modal/Modal.resize.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 3 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 3 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Modal/Modal.resize.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "4" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/Modal/Modal.test.tsx
: > "$root/.codemd/test-results/4.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Modal/Modal.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/4.exit"
echo "CODEMD_RESULT 4 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Modal/Modal.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 4 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 4 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Modal/Modal.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "5" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/Table/Table.test.tsx
: > "$root/.codemd/test-results/5.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Table/Table.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/5.exit"
echo "CODEMD_RESULT 5 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Table/Table.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 5 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 5 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Table/Table.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "6" ]; then
codemd_services superset-frontend/packages/superset-core/src/components/Tabs/Tabs.test.tsx
: > "$root/.codemd/test-results/6.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Tabs/Tabs.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/6.exit"
echo "CODEMD_RESULT 6 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Tabs/Tabs.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 6 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 6 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-core/src/components/Tabs/Tabs.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "7" ]; then
codemd_services superset-frontend/packages/superset-ui-core/src/components/Dropdown/Dropdown.test.tsx
: > "$root/.codemd/test-results/7.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Dropdown/Dropdown.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/7.exit"
echo "CODEMD_RESULT 7 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Dropdown/Dropdown.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 7 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 7 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Dropdown/Dropdown.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "8" ]; then
codemd_services superset-frontend/packages/superset-ui-core/src/components/Menu/Menu.test.tsx
: > "$root/.codemd/test-results/8.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Menu/Menu.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/8.exit"
echo "CODEMD_RESULT 8 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Menu/Menu.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 8 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 8 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Menu/Menu.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "9" ]; then
codemd_services superset-frontend/packages/superset-ui-core/src/components/Table/Table.test.tsx
: > "$root/.codemd/test-results/9.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Table/Table.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/9.exit"
echo "CODEMD_RESULT 9 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Table/Table.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 9 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 9 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Table/Table.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "10" ]; then
codemd_services superset-frontend/packages/superset-ui-core/src/components/Table/VirtualTable.test.tsx
: > "$root/.codemd/test-results/10.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Table/VirtualTable.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/10.exit"
echo "CODEMD_RESULT 10 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Table/VirtualTable.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 10 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 10 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "packages/superset-ui-core/src/components/Table/VirtualTable.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "11" ]; then
codemd_services superset-frontend/plugins/plugin-chart-echarts/test/Heatmap/transformProps.test.ts
: > "$root/.codemd/test-results/11.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "plugins/plugin-chart-echarts/test/Heatmap/transformProps.test.ts"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/11.exit"
echo "CODEMD_RESULT 11 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "plugins/plugin-chart-echarts/test/Heatmap/transformProps.test.ts"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 11 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 11 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "plugins/plugin-chart-echarts/test/Heatmap/transformProps.test.ts"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "12" ]; then
codemd_services superset-frontend/plugins/plugin-chart-table/test/TableChart.test.tsx
: > "$root/.codemd/test-results/12.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "plugins/plugin-chart-table/test/TableChart.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/12.exit"
echo "CODEMD_RESULT 12 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "plugins/plugin-chart-table/test/TableChart.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 12 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 12 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "plugins/plugin-chart-table/test/TableChart.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "13" ]; then
codemd_services superset-frontend/src/explore/components/controls/SemanticRequestView.test.tsx
: > "$root/.codemd/test-results/13.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/explore/components/controls/SemanticRequestView.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/13.exit"
echo "CODEMD_RESULT 13 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/explore/components/controls/SemanticRequestView.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 13 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 13 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/explore/components/controls/SemanticRequestView.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "14" ]; then
codemd_services superset-frontend/src/features/home/SubMenu.test.tsx
: > "$root/.codemd/test-results/14.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/features/home/SubMenu.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/14.exit"
echo "CODEMD_RESULT 14 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/features/home/SubMenu.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 14 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 14 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/features/home/SubMenu.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "15" ]; then
codemd_services superset-frontend/src/pages/AnnotationLayerList/AnnotationLayerList.test.tsx
: > "$root/.codemd/test-results/15.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/pages/AnnotationLayerList/AnnotationLayerList.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/15.exit"
echo "CODEMD_RESULT 15 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/pages/AnnotationLayerList/AnnotationLayerList.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 15 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 15 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/pages/AnnotationLayerList/AnnotationLayerList.test.tsx"'; fi
fi
if [ "$target" = "all" ] || [ "$target" = "16" ]; then
codemd_services superset-frontend/src/pages/TaskList/TaskList.test.tsx
: > "$root/.codemd/test-results/16.started"
code=0; ( cd superset-frontend && eval 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/pages/TaskList/TaskList.test.tsx"' ) || code=$?
echo "$code" > "$root/.codemd/test-results/16.exit"
echo "CODEMD_RESULT 16 $code"
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ]; then passes=0; for n in 1 2; do ( cd superset-frontend && timeout 300 bash -c 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/pages/TaskList/TaskList.test.tsx"' ) >/dev/null 2>&1 && passes=$((passes+1)); done; echo "CODEMD_RERUN 16 $passes 2"; fi
if [ "$code" -ne 0 ] && [ "$code" -ne 124 ] && [ "$code" -ne 125 ] && [ "$code" -ne 126 ] && [ "$code" -ne 127 ] && [ "${passes:-0}" -eq 0 ]; then codemd_base_run 16 superset-frontend 'env NODE_ENV=test NODE_OPTIONS=--max-old-space-size=8192 npx jest "src/pages/TaskList/TaskList.test.tsx"'; fi
fi
exit "$status"
