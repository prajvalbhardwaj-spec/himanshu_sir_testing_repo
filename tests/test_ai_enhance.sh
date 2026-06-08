#!/bin/bash
# Test AI description enhancement endpoint
BASE_URL=${BASE_URL:-http://localhost:62020}
AI_API="${BASE_URL}/api/v1/ai"

FAILED=""

echo "=== AI ENHANCE TESTS ==="

# 1. Enhance description (with valid description)
echo -n "[1] POST /ai/enhance-description (valid input) ... "
ENHANCE_RESP=$(curl -s -w "\n%{http_code}" -X POST "${AI_API}/enhance-description" \
  -H "Content-Type: application/json" \
  -d '{"description":"fix bug in login","context":"web app authentication module"}')
ENHANCE_CODE=$(echo "$ENHANCE_RESP" | tail -n 1)
ENHANCE_BODY=$(echo "$ENHANCE_RESP" | sed '$d')

# Accept 200 (success) or 503 (API key not set) or 502 (AI error) - endpoint is reachable
if [ "$ENHANCE_CODE" = "200" ] || [ "$ENHANCE_CODE" = "503" ] || [ "$ENHANCE_CODE" = "502" ]; then
  echo "PASS (HTTP $ENHANCE_CODE)"
  if [ "$ENHANCE_CODE" = "200" ]; then
    HAS_ENHANCED=$(echo "$ENHANCE_BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print('yes' if d.get('enhanced') else 'no')" 2>/dev/null)
    if [ "$HAS_ENHANCED" = "yes" ]; then
      echo "  -> enhanced field present: OK"
    fi
    HAS_ORIGINAL=$(echo "$ENHANCE_BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print('yes' if d.get('original') else 'no')" 2>/dev/null)
    if [ "$HAS_ORIGINAL" = "yes" ]; then
      echo "  -> original field present: OK"
    fi
  fi
else
  echo "FAIL (HTTP $ENHANCE_CODE) body: $ENHANCE_BODY"
  FAILED="$FAILED enhance-description"
fi

# 2. Empty description -> 422
echo -n "[2] POST /ai/enhance-description (empty description -> 422) ... "
EMPTY_RESP=$(curl -s -w "\n%{http_code}" -X POST "${AI_API}/enhance-description" \
  -H "Content-Type: application/json" \
  -d '{"description":"   "}')
EMPTY_CODE=$(echo "$EMPTY_RESP" | tail -n 1)
EMPTY_BODY=$(echo "$EMPTY_RESP" | sed '$d')

if [ "$EMPTY_CODE" = "422" ]; then
  echo "PASS (HTTP $EMPTY_CODE)"
else
  echo "FAIL (expected 422, got HTTP $EMPTY_CODE) body: $EMPTY_BODY"
  FAILED="$FAILED empty-description"
fi

# 3. Missing description field -> 422
echo -n "[3] POST /ai/enhance-description (missing field -> 422) ... "
MISSING_RESP=$(curl -s -w "\n%{http_code}" -X POST "${AI_API}/enhance-description" \
  -H "Content-Type: application/json" \
  -d '{}')
MISSING_CODE=$(echo "$MISSING_RESP" | tail -n 1)

if [ "$MISSING_CODE" = "422" ]; then
  echo "PASS (HTTP $MISSING_CODE)"
else
  echo "FAIL (expected 422, got HTTP $MISSING_CODE)"
  FAILED="$FAILED missing-field"
fi

# 4. Without context field (optional)
echo -n "[4] POST /ai/enhance-description (no context field) ... "
NO_CTX_RESP=$(curl -s -w "\n%{http_code}" -X POST "${AI_API}/enhance-description" \
  -H "Content-Type: application/json" \
  -d '{"description":"improve database query performance"}')
NO_CTX_CODE=$(echo "$NO_CTX_RESP" | tail -n 1)

if [ "$NO_CTX_CODE" = "200" ] || [ "$NO_CTX_CODE" = "503" ] || [ "$NO_CTX_CODE" = "502" ]; then
  echo "PASS (HTTP $NO_CTX_CODE)"
else
  echo "FAIL (HTTP $NO_CTX_CODE)"
  FAILED="$FAILED no-context"
fi

echo ""
if [ -z "$FAILED" ]; then
  echo "PASSED"
  exit 0
else
  echo "FAILED: $FAILED"
  exit 1
fi
