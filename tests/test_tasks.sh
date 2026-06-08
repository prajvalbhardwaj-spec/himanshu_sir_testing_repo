#!/bin/bash
BASE_URL=${BASE_URL:-http://localhost:64969}
ENV_FILE=${ENV_FILE:-.env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b}

set -euo pipefail

set -a
source "$ENV_FILE"
set +a

EMAIL="task_$(python3 -c 'import uuid; print(uuid.uuid4().hex[:8])')@example.com"
PASSWORD="TaskPassword123!"

register_resp=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\": \"$EMAIL\", \"password\": \"$PASSWORD\"}")
register_code=$(echo "$register_resp" | tail -n 1)
if [ "$register_code" != "201" ]; then
  echo "FAILED: register expected 201 got $register_code"
  exit 1
fi

login_resp=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=$EMAIL&password=$PASSWORD")
login_body=$(echo "$login_resp" | head -n 1)
login_code=$(echo "$login_resp" | tail -n 1)
if [ "$login_code" != "200" ]; then
  echo "FAILED: login expected 200 got $login_code"
  exit 1
fi
TOKEN=$(echo "$login_body" | python3 -c 'import json,sys; print(json.load(sys.stdin)["access_token"])')

create_resp=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/tasks" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"Initial Task","description":"First","priority":"High"}')
create_body=$(echo "$create_resp" | head -n 1)
create_code=$(echo "$create_resp" | tail -n 1)
if [ "$create_code" != "201" ]; then
  echo "FAILED: create task expected 201 got $create_code"
  exit 1
fi
TASK_ID=$(echo "$create_body" | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')

get_resp=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/api/v1/tasks/$TASK_ID" \
  -H "Authorization: Bearer $TOKEN")
get_code=$(echo "$get_resp" | tail -n 1)
if [ "$get_code" != "200" ]; then
  echo "FAILED: get task expected 200 got $get_code"
  exit 1
fi

update_resp=$(curl -s -w "\n%{http_code}" -X PUT "$BASE_URL/api/v1/tasks/$TASK_ID" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"Updated Task","description":"Updated","priority":"Low"}')
update_code=$(echo "$update_resp" | tail -n 1)
if [ "$update_code" != "200" ]; then
  echo "FAILED: update task expected 200 got $update_code"
  exit 1
fi

delete_resp=$(curl -s -w "\n%{http_code}" -X DELETE "$BASE_URL/api/v1/tasks/$TASK_ID" \
  -H "Authorization: Bearer $TOKEN")
delete_code=$(echo "$delete_resp" | tail -n 1)
if [ "$delete_code" != "204" ]; then
  echo "FAILED: delete task expected 204 got $delete_code"
  exit 1
fi

not_found_resp=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/api/v1/tasks/$TASK_ID" \
  -H "Authorization: Bearer $TOKEN")
not_found_code=$(echo "$not_found_resp" | tail -n 1)
if [ "$not_found_code" != "404" ]; then
  echo "FAILED: expected 404 after delete got $not_found_code"
  exit 1
fi

EMAIL="$EMAIL" python3 - <<'PY'
import asyncio
import os
from sqlalchemy import delete
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine
from sqlalchemy.orm import sessionmaker
from app.models import User

async def main():
    url = os.getenv("DATABASE_URL")
    engine = create_async_engine(url, future=True)
    async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    async with async_session() as session:
        await session.execute(delete(User).where(User.email == os.environ["EMAIL"]))
        await session.commit()
    await engine.dispose()

asyncio.run(main())
PY

echo "PASSED"
exit 0
