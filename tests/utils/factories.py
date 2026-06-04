import uuid

from dotenv import load_dotenv

from app.core.security import create_access_token, get_password_hash
from app.models import PriorityLevel, Task, User

load_dotenv('.env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71', override=True)


def build_user_payload() -> dict:
    return {
        "email": f"user_{uuid.uuid4().hex}@example.com",
        "password": "StrongPass123!",
    }


def build_task_payload() -> dict:
    return {
        "title": f"Task {uuid.uuid4().hex[:8]}",
        "description": "Draft task description.",
        "priority": PriorityLevel.high.value,
    }


async def create_user(db_session, email: str | None = None, password: str = "StrongPass123!") -> User:
    user = User(
        email=email or f"user_{uuid.uuid4().hex}@example.com",
        hashed_password=get_password_hash(password),
        is_active=True,
    )
    db_session.add(user)
    await db_session.commit()
    await db_session.refresh(user)
    return user


async def create_task(
    db_session,
    user_id: int,
    title: str | None = None,
    description: str = "Seeded task description.",
    priority: PriorityLevel = PriorityLevel.high,
) -> Task:
    task = Task(
        user_id=user_id,
        title=title or f"Task {uuid.uuid4().hex[:8]}",
        description=description,
        priority=priority,
    )
    db_session.add(task)
    await db_session.commit()
    await db_session.refresh(task)
    return task


def build_auth_header(user: User) -> dict:
    token = create_access_token({"sub": user.email})
    return {"Authorization": f"Bearer {token}"}
