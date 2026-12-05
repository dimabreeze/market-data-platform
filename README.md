# market-data-platform

An end-to-end data platform built on market data: batch and streaming ingestion, a
lake/warehouse split, dbt models, orchestration and data quality checks. It is a
learning project, so the repo favours clarity and documented decisions over speed.

> Status: week 1 of 12. Only the project skeleton exists so far.

## Architecture (target)

<!-- TODO: replace with a diagram once the first pipeline runs end to end. -->

| Layer | Local | Cloud |
| --- | --- | --- |
| Sources | exchange REST + WebSocket, ECB FX rates, Postgres (OLTP) | same |
| Ingestion | Python batch loader, Kafka, Debezium (CDC) | same |
| Lake | Garage (S3-compatible): bronze raw files, silver Iceberg | S3 |
| Warehouse | DuckDB | Redshift Serverless / Snowflake |
| Transform | dbt (staging → intermediate → marts), Spark | same |
| Orchestration | Airflow | Airflow |
| Quality / catalog | dbt tests, Soda, OpenMetadata | same |

## Quick start

Requires [uv](https://docs.astral.sh/uv/) (it installs the pinned Python 3.14 itself)
and Docker with the Compose plugin.

```bash
make install       # create .venv, install locked dependencies
make test          # ruff + mypy --strict + pytest
make up            # generate .env (first run), start the local lake (Garage)
make garage-init   # first run only: cluster layout, S3 key, buckets bronze/silver
make down          # stop the stack; data in ./data/garage is kept
make help          # list all targets
```

Local S3 endpoint: `http://localhost:3900` (path-style, region `garage`). Credentials are
in `.env`. The Garage web UI is at `http://localhost:3903` and asks for `GARAGE_ADMIN_TOKEN`
from `.env`. `.env` is git-ignored, so every new git worktree needs its own `make env`.

## Repository layout

| Path | Purpose |
| --- | --- |
| `ingestion/` | Python batch loaders (typed with `mypy --strict`) |
| `streaming/` | Kafka producers/consumers (typed with `mypy --strict`) |
| `tests/` | pytest suite |
| `docker/` | Service configs mounted into containers (`docker/garage/garage.toml`) |
| `scripts/` | Helper scripts called from the Makefile (`.env` and Garage setup) |
| `docs/decisions/` | Architecture decision records, one short file per decision |
| `LEARNING_LOG.md` | Append-only learning journal |

More folders (`dags/`, `models/`, `spark/`, `terraform/`, `quality/`) appear as the
weeks progress.

## Engineering principles

- Every load is idempotent: re-running a day never creates duplicates.
- Every pipeline supports backfill for an arbitrary date range.
- No secrets in code or git: local secrets in `.env` (git-ignored), cloud via IAM roles.
- Cloud resources only through Terraform, and destroyed at the end of each session.
- Decisions are recorded in [`docs/decisions/`](docs/decisions/).
