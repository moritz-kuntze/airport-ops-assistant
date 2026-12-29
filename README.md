# airport-ops-assistant

An AI assistant for airport operations: staff report a disruption in plain language, and the assistant classifies it, finds the right procedure with sources, drafts a ticket and creates it after human approval.

Part of a learning portfolio for AI & automation engineering. Uses public documents and a simulated ticket system only.

## Setup
1. Install [uv](https://docs.astral.sh/uv/)
2. `uv sync`
3. `uv run pre-commit install`
4. `uv run pytest`

## Status
- [x] Repository and tooling
- [ ] Walking skeleton: FastAPI health endpoint, Docker, deployment to Azure
