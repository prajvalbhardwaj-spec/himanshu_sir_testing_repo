#!/bin/bash
# Test task CRUD endpoints: POST -> GET list -> GET by id -> PUT -> DELETE -> 404
BASE_URL=${BASE_URL:-http://localhost:62020}
AUTH_API="${BASE_URL}/api/v1/auth"
TASKS_API="${BASE_URL}/api/v1/tasks"

TIMESTAMP=$(date +%s)
TEST_EMAIL="taskuser_${TIMESTAMP}@example.com"
TEST_PASSWORD="TaskPassword123!"

FAILED=""

echo "=== TASK TESTS ==="

# Setup: register + login
REGISTER=$(curl -s -X POST "${AUTH_API}/register" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${TEST_EMAIL}\",\"password\":\"${TEST_PASSWORD}\"}")

LOGIN_RESP=$(curl -s -X POST "${AUTH_API}/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=${TEST_EMAIL}&password=${TEST_PASSWORD}")

TOKEN=$(echo "$LOGIN_RESP" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('access_token',''))")

if [ -z "$TOKEN" ]; then
  echo "SETUP FAILED: could not get auth token"
  echo "FAILED: setup"
  exit 1
fi

AUTH_HEADER="Authorization: Bearer ${TOKEN}"

# 1. Create task
echo -n "[1] POST /tasks ... "
CREATE_RESP=$(curl -s -w "\n%{http_code}" -X POST "${TASKS_API}" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"title":"Test Task","description":"A test task description","priority":"High"}')
CREATE_CODE=$(echo "$CREATE_RESP" | tail -n 1)
CREATE_BODY=$(echo "$CREATE_RESP" | sed '$d')

if [ "$CREATE_CODE" = "201" ]; then
  echo "PASS (HTTP $CREATE_CODE)"
  TASK_ID=$(echo "$CREATE_BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('id',''))")
else
  echo "FAIL (HTTP $CREATE_CODE) body: $CREATE_BODY"
  FAILED="$FAILED create-task"
  TASK_ID=""
fi

# 2. List tasks
echo -n "[2] GET /tasks ... "
LIST_RESP=$(curl -s -w "\n%{http_code}" -X GET "${TASKS_API}" \
  -H "$AUTH_HEADER")
LIST_CODE=$(echo "$LIST_RESP" | tail -n 1)
LIST_BODY=$(echo "$LIST_RESP" | sed '$d')

if [ "$LIST_CODE" = "200" ]; then
  echo "PASS (HTTP $LIST_CODE)"
else
  echo "FAIL (HTTP $LIST_CODE) body: $LIST_BODY"
  FAILED="$FAILED list-tasks"
fi

# 3. Get single task
if [ -n "$TASK_ID" ]; then
  echo -n "[3] GET /tasks/${TASK_ID} ... "
  GET_RESP=$(curl -s -w "\n%{http_code}" -X GET "${TASKS_API}/${TASK_ID}" \
    -H "$AUTH_HEADER")
  GET_CODE=$(echo "$GET_RESP" | tail -n 1)
  GET_BODY=$(echo "$GET_RESP" | sed '$d')

  if [ "$GET_CODE" = "200" ]; then
    echo "PASS (HTTP $GET_CODE)"
  else
    echo "FAIL (HTTP $GET_CODE) body: $GET_BODY"
    FAILED="$FAILED get-task"
  fi
else
  echo "[3] GET /tasks/:id ... SKIP (no task id)"
fi

# 4. Update task
if [ -n "$TASK_ID" ]; then
  echo -n "[4] PUT /tasks/${TASK_ID} ... "
  PUT_RESP=$(curl -s -w "\n%{http_code}" -X PUT "${TASKS_API}/${TASK_ID}" \
    -H "Content-Type: application/json" \
    -H "$AUTH_HEADER" \
    -d '{"title":"Updated Task","description":"Updated description","priority":"Low"}')
  PUT_CODE=$(echo "$PUT_RESP" | tail -n 1)
  PUT_BODY=$(echo "$PUT_RESP" | sed '$d')

  if [ "$PUT_CODE" = "200" ]; then
    echo "PASS (HTTP $PUT_CODE)"
  else
    echo "FAIL (HTTP $PUT_CODE) body: $PUT_BODY"
    FAILED="$FAILED update-task"
  fi
else
  echo "[4] PUT /tasks/:id ... SKIP (no task id)"
fi

# 5. Delete task
if [ -n "$TASK_ID" ]; then
  echo -n "[5] DELETE /tasks/${TASK_ID} ... "
  DEL_RESP=$(curl -s -w "\n%{http_code}" -X DELETE "${TASKS_API}/${TASK_ID}" \
    -H "$AUTH_HEADER")
  DEL_CODE=$(echo "$DEL_RESP" | tail -n 1)

  if [ "$DEL_CODE" = "204" ]; then
    echo "PASS (HTTP $DEL_CODE)"
  else
    echo "FAIL (HTTP $DEL_CODE)"
    FAILED="$FAILED delete-task"
  fi
else
  echo "[5] DELETE /tasks/:id ... SKIP (no task id)"
fi

# 6. Get deleted task -> 404
if [ -n "$TASK_ID" ]; then
  echo -n "[6] GET /tasks/${TASK_ID} (deleted -> 404) ... "
  GONE_RESP=$(curl -s -w "\n%{http_code}" -X GET "${TASKS_API}/${TASK_ID}" \
    -H "$AUTH_HEADER")
  GONE_CODE=$(echo "$GONE_RESP" | tail -n 1)

  if [ "$GONE_CODE" = "404" ]; then
    echo "PASS (HTTP $GONE_CODE)"
  else
    echo "FAIL (expected 404, got HTTP $GONE_CODE)"
    FAILED="$FAILED task-404"
  fi
else
  echo "[6] GET /tasks/:id (404) ... SKIP (no task id)"
fi

echo ""
if [ -z "$FAILED" ]; then
  echo "PASSED"
  exit 0
else
  echo "FAILED: $FAILED"
  exit 1
fi
