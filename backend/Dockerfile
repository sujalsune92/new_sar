# syntax=docker/dockerfile:1
# Backend runtime image for FastAPI + RAG pipeline.
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# curl is used for Docker health checks.
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies first for better build cache reuse.
COPY requirements.txt /app/requirements.txt
RUN pip install --upgrade pip \
    && pip install -r /app/requirements.txt \
    && pip install prometheus-fastapi-instrumentator

# Copy only the application assets required at runtime.
COPY backend /app/backend
COPY rag_pipeline /app/rag_pipeline
COPY data /app/data
COPY scripts /app/scripts
COPY tests /app/tests
COPY rules.yaml /app/rules.yaml
COPY sar_safety.py /app/sar_safety.py
COPY conftest.py /app/conftest.py

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --retries=5 CMD curl -fsS http://localhost:8000/health || exit 1

CMD ["uvicorn", "backend.app:app", "--host", "0.0.0.0", "--port", "8000"]
