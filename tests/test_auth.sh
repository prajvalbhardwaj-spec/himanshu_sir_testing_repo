#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:64046}
EMAIL="user_$(date +%s%N)@example.com"
PASSWORD="TestPassword123!"

register_response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")
register_body=$(echo "$register_response" | head -n 1)
register_code=$(echo "$register_response" | tail -n 1)

if [ "$register_code" -ne 201 ]; then
  echo "FAILED: register $register_code $register_body"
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
import json,sys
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

me_response=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/api/v1/auth/me" \
  -H "Authorization: Bearer $token")
me_body=$(echo "$me_response" | head -n 1)
me_code=$(echo "$me_response" | tail -n 1)

if [ "$me_code" -ne 200 ]; then
  echo "FAILED: me $me_code $me_body"
  exit 1
fi

echo "PASSED"
exit 0
