#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:64046}
EMAIL="task_user_$(date +%s%N)@example.com"
PASSWORD="TaskPassword123!"

register_response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")
register_code=$(echo "$register_response" | tail -n 1)

if [ "$register_code" -ne 201 ]; then
  echo "FAILED: register $register_code"
  exit 1
fi

login_response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=$EMAIL&password=$PASSWORD")
login_body=$(echo "$login_response" | head -n 1)
login_code=$(echo "$login_response" | tail -n 1)

if [ "$login_code" -ne 200 ]; then
  echo "FAILED: login $login_code $login_body"
  exit 1
fi

token=$(python3 - <<PY
import json
try:
    data=json.loads('''$login_body''')
    print(data.get('access_token',''))
except Exception:
    print('')
PY
)

if [ -z "$token" ]; then
  echo "FAILED: token missing"
  exit 1
fi

create_response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/tasks" \
  -H "Authorization: Bearer $token" \
  -H "Content-Type: application/json" \
  -d '{"title":"AI Task","description":"Initial description","priority":"Low"}')
create_body=$(echo "$create_response" | head -n 1)
create_code=$(echo "$create_response" | tail -n 1)

if [ "$create_code" -ne 201 ]; then
  echo "FAILED: create $create_code $create_body"
  exit 1
fi

task_id=$(python3 - <<PY
import json
try:
    data=json.loads('''$create_body''')
    print(data.get('id',''))
except Exception:
    print('')
PY
)

if [ -z "$task_id" ]; then
  echo "FAILED: task id missing"
  exit 1
fi

get_response=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token")
get_code=$(echo "$get_response" | tail -n 1)

if [ "$get_code" -ne 200 ]; then
  echo "FAILED: get $get_code"
  exit 1
fi

update_response=$(curl -s -w "\n%{http_code}" -X PUT "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token" \
  -H "Content-Type: application/json" \
  -d '{"description":"Updated description"}')
update_code=$(echo "$update_response" | tail -n 1)

if [ "$update_code" -ne 200 ]; then
  echo "FAILED: update $update_code"
  exit 1
fi

delete_response=$(curl -s -w "\n%{http_code}" -X DELETE "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token")
delete_code=$(echo "$delete_response" | tail -n 1)

if [ "$delete_code" -ne 204 ]; then
  echo "FAILED: delete $delete_code"
  exit 1
fi

missing_response=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token")
missing_code=$(echo "$missing_response" | tail -n 1)

if [ "$missing_code" -ne 404 ]; then
  echo "FAILED: missing $missing_code"
  exit 1
fi

echo "PASSED"
exit 0
