COMMIT_MESSAGE: Add AI description improvement endpoint and pytest coverage

## Features Added
- Added /api/v1/ai/improve endpoint to enhance descriptions using LangChain and OpenAI
- Added pytest suite for auth and task CRUD flows with async DB setup

## Files Modified
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/main.py — register AI router and update env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/database.py — enforce DATABASE_URL from env
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/core/security.py — enforce SECRET_KEY from env
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/core/auth.py — update env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/routers/auth.py — update env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/routers/tasks.py — update env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/schemas.py — add AI request/response schemas
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/requirements.txt — add langchain/openai and pytest deps
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/pytest.ini — align asyncio loop scope
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/tests/conftest.py — add async DB setup for tests
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/.env.example — update DB URL and OpenAI key placeholder
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/.env_82208fe9-f12e-4e68-b91a-019ca6d345c9 — update DB URL and base URLs
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/start.sh — use configured port
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/.gitignore — ignore .code_index
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/api_tests/test_auth.py — update env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/api_tests/test_tasks.py — update env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/seed.py — update env loading

## Files Added
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/app/routers/ai.py — AI description improvement endpoint
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/.env_5ebb87b6-64fd-44aa-a101-7a1b49d7b84d — new environment configuration
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/tests/__init__.py — tests package
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/tests/utils/__init__.py — tests utils package
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/tests/utils/factories.py — request payload factories
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/tests/test_auth.py — auth endpoint tests
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/5ebb87b6-64fd-44aa-a101-7a1b49d7b84d/tests/test_tasks.py — task CRUD endpoint tests

## Secrets Extracted
- DATABASE_URL -> written to .env_5ebb87b6-64fd-44aa-a101-7a1b49d7b84d
- SECRET_KEY -> written to .env_5ebb87b6-64fd-44aa-a101-7a1b49d7b84d
- OPENAI_API_KEY -> written to .env_5ebb87b6-64fd-44aa-a101-7a1b49d7b84d

## DB URLs Resolved
- postgresql+asyncpg://myuser:mypassword@localhost:5432/gen_97f94450d0 -> postgresql+asyncpg://mac:1234@localhost:5432/gen_47471f7f64

## Test Results Summary
- 7 PASSED, 0 FAILED, 0 SKIPPED
