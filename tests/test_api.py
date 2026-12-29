from fastapi.testclient import TestClient

from airport_ops_assistant.api import APP_VERSION, create_app
from airport_ops_assistant.settings import Settings


def make_client(environment: str = "test") -> TestClient:
    return TestClient(create_app(Settings(environment=environment)))


def test_health_reports_ok():
    response = make_client().get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "version": APP_VERSION, "environment": "test"}


def test_health_reports_environment():
    response = make_client(environment="azure").get("/health")
    assert response.json()["environment"] == "azure"


def test_openapi_describes_health():
    schema = make_client().get("/openapi.json").json()
    assert schema["info"]["title"] == "Airport Ops Assistant"
    assert "/health" in schema["paths"]


def test_unknown_path_returns_404():
    assert make_client().get("/does-not-exist").status_code == 404
