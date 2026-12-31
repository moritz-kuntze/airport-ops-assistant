"""HTTP API of the Airport Ops Assistant."""

from importlib.metadata import version

from fastapi import FastAPI
from pydantic import BaseModel

from airport_ops_assistant.settings import Settings

APP_VERSION = version("airport-ops-assistant")


class HealthResponse(BaseModel):
    """What the service reports about itself on /health."""

    status: str
    version: str
    environment: str
    commit: str


def create_app(settings: Settings | None = None) -> FastAPI:
    """Build the FastAPI application. Tests pass their own settings."""
    settings = settings or Settings()
    app = FastAPI(
        title="Airport Ops Assistant",
        version=APP_VERSION,
        description="Disruption reports, procedures with sources, human-approved tickets.",
    )

    @app.get("/health", tags=["operations"])
    def health() -> HealthResponse:
        """Tell the platform and monitoring that the service is running, and which build it is."""
        return HealthResponse(
            status="ok",
            version=APP_VERSION,
            environment=settings.environment,
            commit=settings.commit,
        )

    return app


app = create_app()
