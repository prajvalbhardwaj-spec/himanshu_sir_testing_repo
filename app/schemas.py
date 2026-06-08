# Pydantic schemas for API requests and responses.
from datetime import datetime
from typing import Optional

from dotenv import load_dotenv
from pydantic import BaseModel, ConfigDict, EmailStr

from app.models import PriorityLevel

load_dotenv('.env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b', override=True)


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


class DescriptionImproveRequest(BaseModel):
    description: str
    project_name: Optional[str] = None
    goals: Optional[str] = None
    target_audience: Optional[str] = None
    tone: Optional[str] = None


class DescriptionImproveResponse(BaseModel):
    improved_description: str
