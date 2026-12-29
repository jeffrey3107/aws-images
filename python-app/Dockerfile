# Shared by every Python app that uses uv and keeps its code in an "app" package.
FROM python:3.15-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a

COPY --from=ghcr.io/astral-sh/uv:0.14.0 /uv /usr/local/bin/uv

ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 UV_PYTHON_DOWNLOADS=never UV_LINK_MODE=copy
WORKDIR /srv

COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-cache

COPY app ./app

# Not root, and unable to change its own code.
RUN useradd --system --no-create-home --uid 10001 runner
USER 10001

ENV PATH="/srv/.venv/bin:$PATH" HOST=0.0.0.0
CMD ["python", "-m", "app"]
