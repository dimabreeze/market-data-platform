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
| Lake | MinIO: bronze raw files, silver Iceberg | S3 |
| Warehouse | DuckDB | Redshift Serverless / Snowflake |
| Transform | dbt (staging → intermediate → marts), Spark | same |
| Orchestration | Airflow | Airflow |
| Quality / catalog | dbt tests, Soda, OpenMetadata | same |

## Quick start

Requires [uv](https://docs.astral.sh/uv/) (it installs the pinned Python 3.12 itself).

```bash
make install   # create .venv, install locked dependencies
make test      # ruff + mypy --strict + pytest
make help      # list all targets
```

## Repository layout

| Path | Purpose |
| --- | --- |
| `ingestion/` | Python batch loaders (typed with `mypy --strict`) |
| `streaming/` | Kafka producers/consumers (typed with `mypy --strict`) |
| `tests/` | pytest suite |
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
