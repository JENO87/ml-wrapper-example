ARG BASE_IMAGE="python:3.13-slim"
FROM ${BASE_IMAGE}
RUN apt-get update && apt-get install -y git curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
RUN pip install --no-cache-dir git+https://github.com/JENO87/mock-script-repo.git
ENV PYTHONPATH=/app
ENV PYTHONDONTWRITEBYTECODE=1
