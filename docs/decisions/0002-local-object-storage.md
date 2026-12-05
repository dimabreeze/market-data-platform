# 0002. Local object storage: Garage

- Status: accepted
- Date: 2026-12-05

## Context

The lake needs an S3-compatible store that runs locally in Docker, so that the same
code and paths (`s3://bronze/...`, `s3://silver/...`) work against AWS S3 later.
MinIO was the usual choice, but its Community Edition has stopped publishing Docker
images and pre-built binaries and is in maintenance mode, with users steered to the
paid AIStor product.

## Options considered

1. **Garage**: light, actively developed, single-node mode is simple. Implements only
   part of the S3 API (for example no object versioning). AGPL licence. Needs a
   one-time layout, key and bucket setup.
2. **SeaweedFS**: broader S3 coverage and an admin UI, but heavier and more
   moving parts for a single laptop.
3. **RustFS**: positioned as a direct MinIO replacement, but young, with little
   evidence of stability.
4. **MinIO built from source or a third-party image**: no vendor support and an
   uncertain future.

## Decision

Garage v2.6.0, pinned in `docker-compose.yml`.

- **One node, `replication_factor = 1`**: development only, no redundancy.
- **Explicit setup instead of `--single-node --default-bucket`**: those flags (since
  v2.3.0) hide the layout, key and bucket steps. `make garage-init` runs them visibly
  and idempotently, and creates two buckets (`bronze`, `silver`) where the flag creates one.
- **Credentials come from `.env`**: `make env` generates them, `garage-init` imports the
  same S3 key into Garage, so clients never need a separate secret. Garage reads its own
  secrets from environment variables, so `garage.toml` contains none.
- **Data in `./data/garage/`** (git-ignored) rather than a named volume, so it is
  visible on disk and survives `make down`.
- **`sqlite` metadata engine**: lmdb memory-maps files, which is fragile on bind mounts
  across the macOS and Linux VM boundary.
- **Ports bound to `127.0.0.1`** only.

## Consequences

- **Open risk:** compatibility of Garage with Iceberg and Spark (S3A or `S3FileIO`) is
  not verified. A spike is planned in `spark/`. If it fails, fall back to SeaweedFS.
- Garage's S3 API gaps (versioning, object lock) must be remembered when designing
  silver tables: do not rely on bucket versioning for rollbacks.
- `.env` is per git worktree, so a new worktree needs `make env` and a fresh
  `make garage-init` (and has its own `data/`).
