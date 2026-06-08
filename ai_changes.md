COMMIT_MESSAGE: add AI description improvement endpoint with OpenAI and LangChain
## Features Added
- Added /api/v1/ai/improve-description endpoint to enhance project descriptions with OpenAI via LangChain.
- Added request/response schemas for AI description improvement payloads.
- Added curl-based test scripts for auth, tasks, and AI endpoints.

## Files Modified
- app/main.py — include AI router and updated env loading.
- app/database.py — updated env file usage and resolved DB URL.
- app/core/security.py — load SECRET_KEY from env with validation.
- app/core/auth.py — updated env loading.
- app/routers/auth.py — updated env loading.
- app/routers/tasks.py — updated env loading.
- app/schemas.py — added AI request/response schemas.
- seed.py — updated env loading.
- README.md — updated env file references, ports, and new endpoint docs.
- requirements.txt — added LangChain/OpenAI dependencies.
- Dockerfile — updated port and health check.
- docker-compose.yml — updated port and env file.
- start.sh — use PORT env and new default.
- start.bat — use PORT env and new default.
- .env.example — resolved DB URL, added test DB URL and OpenAI config.
- .env_82208fe9-f12e-4e68-b91a-019ca6d345c9 — resolved DB URL and OpenAI config.

## Files Added
- app/routers/ai.py — AI description improvement routes.
- .env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b — active environment configuration.
- tests/README.md — test instructions.
- tests/test_auth.sh — auth flow tests.
- tests/test_tasks.sh — tasks CRUD tests.
- tests/test_ai.sh — AI endpoint tests.
- tests/run_all.sh — test runner.

## Secrets Extracted
- SECRET_KEY -> written to .env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b

## DB URLs Resolved
- postgresql+asyncpg://myuser:mypassword@localhost:5432/gen_97f94450d0 -> postgresql+asyncpg://mac:1234@localhost:5432/gen_e28becd8c1

## Test Results Summary
- 10 PASSED, 0 FAILED, 0 SKIPPED
