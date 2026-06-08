# Seed script to populate initial data.
import asyncio

from dotenv import load_dotenv
from sqlalchemy import select

from app.core.security import get_password_hash
from app.database import AsyncSessionLocal, Base, engine
from app.models import PriorityLevel, Task, User

load_dotenv('.env_83dd65a4-d4cd-4ee0-9034-ee2cbf04d001', override=True)


async def seed() -> None:
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all, checkfirst=True)

    async with AsyncSessionLocal() as session:
        result = await session.execute(select(User))
        users = list(result.scalars().all())
        if users:
            return

        user_list = [
            User(email="alice@example.com", hashed_password=get_password_hash("password1")),
            User(email="bob@example.com", hashed_password=get_password_hash("password2")),
            User(email="cara@example.com", hashed_password=get_password_hash("password3")),
        ]
        session.add_all(user_list)
        await session.flush()

        tasks = []
        for idx, user in enumerate(user_list, start=1):
            tasks.extend(
                [
                    Task(
                        user_id=user.id,
                        title=f"Task {idx}-1",
                        description="Initial seeded task",
                        priority=PriorityLevel.high if idx % 2 == 0 else PriorityLevel.low,
                    ),
                    Task(
                        user_id=user.id,
                        title=f"Task {idx}-2",
                        description="Another seeded task",
                        priority=PriorityLevel.low,
                    ),
                    Task(
                        user_id=user.id,
                        title=f"Task {idx}-3",
                        description="More seeded work",
                        priority=PriorityLevel.high,
                    ),
                ]
            )
        session.add_all(tasks)
        await session.commit()


if __name__ == "__main__":
    asyncio.run(seed())
