#!/bin/bash
set -e

BASE_URL=${BASE_URL:-http://localhost:64046}
export BASE_URL

passed=0
failed=0

for test_file in tests/test_*.sh; do
  if [ ! -f "$test_file" ]; then
    continue
  fi
  echo "Running $test_file"
  if bash "$test_file"; then
    passed=$((passed+1))
  else
    failed=$((failed+1))
  fi
done

echo "Passed: $passed"
echo "Failed: $failed"

if [ "$failed" -ne 0 ]; then
  exit 1
fi

exit 0
