#!/bin/bash
BASE_URL=${BASE_URL:-http://localhost:64969}
ENV_FILE=${ENV_FILE:-.env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b}

set -euo pipefail

set -a
source "$ENV_FILE"
set +a

EMAIL="ai_$(python3 -c 'import uuid; print(uuid.uuid4().hex[:8])')@example.com"
PASSWORD="AiPassword123!"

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

expected_code=200
if [ -z "${OPENAI_API_KEY:-}" ]; then
  expected_code=503
fi

ai_resp=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/ai/improve-description" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"project_name":"Task Manager","description":"A tool to track tasks.","goals":"Improve organization.","target_audience":"Small teams","tone":"Professional"}')
ai_body=$(echo "$ai_resp" | head -n 1)
ai_code=$(echo "$ai_resp" | tail -n 1)

if [ "$ai_code" != "$expected_code" ]; then
  echo "FAILED: AI endpoint expected $expected_code got $ai_code"
  exit 1
fi

if [ "$expected_code" = "200" ]; then
  improved=$(echo "$ai_body" | python3 -c 'import json,sys; print(json.load(sys.stdin)["improved_description"])')
  if [ -z "$improved" ]; then
    echo "FAILED: improved description empty"
    exit 1
  fi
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
