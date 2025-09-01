#!/usr/bin/env bash
set -e

# Create/refresh .env from container environment at runtime.
# Your app loads this on startup (load_dotenv).  Keys here match your app’s expectations.
touch .env
# remove any old managed keys before appending
grep -v -E '^(ACCOUNT_IDS=|EKS_ROLE_NAME=|AWS_REGIONS=|APP_VISIBILITY=|AWS_TARGET_ACCOUNTS_ROLES=)' .env > .env.tmp || true
mv .env.tmp .env || true

echo "ACCOUNT_IDS=${ACCOUNT_IDS:-}" >> .env
echo "EKS_ROLE_NAME=${EKS_ROLE_NAME:-EKS-access-role-for-dashboard-custom}" >> .env
echo "AWS_REGIONS=${AWS_REGIONS:-ap-south-1}" >> .env
echo "APP_VISIBILITY=${APP_VISIBILITY:-Private}" >> .env

# Derive AWS_TARGET_ACCOUNTS_ROLES from ACCOUNT_IDS + EKS_ROLE_NAME
python - <<'PY'
import os
acct = os.environ.get("ACCOUNT_IDS","")
role = os.environ.get("EKS_ROLE_NAME","EKS-access-role-for-dashboard-custom")
ids = [x.strip() for x in acct.split(",") if x.strip()]
arns = [f"arn:aws:iam::{a}:role/{role}" for a in ids]
with open(".env","a") as f:
    f.write(f"AWS_TARGET_ACCOUNTS_ROLES={','.join(arns)}\n")
PY

# Run FastAPI (your app exposes "app" in app.py)
exec uvicorn app:app --host 0.0.0.0 --port ${PORT:-8000}
