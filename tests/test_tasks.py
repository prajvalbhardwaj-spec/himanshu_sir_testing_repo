import pytest
from dotenv import load_dotenv

from app.models import PriorityLevel
from tests.utils.factories import build_auth_header, build_task_payload, create_task, create_user

load_dotenv('.env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71', override=True)


@pytest.mark.asyncio
async def test_create_task(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    user = await create_user(db_session)
    await create_task(db_session, user.id, priority=PriorityLevel.high)
    await create_task(db_session, user.id, priority=PriorityLevel.low)

    payload = build_task_payload()
    response = await client.post(
        "/api/v1/tasks",
        json=payload,
        headers=build_auth_header(user),
    )

    assert response.status_code == 201
    data = response.json()
    assert data["title"] == payload["title"]
    assert data["description"] == payload["description"]


@pytest.mark.asyncio
async def test_list_tasks(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    user = await create_user(db_session)
    await create_task(db_session, user.id, priority=PriorityLevel.high)
    await create_task(db_session, user.id, priority=PriorityLevel.low)
    await create_task(db_session, user.id, priority=PriorityLevel.high)

    response = await client.get(
        "/api/v1/tasks",
        headers=build_auth_header(user),
    )

    assert response.status_code == 200
    data = response.json()
    assert len(data) >= 2


@pytest.mark.asyncio
async def test_get_task(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    user = await create_user(db_session)
    task = await create_task(db_session, user.id, priority=PriorityLevel.high)
    await create_task(db_session, user.id, priority=PriorityLevel.low)

    response = await client.get(
        f"/api/v1/tasks/{task.id}",
        headers=build_auth_header(user),
    )

    assert response.status_code == 200
    assert response.json()["id"] == task.id


@pytest.mark.asyncio
async def test_update_task(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    user = await create_user(db_session)
    task = await create_task(db_session, user.id, priority=PriorityLevel.low)
    await create_task(db_session, user.id, priority=PriorityLevel.high)

    response = await client.put(
        f"/api/v1/tasks/{task.id}",
        json={"title": "Updated title", "priority": PriorityLevel.high.value},
        headers=build_auth_header(user),
    )

    assert response.status_code == 200
    assert response.json()["title"] == "Updated title"


@pytest.mark.asyncio
async def test_delete_task(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    user = await create_user(db_session)
    task = await create_task(db_session, user.id, priority=PriorityLevel.high)
    await create_task(db_session, user.id, priority=PriorityLevel.low)

    response = await client.delete(
        f"/api/v1/tasks/{task.id}",
        headers=build_auth_header(user),
    )

    assert response.status_code == 204

    follow_up = await client.get(
        f"/api/v1/tasks/{task.id}",
        headers=build_auth_header(user),
    )
    assert follow_up.status_code == 404
