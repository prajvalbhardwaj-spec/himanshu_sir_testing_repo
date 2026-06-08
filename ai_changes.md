COMMIT_MESSAGE: add AI description improvement endpoint and tests
## Features Added
- Added AI endpoint to improve project descriptions using LangChain + OpenAI.
- Added request/response schemas for description improvement payloads.
- Added curl-based bash test suite for auth, tasks, and AI endpoints.

## Files Modified
- app/main.py — include AI router and updated env loading.
- app/database.py — updated env loading and database URL.
- app/core/security.py — moved SECRET_KEY to environment and added validation.
- app/core/auth.py — updated env loading.
- app/routers/auth.py — updated env loading.
- app/routers/tasks.py — updated env loading.
- app/schemas.py — added AI request/response schemas and updated env loading.
- requirements.txt — added langchain, langchain-openai, and openai.
- .env.example — updated DB URL and ports.
- .env_82208fe9-f12e-4e68-b91a-019ca6d345c9 — updated DB URL and base URLs.
- seed.py — updated env loading.
- start.sh — use PORT env default 64046.
- start.bat — use PORT env default 64046.
- tests/test_tasks.sh — fixed priority enum value.
- server_logs.md — added test results.

## Files Added
- app/routers/ai.py — AI description improvement endpoint.
- tests/README.md — test runner instructions.
- tests/test_auth.sh — auth flow tests.
- tests/test_tasks.sh — task CRUD tests.
- tests/test_ai.sh — AI endpoint test.
- tests/run_all.sh — test runner.
- .env_83dd65a4-d4cd-4ee0-9034-ee2cbf04d001 — runtime environment.
- ai_changes.md — change summary.

## Secrets Extracted
- SECRET_KEY -> written to .env_83dd65a4-d4cd-4ee0-9034-ee2cbf04d001

## DB URLs Resolved
- postgresql+asyncpg://myuser:mypassword@localhost:5432/gen_97f94450d0 -> postgresql+asyncpg://mac:1234@localhost:5432/gen_0259c53c99

## Test Results Summary
- 3 PASSED, 0 FAILED, 0 SKIPPED
