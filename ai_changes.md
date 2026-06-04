COMMIT_MESSAGE: Add AI description improvement endpoint and pytest suite

## Features Added
- Added /api/v1/ai/improve-description endpoint that uses LangChain + OpenAI to enhance user descriptions.
- Added schemas and utilities for AI description improvement.
- Generated pytest suite with async DB fixtures and task/auth coverage.

## Files Modified
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/main.py — include AI router and updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/database.py — updated env loading and DB URL.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/core/auth.py — updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/core/security.py — moved SECRET_KEY to env and updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/routers/auth.py — updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/routers/tasks.py — updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/schemas.py — added AI request/response schemas.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/seed.py — updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/requirements.txt — added LangChain/OpenAI and pytest deps.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/start.sh — updated to port 57223.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/api_tests/test_auth.py — updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/api_tests/test_tasks.py — updated env loading.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/pytest.ini — set asyncio loop scope for pytest.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/.env.example — updated DB URL, port, OpenAI settings.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/.env_82208fe9-f12e-4e68-b91a-019ca6d345c9 — updated DB URL, port, OpenAI settings.

## Files Added
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/app/routers/ai.py — AI description improvement endpoint.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/.env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71 — updated environment configuration.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/tests/__init__.py — tests package marker.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/tests/conftest.py — async DB fixtures and client overrides.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/tests/test_auth.py — auth endpoint tests.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/tests/test_tasks.py — task endpoint tests.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/tests/utils/__init__.py — utils package marker.
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71/tests/utils/factories.py — helper factories for tests.

## Secrets Extracted
- SECRET_KEY -> .env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71
- OPENAI_API_KEY -> .env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71

## DB URLs Resolved
- postgresql+asyncpg://myuser:mypassword@localhost:5432/gen_97f94450d0 -> postgresql+asyncpg://mac:1234@localhost:5432/gen_b871f22ccf

## Test Results Summary
- 8 PASSED, 0 FAILED, 0 SKIPPED
