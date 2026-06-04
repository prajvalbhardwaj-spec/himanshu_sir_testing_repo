#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:55338}
EMAIL="taskuser_$(python3 -c 'import uuid; print(uuid.uuid4().hex[:8])')@example.com"
PASSWORD="TaskPassword123!"

register_resp=$(curl --max-time 60 -s -X POST "$BASE_URL/api/v1/auth/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\": \"$EMAIL\", \"password\": \"$PASSWORD\"}")

user_id=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("id",""))' "$register_resp" 2>/dev/null || true)

if [ -z "$user_id" ]; then
  echo "FAILED: register failed $register_resp"
  exit 1
fi

login_resp=$(curl --max-time 60 -s -X POST "$BASE_URL/api/v1/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=$EMAIL&password=$PASSWORD")

token=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("access_token",""))' "$login_resp" 2>/dev/null || true)

if [ -z "$token" ]; then
  echo "FAILED: login failed $login_resp"
  exit 1
fi

create_resp=$(curl --max-time 60 -s -X POST "$BASE_URL/api/v1/tasks" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $token" \
  -d "{\"title\": \"Test Task\", \"description\": \"Task desc\", \"priority\": \"High\"}")

task_id=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("id",""))' "$create_resp" 2>/dev/null || true)

if [ -z "$task_id" ]; then
  echo "FAILED: create task failed $create_resp"
  exit 1
fi

list_resp=$(curl --max-time 60 -s "$BASE_URL/api/v1/tasks" \
  -H "Authorization: Bearer $token")

list_ok=$(python3 -c 'import json,sys; data=json.loads(sys.argv[1]); print("ok" if isinstance(data, list) else "")' "$list_resp" 2>/dev/null || true)

if [ -z "$list_ok" ]; then
  echo "FAILED: list tasks failed $list_resp"
  exit 1
fi

get_resp=$(curl --max-time 60 -s "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token")

get_id=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("id",""))' "$get_resp" 2>/dev/null || true)

if [ "$get_id" != "$task_id" ]; then
  echo "FAILED: get task failed $get_resp"
  exit 1
fi

update_resp=$(curl --max-time 60 -s -X PUT "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $token" \
  -d "{\"title\": \"Updated Task\", \"priority\": \"Low\"}")

updated_title=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("title",""))' "$update_resp" 2>/dev/null || true)

if [ "$updated_title" != "Updated Task" ]; then
  echo "FAILED: update task failed $update_resp"
  exit 1
fi

delete_resp=$(curl --max-time 60 -s -X DELETE "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token")

confirm_resp=$(curl --max-time 60 -s "$BASE_URL/api/v1/tasks/$task_id" \
  -H "Authorization: Bearer $token")

confirm_detail=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("detail",""))' "$confirm_resp" 2>/dev/null || true)

if [ "$confirm_detail" != "Task not found" ]; then
  echo "FAILED: delete confirmation failed $confirm_resp"
  exit 1
fi

python3 - <<PY
import asyncio
import os
from dotenv import load_dotenv
from sqlalchemy import delete
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker

load_dotenv('.env_91575286-810f-40a8-a720-fdae957cd4e9', override=True)

async def cleanup():
    database_url = os.getenv("DATABASE_URL")
    if not database_url:
        return
    engine = create_async_engine(database_url, future=True)
    session_factory = async_sessionmaker(engine, expire_on_commit=False)
    from app.models import User
    async with session_factory() as session:
        await session.execute(delete(User).where(User.email == "$EMAIL"))
        await session.commit()
    await engine.dispose()

asyncio.run(cleanup())
PY

echo "PASSED"
exit 0
