import uuid


def user_payload() -> dict:
    return {
        "email": f"user_{uuid.uuid4().hex[:8]}@example.com",
        "password": "StrongPass123!",
    }


def task_payload() -> dict:
    return {
        "title": "Draft proposal",
        "description": "Write a concise proposal for the new project.",
        "priority": "High",
    }
