# Pydantic schemas for API requests and responses.
from datetime import datetime
from typing import Optional

from dotenv import load_dotenv
from pydantic import BaseModel, ConfigDict, EmailStr

from app.models import PriorityLevel

load_dotenv('.env_82208fe9-f12e-4e68-b91a-019ca6d345c9', override=True)


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class TokenData(BaseModel):
    email: Optional[str] = None


class UserCreate(BaseModel):
    email: EmailStr
    password: str


class UserRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    email: EmailStr
    is_active: bool
    created_at: datetime
    updated_at: Optional[datetime] = None


class TaskBase(BaseModel):
    title: str
    description: str
    priority: PriorityLevel


class TaskCreate(TaskBase):
    pass


class TaskUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    priority: Optional[PriorityLevel] = None


class TaskRead(TaskBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    created_at: datetime
    updated_at: Optional[datetime] = None
