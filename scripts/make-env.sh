#!/usr/bin/env bash
# Create .env from .env.example with freshly generated secrets.
# Idempotent: an existing .env is never overwritten (that would orphan the data in data/garage).
set -euo pipefail

if [[ -f .env ]]; then
  echo ".env already exists, leaving it untouched"
  exit 0
fi

sed \
  -e "s|^GARAGE_RPC_SECRET=.*|GARAGE_RPC_SECRET=$(openssl rand -hex 32)|" \
  -e "s|^GARAGE_ADMIN_TOKEN=.*|GARAGE_ADMIN_TOKEN=$(openssl rand -base64 32)|" \
  -e "s|^AWS_ACCESS_KEY_ID=.*|AWS_ACCESS_KEY_ID=GK$(openssl rand -hex 16)|" \
  -e "s|^AWS_SECRET_ACCESS_KEY=.*|AWS_SECRET_ACCESS_KEY=$(openssl rand -hex 32)|" \
  .env.example > .env
chmod 600 .env
echo "created .env with generated secrets"
