# ---- Build stage ----
    FROM python:3.11-slim AS build
    WORKDIR /app
    COPY requirements.txt .
    RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential pkg-config libxml2-dev libxmlsec1-dev libxmlsec1-openssl libxslt1-dev python3-dev && \
        pip install --upgrade pip && \
        pip wheel --no-cache-dir --no-deps -r requirements.txt -w /wheels && \
        rm -rf /var/lib/apt/lists/*
    
    # ---- AWS CLI layer (copy from official image) ----
    FROM amazon/aws-cli:2.17.63 AS awscli
    
    # ---- Runtime stage ----
    FROM python:3.11-slim
    ENV PYTHONDONTWRITEBYTECODE=1 \
        PYTHONUNBUFFERED=1 \
        PORT=8000 \
        APP_HOME=/app
    WORKDIR $APP_HOME
    
    # Install system deps needed at runtime
    RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates tzdata curl tini \
        libxml2 libxmlsec1 libxmlsec1-openssl libxslt1.1 && \
        rm -rf /var/lib/apt/lists/*
    
    # Copy AWS CLI v2
    COPY --from=awscli /usr/local/aws-cli/ /usr/local/aws-cli/
    RUN ln -s /usr/local/aws-cli/v2/current/bin/aws /usr/local/bin/aws
    
    # Install python deps from wheels
    COPY --from=build /wheels /wheels
    RUN pip install --no-cache-dir /wheels/* && rm -rf /wheels
    
    # Copy app source
    COPY . $APP_HOME
    
    # Copy entrypoint script
    COPY entrypoint.sh /entrypoint.sh
    RUN chmod +x /entrypoint.sh
    
    # Use non-root user
    RUN useradd -m appuser && chown -R appuser:appuser $APP_HOME
    USER appuser
    
    EXPOSE 8000
    ENTRYPOINT ["/usr/bin/tini","--"]
    CMD ["/entrypoint.sh"]
    