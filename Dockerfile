# ============================
# Stage 1: Build stage
# ============================
FROM python:3.13-slim AS builder

# Install build dependencies for compiling pydantic-core
RUN apt-get update && \
    apt-get install -y --no-install-recommends gcc python3-dev && \
    pip install --no-cache-dir --upgrade pip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy requirements file
COPY code/python/requirements.txt .

# Install all Python dependencies inside builder
RUN pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir \
        "qdrant-client>=1.7.0" \
        "pydantic>=2.7.0" \
        "pydantic-core>=2.18.0"

# ============================
# Stage 2: Runtime stage
# ============================
FROM python:3.13-slim

WORKDIR /app

# Create a non-root user and group
RUN groupadd -r nlweb && \
    useradd -r -g nlweb -d /app -s /bin/bash nlweb && \
    chown -R nlweb:nlweb /app

USER nlweb

# Copy application code
COPY code/ /app/
COPY static/ /app/static/

# Copy installed packages from builder
COPY --from=builder /usr/local/lib/python3.13/site-packages /usr/local/lib/python3.13/site-packages
COPY --from=builder /usr/local/bin /usr/local/bin

# Expose port
EXPOSE 8000

# Environment variables
ENV NLWEB_OUTPUT_DIR=/app
ENV PYTHONPATH=/app
ENV PORT=8000
ENV NLWEB_CONFIG_DIR=/app/config

# Run the app
CMD ["python", "python/app-file.py"]
