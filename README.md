# Task Management API

FastAPI backend for a task management app with JWT auth and task CRUD.

## Features
- User registration and login
- JWT authentication
- CRUD tasks (title, description, priority)
- Offset pagination
- PostgreSQL + async SQLAlchemy

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Create the environment file:

```
cp .env.example .env_82208fe9-f12e-4e68-b91a-019ca6d345c9
```

## Run

```bash
bash ./start.sh
```

## Seed

```bash
python3 seed.py
```

## API Endpoints

Base prefix: `/api/v1`

- `POST /api/v1/auth/register` — Register user
- `POST /api/v1/auth/login` — Login (OAuth2 password)
- `GET /api/v1/auth/me` — Current user
- `POST /api/v1/tasks` — Create task
- `GET /api/v1/tasks` — List tasks (offset, limit)
- `GET /api/v1/tasks/{task_id}` — Retrieve task
- `PUT /api/v1/tasks/{task_id}` — Update task
- `DELETE /api/v1/tasks/{task_id}` — Delete task
- `GET /health` — Health check

## Tests

```bash
python3 api_tests/test_auth.py
python3 api_tests/test_tasks.py
```

## Docker

```bash
docker build -t task-management-api .
docker run -p 46319:46319 --env-file .env_82208fe9-f12e-4e68-b91a-019ca6d345c9 task-management-api
```

## Project Tree

```
app/
  core/
  routers/
  database.py
  main.py
  models.py
  schemas.py
api_tests/
  test_auth.py
  test_tasks.py
seed.py
start.sh
start.bat
requirements.txt
Dockerfile
docker-compose.yml
Makefile
```
