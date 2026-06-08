@echo off
if "%PORT%"=="" set PORT=64046
set PYTHONUNBUFFERED=1

if not exist .venv (
  python -m venv .venv
)
call .venv\Scripts\activate
pip install -r requirements.txt

uvicorn app.main:app --host 0.0.0.0 --port %PORT%
