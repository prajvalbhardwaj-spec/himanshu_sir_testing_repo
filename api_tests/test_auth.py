# API test for auth endpoints.
from dotenv import load_dotenv
load_dotenv('.env_5ebb87b6-64fd-44aa-a101-7a1b49d7b84d', override=True)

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
    email = f"user_{uuid.uuid4().hex[:8]}@example.com"
    password = "TestPassword123!"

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
    if register_res.stderr:
        pass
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

    me_cmd = [
        "curl",
        "--max-time",
        "60",
        "-s",
        f"{base_url}/api/v1/auth/me",
        "-H",
        f"Authorization: Bearer {token}",
    ]
    me_res = run_curl(me_cmd)
    if me_res.returncode != 0:
        print(f"FAILED: me curl error {me_res.stderr.strip()}")
        return 1
    try:
        me_data = json.loads(me_res.stdout)
    except json.JSONDecodeError:
        print("FAILED: me response not JSON")
        return 1
    if me_data.get("email") != email:
        print("FAILED: me returned wrong user")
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
