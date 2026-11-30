FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# webrtcvad compiles a C extension, so a compiler is needed at install time.
# Build tools are removed again in the same layer to keep the image small.
WORKDIR /srv

COPY requirements.txt .
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && pip install -r requirements.txt \
    && apt-get purge -y --auto-remove build-essential \
    && rm -rf /var/lib/apt/lists/*

# Application code. In development, docker-compose bind-mounts ./app over this
# path so edits on the host are picked up by uvicorn --reload.
COPY app ./app

EXPOSE 8000

# Production default (no reload). docker-compose overrides this for dev.
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${SERVER_PORT:-8000}"]
