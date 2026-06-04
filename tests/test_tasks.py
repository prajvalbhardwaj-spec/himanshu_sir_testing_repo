import pytest

from tests.utils.factories import task_payload, user_payload


async def _auth_headers(client):
    payload = user_payload()
    register_resp = await client.post("/api/v1/auth/register", json=payload)
    assert register_resp.status_code == 201
    login_resp = await client.post(
        "/api/v1/auth/login",
        data={"username": payload["email"], "password": payload["password"]},
    )
    assert login_resp.status_code == 200
    token = login_resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


@pytest.mark.asyncio
async def test_create_task(client):
    headers = await _auth_headers(client)
    payload = task_payload()
    resp = await client.post("/api/v1/tasks", json=payload, headers=headers)
    assert resp.status_code == 201
    data = resp.json()
    assert data["title"] == payload["title"]
    assert data["description"] == payload["description"]


@pytest.mark.asyncio
async def test_list_tasks(client):
    headers = await _auth_headers(client)
    first = await client.post("/api/v1/tasks", json=task_payload(), headers=headers)
    assert first.status_code == 201
    second = await client.post("/api/v1/tasks", json=task_payload(), headers=headers)
    assert second.status_code == 201

    resp = await client.get("/api/v1/tasks", headers=headers)
    assert resp.status_code == 200
    assert len(resp.json()) >= 2


@pytest.mark.asyncio
async def test_get_task(client):
    headers = await _auth_headers(client)
    created = await client.post("/api/v1/tasks", json=task_payload(), headers=headers)
    task_id = created.json()["id"]

    resp = await client.get(f"/api/v1/tasks/{task_id}", headers=headers)
    assert resp.status_code == 200
    assert resp.json()["id"] == task_id


@pytest.mark.asyncio
async def test_update_task(client):
    headers = await _auth_headers(client)
    created = await client.post("/api/v1/tasks", json=task_payload(), headers=headers)
    task_id = created.json()["id"]

    resp = await client.put(
        f"/api/v1/tasks/{task_id}",
        json={"title": "Updated title"},
        headers=headers,
    )
    assert resp.status_code == 200
    assert resp.json()["title"] == "Updated title"


@pytest.mark.asyncio
async def test_delete_task(client):
    headers = await _auth_headers(client)
    created = await client.post("/api/v1/tasks", json=task_payload(), headers=headers)
    task_id = created.json()["id"]

    resp = await client.delete(f"/api/v1/tasks/{task_id}", headers=headers)
    assert resp.status_code == 204

    get_resp = await client.get(f"/api/v1/tasks/{task_id}", headers=headers)
    assert get_resp.status_code == 404
