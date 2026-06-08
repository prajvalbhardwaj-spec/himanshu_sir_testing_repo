# FastAPI application entrypoint.
import os

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.database import Base, engine
from app.routers import ai_enhance, auth, tasks

load_dotenv('.env_82208fe9-f12e-4e68-b91a-019ca6d345c9', override=True)

API_PREFIX = os.getenv("API_PREFIX", "/api/v1")

app = FastAPI(title="task management", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
async def on_startup() -> None:
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)


@app.get("/health")
async def health_check() -> dict:
    return {"status": "ok"}


app.include_router(auth.router, prefix=API_PREFIX)
app.include_router(tasks.router, prefix=API_PREFIX)
app.include_router(ai_enhance.router, prefix=API_PREFIX)
