#!/bin/bash
# Run all test_*.sh scripts and report PASSED/FAILED counts
BASE_URL=${BASE_URL:-http://localhost:62020}
export BASE_URL

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PASSED=0
FAILED=0
FAILED_NAMES=""

echo "========================================"
echo "  Running all API tests"
echo "  BASE_URL: $BASE_URL"
echo "========================================"
echo ""

for test_script in "$SCRIPT_DIR"/test_*.sh; do
  script_name=$(basename "$test_script")
  echo "----------------------------------------"
  echo "Running: $script_name"
  echo "----------------------------------------"
  bash "$test_script"
  EXIT_CODE=$?
  if [ $EXIT_CODE -eq 0 ]; then
    PASSED=$((PASSED + 1))
    echo "[run_all] $script_name -> PASSED"
  else
    FAILED=$((FAILED + 1))
    FAILED_NAMES="$FAILED_NAMES $script_name"
    echo "[run_all] $script_name -> FAILED"
  fi
  echo ""
done

echo "========================================"
echo "  RESULTS: $PASSED PASSED, $FAILED FAILED"
if [ -n "$FAILED_NAMES" ]; then
  echo "  Failed scripts:$FAILED_NAMES"
fi
echo "========================================"

if [ $FAILED -gt 0 ]; then
  exit 1
fi
exit 0
