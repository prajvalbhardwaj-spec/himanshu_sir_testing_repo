COMMIT_MESSAGE: add AI description improvement endpoint and update config

## Features Added
- Added /api/v1/ai/improve endpoint that refines descriptions using LangChain + OpenAI with fallback.
- Added schemas and tests for AI description improvement.

## Files Modified
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/main.py - include AI router and updated env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/schemas.py - add AI request/response schemas
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/database.py - updated env file and DB URL
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/core/security.py - enforce SECRET_KEY from env
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/core/auth.py - updated env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/routers/auth.py - updated env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/routers/tasks.py - updated env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/api_tests/test_auth.py - updated env loading and base URL
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/api_tests/test_tasks.py - updated env loading and base URL
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/seed.py - updated env loading
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/requirements.txt - add LangChain/OpenAI dependencies
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/.env.example - updated defaults and OpenAI settings
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/.env_82208fe9-f12e-4e68-b91a-019ca6d345c9 - updated defaults and OpenAI settings
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/start.sh - use PORT env and port 55338 by default
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/tests/test_auth.sh - add bash auth test
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/tests/test_tasks.sh - add bash tasks CRUD test
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/tests/test_ai.sh - add bash AI improvement test
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/tests/run_all.sh - test runner

## Files Added
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/app/routers/ai.py - AI improvement endpoint
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/.env_91575286-810f-40a8-a720-fdae957cd4e9 - environment configuration
- /Users/mac/Documents/APIX_COMBINE/backend/generator_api/outputs/91575286-810f-40a8-a720-fdae957cd4e9/tests/README.md - test usage info

## Secrets Extracted
- SECRET_KEY -> written to .env_91575286-810f-40a8-a720-fdae957cd4e9
- OPENAI_API_KEY -> written to .env_91575286-810f-40a8-a720-fdae957cd4e9

## DB URLs Resolved
- postgresql+asyncpg://myuser:mypassword@localhost:5432/gen_97f94450d0 -> postgresql+asyncpg://mac:1234@localhost:5432/gen_427cb7187a

## Test Results Summary
- 3 PASSED, 0 FAILED, 0 SKIPPED
