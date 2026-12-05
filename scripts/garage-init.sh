#!/usr/bin/env bash
# One-time setup of the local single-node Garage: cluster layout, S3 key and buckets.
# Idempotent: every step checks the current state first, so re-running changes nothing.
set -euo pipefail

cd "$(dirname "$0")/.."
set -a
# shellcheck disable=SC1091
source .env
set +a
: "${AWS_ACCESS_KEY_ID:?missing in .env}" "${AWS_SECRET_ACCESS_KEY:?missing in .env}"

BUCKETS=(bronze silver)
ZONE=dc1
CAPACITY=10GB # weight used to spread data across nodes; not a hard quota

# The Garage image has no shell, so the CLI is run through `docker compose exec`.
garage() { docker compose exec -T -e RUST_LOG=warn garage /garage "$@"; }

# 1. Layout. A node without a role stores nothing, so the S3 API stays unusable.
layout=$(garage layout show)
if grep -q "No nodes currently have a role" <<<"$layout"; then
  status=$(garage status)
  node_id=$(grep -E '^[0-9a-f]{16} ' <<<"$status" | awk '{print $1}')
  echo "assigning layout to node ${node_id}"
  garage layout assign --zone "$ZONE" --capacity "$CAPACITY" "$node_id"
  garage layout apply --version 1
else
  echo "layout already applied"
fi

# 2. Access key, imported (not generated) so that it matches the credentials in .env.
if garage key info "$AWS_ACCESS_KEY_ID" >/dev/null 2>&1; then
  echo "key already exists"
else
  echo "importing key ${AWS_ACCESS_KEY_ID}"
  garage key import --yes -n market-data-platform "$AWS_ACCESS_KEY_ID" "$AWS_SECRET_ACCESS_KEY"
fi

# 3. Buckets, with full access for our key.
for bucket in "${BUCKETS[@]}"; do
  if garage bucket info "$bucket" >/dev/null 2>&1; then
    echo "bucket ${bucket} already exists"
  else
    echo "creating bucket ${bucket}"
    garage bucket create "$bucket"
  fi
  garage bucket allow --read --write --owner "$bucket" --key "$AWS_ACCESS_KEY_ID"
done

echo "garage is ready: ${S3_ENDPOINT_URL:-http://localhost:3900}, buckets: ${BUCKETS[*]}"
