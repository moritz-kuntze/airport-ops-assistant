# syntax=docker/dockerfile:1

# ---------- Stage 1: build – install dependencies and the app with uv ----------
FROM python:3.12-slim AS build

COPY --from=ghcr.io/astral-sh/uv:0.14 /uv /bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=0

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

COPY README.md ./
COPY src ./src
RUN uv sync --locked --no-dev --no-editable

# ---------- Stage 2: runtime – only what is needed to run ----------
FROM python:3.12-slim

RUN useradd --create-home --uid 10001 app

WORKDIR /app
COPY --from=build --chown=app:app /app/.venv /app/.venv

ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    OPS_HOST=0.0.0.0 \
    OPS_PORT=8000

USER app
EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2)"

# Build metadata last: it changes on every commit, so everything above stays cached.
ARG GIT_SHA=unknown
ENV OPS_COMMIT=${GIT_SHA}

CMD ["airport-ops-assistant"]
