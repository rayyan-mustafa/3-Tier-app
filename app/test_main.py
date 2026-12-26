import os
os.environ["DATABASE_URL"] = "sqlite:///./test.db"

from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_health():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json() == {"status": "ok"}

def test_create_and_list_tasks():
    res = client.post("/tasks", json={"title": "ci test task"})
    assert res.status_code == 200
    assert res.json()["title"] == "ci test task"

    res = client.get("/tasks")
    assert res.status_code == 200
    assert any(t["title"] == "ci test task" for t in res.json())