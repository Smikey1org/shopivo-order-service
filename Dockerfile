
# =========================================
# BUILD STAGE
# =========================================
FROM python:3.15.3-slim-trixie AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /build

RUN python -m venv "$VIRTUAL_ENV"

COPY requirements.txt .

RUN pip install --no-cache-dir --upgrade \
        pip \
        "setuptools>=78.1.1" \
        wheel \
    && pip install --no-cache-dir -r requirements.txt \
    && pip install --no-cache-dir --upgrade "setuptools>=78.1.1"


# =========================================
# PRODUCTION STAGE
# =========================================
FROM python:3.15.3-slim-trixie AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:$PATH"

# Upgrade system Python packaging tools
RUN python -m pip install --no-cache-dir --upgrade \
    pip setuptools wheel

WORKDIR /myapp

# Upgrade OS packages
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN groupadd --system --gid 10001 app \
    && useradd --system \
       --uid 10001 \
       --gid 10001 \
       --home-dir /myapp \
       --no-create-home \
       app

# Copy Python dependencies
COPY --from=builder /opt/venv /opt/venv

# Copy application
COPY --chown=app:app src/ ./src/

USER 10001:10001

EXPOSE 5004

CMD ["uvicorn", "src.app:app", "--host", "0.0.0.0", "--port", "5004"]
