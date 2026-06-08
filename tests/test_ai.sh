#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:64046}

response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/ai/improve-description" \
  -H "Content-Type: application/json" \
  -d '{"description":"A short project summary that could be clearer."}')
body=$(echo "$response" | head -n 1)
code=$(echo "$response" | tail -n 1)

if [ "$code" -eq 200 ]; then
  improved=$(python3 - <<PY
import json
try:
    data=json.loads('''$body''')
    print(data.get('improved_description',''))
except Exception:
    print('')
PY
)
  if [ -z "$improved" ]; then
    echo "FAILED: improved description missing"
    exit 1
  fi
elif [ "$code" -eq 400 ]; then
  detail=$(python3 - <<PY
import json
try:
    data=json.loads('''$body''')
    print(data.get('detail',''))
except Exception:
    print('')
PY
)
  if [[ "$detail" != *"OPENAI_API_KEY"* ]]; then
    echo "FAILED: unexpected 400 detail"
    exit 1
  fi
else
  echo "FAILED: ai $code $body"
  exit 1
fi

echo "PASSED"
exit 0
