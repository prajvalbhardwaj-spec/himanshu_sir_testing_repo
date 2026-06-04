# API test for task CRUD endpoints.
from dotenv import load_dotenv
load_dotenv('.env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71', override=True)

import asyncio
import json
import os
import subprocess
import sys
import uuid

from sqlalchemy import delete
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker


def run_curl(args: list[str]) -> subprocess.CompletedProcess:
    return subprocess.run(args, capture_output=True, text=True)


def main() -> int:
    base_url = os.getenv("BASE_URL", "http://localhost:46319")
    email = f"taskuser_{uuid.uuid4().hex[:8]}@example.com"
    password = "TaskPassword123!"

    register_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        "-X",
        "POST",
        f"{base_url}/api/v1/auth/register",
        "-H",
        "Content-Type: application/json",
        "-d",
        json.dumps({"email": email, "password": password}),
    ]
    register_res = run_curl(register_cmd)
    if register_res.returncode != 0:
        print(f"FAILED: register curl error {register_res.stderr.strip()}")
        return 1
    try:
        reg_data = json.loads(register_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: register response not JSON")
        return 1
    if "id" not in reg_data:
        print(f"FAILED: register failed {register_res.stdout}")
        return 1

    login_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        "-X",
        "POST",
        f"{base_url}/api/v1/auth/login",
        "-H",
        "Content-Type: application/x-www-form-urlencoded",
        "-d",
        f"username={email}&password={password}",
    ]
    login_res = run_curl(login_cmd)
    if login_res.returncode != 0:
        print(f"FAILED: login curl error {login_res.stderr.strip()}")
        return 1
    try:
        login_data = json.loads(login_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: login response not JSON")
        return 1
    token = login_data.get("access_token")
    if not token:
        print(f"FAILED: login failed {login_res.stdout}")
        return 1

    create_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        "-X",
        "POST",
        f"{base_url}/api/v1/tasks",
        "-H",
        "Content-Type: application/json",
        "-H",
        f"Authorization: Bearer {token}",
        "-d",
        json.dumps({"title": "Test Task", "description": "Task desc", "priority": "High"}),
    ]
    create_res = run_curl(create_cmd)
    if create_res.returncode != 0:
        print(f"FAILED: create task curl error {create_res.stderr.strip()}")
        return 1
    try:
        task_data = json.loads(create_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: create task response not JSON")
        return 1
    task_id = task_data.get("id")
    if not task_id:
        print(f"FAILED: create task failed {create_res.stdout}")
        return 1

    list_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        f"{base_url}/api/v1/tasks",
        "-H",
        f"Authorization: Bearer {token}",
    ]
    list_res = run_curl(list_cmd)
    if list_res.returncode != 0:
        print(f"FAILED: list tasks curl error {list_res.stderr.strip()}")
        return 1
    try:
        list_data = json.loads(list_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: list tasks response not JSON")
        return 1
    if not isinstance(list_data, list):
        print("FAILED: list tasks returned non-list")
        return 1

    get_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        f"{base_url}/api/v1/tasks/{task_id}",
        "-H",
        f"Authorization: Bearer {token}",
    ]
    get_res = run_curl(get_cmd)
    if get_res.returncode != 0:
        print(f"FAILED: get task curl error {get_res.stderr.strip()}")
        return 1
    try:
        get_data = json.loads(get_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: get task response not JSON")
        return 1
    if get_data.get("id") != task_id:
        print("FAILED: get task returned wrong task")
        return 1

    update_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        "-X",
        "PUT",
        f"{base_url}/api/v1/tasks/{task_id}",
        "-H",
        "Content-Type: application/json",
        "-H",
        f"Authorization: Bearer {token}",
        "-d",
        json.dumps({"title": "Updated Task", "priority": "Low"}),
    ]
    update_res = run_curl(update_cmd)
    if update_res.returncode != 0:
        print(f"FAILED: update task curl error {update_res.stderr.strip()}")
        return 1
    try:
        update_data = json.loads(update_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: update task response not JSON")
        return 1
    if update_data.get("title") != "Updated Task":
        print("FAILED: update task did not change title")
        return 1

    delete_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        "-X",
        "DELETE",
        f"{base_url}/api/v1/tasks/{task_id}",
        "-H",
        f"Authorization: Bearer {token}",
    ]
    delete_res = run_curl(delete_cmd)
    if delete_res.returncode != 0:
        print(f"FAILED: delete task curl error {delete_res.stderr.strip()}")
        return 1

    confirm_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        f"{base_url}/api/v1/tasks/{task_id}",
        "-H",
        f"Authorization: Bearer {token}",
    ]
    confirm_res = run_curl(confirm_cmd)
    if confirm_res.returncode != 0:
        print(f"FAILED: confirm delete curl error {confirm_res.stderr.strip()}")
        return 1
    if confirm_res.stdout and "Task not found" not in confirm_res.stdout:
        try:
            confirm_data = json.loads(confirm_res.stdout)
            if confirm_data.get("detail") != "Task not found":
                print("FAILED: delete confirmation unexpected response")
                return 1
        except json.JSONDecodeError:
            print("FAILED: delete confirmation not JSON")
            return 1

    asyncio.run(cleanup_user(email))
    print("PASSED")
    return 0


async def cleanup_user(email: str) -> None:
    database_url = os.getenv("DATABASE_URL")
    if not database_url:
        return
    engine = create_async_engine(database_url, future=True)
    async_session = async_sessionmaker(engine, expire_on_commit=False)
    async with async_session() as session:
        await session.execute(delete_from_email(email))
        await session.commit()
    await engine.dispose()


def delete_from_email(email: str):
    from app.models import User

    return delete(User).where(User.email == email)


if __name__ == "__main__":
    sys.exit(main())
