"""Airport Ops Assistant: an AI assistant for airport operations."""

import uvicorn

from airport_ops_assistant.settings import Settings


def main() -> None:
    """Start the API server: `uv run airport-ops-assistant`."""
    settings = Settings()
    uvicorn.run(
        "airport_ops_assistant.api:app",
        host=settings.host,
        port=settings.port,
        log_level=settings.log_level.lower(),
    )
