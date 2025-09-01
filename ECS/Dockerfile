# ---- Build stage ----
    FROM python:3.11-slim AS build
    WORKDIR /build
    
    # Install build tools & git
    RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential pkg-config libxml2-dev libxmlsec1-dev libxmlsec1-openssl \
        libxslt1-dev python3-dev git && \
        rm -rf /var/lib/apt/lists/*
    
    # Clone your repo (master branch)
    RUN git clone --branch master https://github.com/Aryaman200314/EKS-dashboard_prod.git .
    
    # Build python deps into wheels
    RUN pip install --upgrade pip && \
        pip wheel --no-cache-dir --no-deps -r requirements.txt -w /wheels
    
    
    # ---- Runtime stage ----
    FROM python:3.11-slim
    ENV PYTHONDONTWRITEBYTECODE=1 \
        PYTHONUNBUFFERED=1 \
        PORT=8000 \
        APP_HOME=/app
    WORKDIR $APP_HOME
    
    # Install runtime OS deps
    RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates tzdata curl tini git \
        libxml2 libxmlsec1 libxmlsec1-openssl libxslt1.1 && \
        rm -rf /var/lib/apt/lists/*
    
    # Copy built deps from build stage
    COPY --from=build /wheels /wheels
    RUN pip install --no-cache-dir /wheels/* && rm -rf /wheels
    
    # Clone the app repo again into runtime container (ensures latest code)
    RUN git clone --branch master https://github.com/Aryaman200314/EKS-dashboard_prod.git $APP_HOME
    
    # Copy entrypoint script
    COPY entrypoint.sh /entrypoint.sh
    RUN chmod +x /entrypoint.sh
    
    # Use non-root user
    RUN useradd -m appuser && chown -R appuser:appuser $APP_HOME
    USER appuser
    
    EXPOSE 8000
    ENTRYPOINT ["/usr/bin/tini","--"]
    CMD ["/entrypoint.sh"]
    