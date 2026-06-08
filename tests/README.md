# API Test Scripts

## Prerequisites
- Server must be running at `http://localhost:62020` (or set `BASE_URL` env var)
- Python 3 must be available for JSON parsing

## Usage

```bash
# Run all tests
export BASE_URL=http://localhost:62020
bash tests/run_all.sh

# Run individual test suites
bash tests/test_auth.sh
bash tests/test_tasks.sh
bash tests/test_ai_enhance.sh
```

## Test Files
- `test_auth.sh`       — Register, login, get /me, cleanup
- `test_tasks.sh`      — Full CRUD: POST → GET → PUT → DELETE → 404
- `test_ai_enhance.sh` — AI description enhancement endpoint
- `run_all.sh`         — Runs all test_*.sh scripts, counts PASSED/FAILED
