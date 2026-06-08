@echo off
set PORT=46319
set PYTHONUNBUFFERED=1

if not exist .venv (
  python -m venv .venv
)
call .venv\Scripts\activate
pip install -r requirements.txt

uvicorn app.main:app --host 0.0.0.0 --port %PORT%
0 --port 46319
