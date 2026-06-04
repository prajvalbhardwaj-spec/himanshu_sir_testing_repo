#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:55338}
EMAIL="user_$(python3 -c 'import uuid; print(uuid.uuid4().hex[:8])')@example.com"
PASSWORD="TestPassword123!"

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

me_resp=$(curl --max-time 60 -s "$BASE_URL/api/v1/auth/me" \
  -H "Authorization: Bearer $token")

me_email=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("email",""))' "$me_resp" 2>/dev/null || true)

if [ "$me_email" != "$EMAIL" ]; then
  echo "FAILED: me returned wrong user $me_resp"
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
