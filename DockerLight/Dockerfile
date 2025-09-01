# ---- Build stage: build wheels only (keeps runtime image small) ----
    FROM python:3.11-slim AS build
    WORKDIR /app
    COPY requirements.txt .
    RUN apt-get update && apt-get install -y --no-install-recommends \
          build-essential pkg-config libxml2-dev libxmlsec1-dev libxmlsec1-openssl libxslt1-dev python3-dev \
      && pip install --upgrade pip \
      && pip wheel --no-cache-dir --no-deps -r requirements.txt -w /wheels \
      && apt-get purge -y build-essential python3-dev pkg-config \
      && apt-get autoremove -y \
      && rm -rf /var/lib/apt/lists/*
    
    # ---- Runtime stage ----
    FROM python:3.11-slim
    ENV PYTHONDONTWRITEBYTECODE=1 \
        PYTHONUNBUFFERED=1 \
        APP_HOME=/app \
        PORT=8000
    WORKDIR $APP_HOME
    
    # Minimal OS/runtime deps + tini for proper signal handling
    RUN apt-get update && apt-get install -y --no-install-recommends \
          ca-certificates tzdata curl tini \
          libxml2 libxmlsec1 libxmlsec1-openssl libxslt1.1 \
      && rm -rf /var/lib/apt/lists/*
    
    # Install lightweight EKS token helper (instead of AWS CLI v2)
    # You updated the code to use 'aws-iam-authenticator token' exec plugin for K8s client.
    RUN curl -L -o /usr/local/bin/aws-iam-authenticator \
        https://github.com/kubernetes-sigs/aws-iam-authenticator/releases/download/v0.6.22/aws-iam-authenticator_0.6.22_linux_amd64 \
     && chmod +x /usr/local/bin/aws-iam-authenticator
    
    # Python deps from wheels
    COPY --from=build /wheels /wheels
    RUN pip install --no-cache-dir /wheels/* && rm -rf /wheels
    
    # App source
    COPY . $APP_HOME
    
    # Entrypoint script that (re)generates .env from runtime env vars
    COPY entrypoint.sh /entrypoint.sh
    RUN chmod +x /entrypoint.sh
    
    # Non-root user
    RUN useradd -m appuser && chown -R appuser:appuser $APP_HOME
    USER appuser
    
    EXPOSE 8000
    ENTRYPOINT ["/usr/bin/tini","--"]
    CMD ["/entrypoint.sh"]
    