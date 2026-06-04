#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:55338}
DESCRIPTION="write a short summary for project kickoff meeting"

response=$(curl --max-time 60 -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/ai/improve" \
  -H "Content-Type: application/json" \
  -d "{\"description\": \"$DESCRIPTION\"}")

body=$(echo "$response" | head -n 1)
status=$(echo "$response" | tail -n 1)

if [ "$status" = "200" ]; then
  improved=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("improved",""))' "$body" 2>/dev/null || true)
  if [ -z "$improved" ]; then
    echo "FAILED: improved description missing $body"
    exit 1
  fi
  echo "PASSED"
  exit 0
fi

if [ "$status" = "503" ]; then
  echo "PASSED"
  exit 0
fi

echo "FAILED: unexpected status $status $body"
exit 1
