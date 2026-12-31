from fastapi.testclient import TestClient

from airport_ops_assistant.api import APP_VERSION, create_app
from airport_ops_assistant.settings import Settings


def make_client(environment: str = "test", commit: str = "unknown") -> TestClient:
    return TestClient(create_app(Settings(environment=environment, commit=commit)))


def test_health_reports_ok():
    response = make_client().get("/health")
    assert response.status_code == 200
    assert response.json() == {
        "status": "ok",
        "version": APP_VERSION,
        "environment": "test",
        "commit": "unknown",
    }


def test_health_reports_environment():
    response = make_client(environment="azure").get("/health")
    assert response.json()["environment"] == "azure"


def test_health_reports_commit():
    sha = "7ba50e37fd8c386054bf78cac15aedd2161496c8"
    response = make_client(commit=sha).get("/health")
    assert response.json()["commit"] == sha


def test_openapi_describes_health():
    schema = make_client().get("/openapi.json").json()
    assert schema["info"]["title"] == "Airport Ops Assistant"
    assert "/health" in schema["paths"]


def test_unknown_path_returns_404():
    assert make_client().get("/does-not-exist").status_code == 404
