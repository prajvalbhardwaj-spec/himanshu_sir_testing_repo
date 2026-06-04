import uuid

import pytest
from dotenv import load_dotenv

from app.core.security import get_password_hash
from app.models import User
from tests.utils.factories import build_user_payload, create_user

load_dotenv('.env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71', override=True)


@pytest.mark.asyncio
async def test_register(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    payload = build_user_payload()
    response = await client.post("/api/v1/auth/register", json=payload)

    assert response.status_code == 201
    data = response.json()
    assert data["email"] == payload["email"]


@pytest.mark.asyncio
async def test_login_and_me(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    password = "LoginPass123!"
    email = f"login_{uuid.uuid4().hex}@example.com"
    user = User(email=email, hashed_password=get_password_hash(password), is_active=True)
    db_session.add(user)
    await db_session.commit()
    await db_session.refresh(user)

    response = await client.post(
        "/api/v1/auth/login",
        data={"username": email, "password": password},
    )
    assert response.status_code == 200
    token = response.json()["access_token"]

    me_response = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert me_response.status_code == 200
    assert me_response.json()["email"] == email


@pytest.mark.asyncio
async def test_invalid_token(client, db_session):
    await create_user(db_session)
    await create_user(db_session)

    response = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": "Bearer invalid.token.value"},
    )
    assert response.status_code == 401
