# Shared by every Python app that uses uv and keeps its code in an "app" package.
FROM python:3.13-slim@sha256:8ecf205d1da0963036b80808e1d91b2a92c6eb305ecf9e663b5b4934e33d0f1f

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
