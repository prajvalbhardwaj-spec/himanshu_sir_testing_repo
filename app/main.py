# FastAPI application entrypoint.
import os

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.database import Base, engine
from app.routers import auth, tasks
from app.routers import ai

load_dotenv('.env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b', override=True)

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
app.include_router(ai.router, prefix=API_PREFIX)
