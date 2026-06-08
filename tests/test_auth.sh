#!/bin/bash
# Test auth endpoints: register -> login -> /me -> cleanup
BASE_URL=${BASE_URL:-http://localhost:62020}
API="${BASE_URL}/api/v1/auth"

TIMESTAMP=$(date +%s)
TEST_EMAIL="testuser_${TIMESTAMP}@example.com"
TEST_PASSWORD="TestPassword123!"

FAILED=""

echo "=== AUTH TESTS ==="

# 1. Register
echo -n "[1] POST /auth/register ... "
REGISTER_RESP=$(curl -s -w "\n%{http_code}" -X POST "${API}/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${TEST_EMAIL}\",\"password\":\"${TEST_PASSWORD}\"}")
REGISTER_CODE=$(echo "$REGISTER_RESP" | tail -n 1)
REGISTER_BODY=$(echo "$REGISTER_RESP" | sed '$d')

if [ "$REGISTER_CODE" = "201" ]; then
  echo "PASS (HTTP $REGISTER_CODE)"
else
  echo "FAIL (HTTP $REGISTER_CODE) body: $REGISTER_BODY"
  FAILED="$FAILED register"
fi

# 2. Login
echo -n "[2] POST /auth/login ... "
LOGIN_RESP=$(curl -s -w "\n%{http_code}" -X POST "${API}/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=${TEST_EMAIL}&password=${TEST_PASSWORD}")
LOGIN_CODE=$(echo "$LOGIN_RESP" | tail -n 1)
LOGIN_BODY=$(echo "$LOGIN_RESP" | sed '$d')

if [ "$LOGIN_CODE" = "200" ]; then
  echo "PASS (HTTP $LOGIN_CODE)"
  TOKEN=$(echo "$LOGIN_BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('access_token',''))")
else
  echo "FAIL (HTTP $LOGIN_CODE) body: $LOGIN_BODY"
  FAILED="$FAILED login"
  TOKEN=""
fi

# 3. GET /me
if [ -n "$TOKEN" ]; then
  echo -n "[3] GET /auth/me ... "
  ME_RESP=$(curl -s -w "\n%{http_code}" -X GET "${API}/me" \
    -H "Authorization: Bearer ${TOKEN}")
  ME_CODE=$(echo "$ME_RESP" | tail -n 1)
  ME_BODY=$(echo "$ME_RESP" | sed '$d')

  if [ "$ME_CODE" = "200" ]; then
    echo "PASS (HTTP $ME_CODE)"
  else
    echo "FAIL (HTTP $ME_CODE) body: $ME_BODY"
    FAILED="$FAILED me"
  fi
else
  echo "[3] GET /auth/me ... SKIP (no token)"
fi

# 4. Duplicate register -> 409
echo -n "[4] POST /auth/register (duplicate -> 409) ... "
DUP_RESP=$(curl -s -w "\n%{http_code}" -X POST "${API}/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${TEST_EMAIL}\",\"password\":\"${TEST_PASSWORD}\"}")
DUP_CODE=$(echo "$DUP_RESP" | tail -n 1)

if [ "$DUP_CODE" = "409" ]; then
  echo "PASS (HTTP $DUP_CODE)"
else
  echo "FAIL (expected 409, got HTTP $DUP_CODE)"
  FAILED="$FAILED duplicate-register"
fi

# 5. Invalid login -> 401
echo -n "[5] POST /auth/login (bad password -> 401) ... "
BAD_LOGIN=$(curl -s -w "\n%{http_code}" -X POST "${API}/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=${TEST_EMAIL}&password=wrongpassword")
BAD_CODE=$(echo "$BAD_LOGIN" | tail -n 1)

if [ "$BAD_CODE" = "401" ]; then
  echo "PASS (HTTP $BAD_CODE)"
else
  echo "FAIL (expected 401, got HTTP $BAD_CODE)"
  FAILED="$FAILED bad-login"
fi

echo ""
if [ -z "$FAILED" ]; then
  echo "PASSED"
  exit 0
else
  echo "FAILED: $FAILED"
  exit 1
fi
