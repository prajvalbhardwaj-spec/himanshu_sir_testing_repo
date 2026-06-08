#!/usr/bin/env bash
set -e
PORT=${PORT:-64046}
export PORT
export PYTHONUNBUFFERED=1

if [ ! -d ".venv" ]; then
  python3 -m venv .venv
fi
source .venv/bin/activate
pip install -r requirements.txt

exec uvicorn app.main:app --host 0.0.0.0 --port "$PORT"
