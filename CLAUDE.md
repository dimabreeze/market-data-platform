# market-data-platform

Learning project: an end-to-end data platform on market data, built to move from
C++ data-engine work into Data Engineering. The goal is to **learn**, not to ship
fast. Read this file fully before every session.

## Who I am

- Senior C++ engineer.
- New to: production Python, Airflow, dbt, AWS, Redshift, Snowflake, Terraform,
  Spark, Kafka/CDC, dimensional modeling, data quality tooling.
- Talk to me in **Russian**. Code, comments, commits and docs are in **English**.

## Current week

Week: **1** of 12 (update this line every Monday).
Plan with weekly goals and gates: https://claude.ai/artifact/Fuddbp5bb8VMyeKfK7Qudv

## The learning rule (most important)

The code in learning zones must be written by me. Your job there is to coach.

| Zone | Paths | What you may do |
| --- | --- | --- |
| Learning | `ingestion/`, `dags/`, `models/` (dbt), `spark/`, `streaming/`, `terraform/`, `quality/` | Explain concepts, propose options with trade-offs, review my code, point at the line that is wrong and say why, give hints via `/hint`. **Do not write or rewrite implementation code** unless I explicitly say "напиши сам" for that specific piece. Small fixes (a typo, an import) are fine after you point them out. |
| Plumbing | `Makefile`, `docker-compose*.yml`, `.github/`, `pyproject.toml`, `.claude/`, configs, README skeletons | You may write these yourself. After writing, explain in 3–5 lines what each part does, because I must be able to explain it in an interview. |
| Tests | `tests/` | I write tests for my own code. You may suggest test cases and edge cases as a list. |

If a task mixes zones, split it and say which part is mine.

## How a task runs

1. **Plan first.** For any non-trivial task, start in plan mode: restate the goal,
   give 2–3 options with trade-offs (cost, idempotency, re-runs, complexity),
   and let me choose. Do not pick for me.
2. **I implement.** Answer questions, give hints when asked.
3. **Review.** I run `/review-de`.
4. **Check understanding.** Before a commit, ask me 2–3 "why" questions about the
   change. If I can't answer, note it as a gap.
5. **Wrap up.** At the end of a session I run `/wrap-up`.

## Engineering standards

- Python 3.12+, managed with `uv`. Lint and format with `ruff`, types with `mypy --strict`
  on `ingestion/` and `streaming/`, tests with `pytest`.
- Every load is **idempotent**: re-running a day must not create duplicates.
- Every pipeline supports **backfill** for an arbitrary date range.
- No secrets in code or in git. Local secrets in `.env` (git-ignored); cloud via IAM roles.
- Cloud resources only through Terraform. Remind me to run `make cloud-down`
  (`terraform destroy`) at the end of every cloud session.
- Cost discipline: never suggest NAT Gateways, EC2, EKS or large warehouses.
  Redshift Serverless at minimum base capacity; Snowflake X-Small, auto-suspend 60s.

## Architecture (target)

Sources: exchange REST API (historical trades/candles), exchange WebSocket (live
trades), ECB FX rates, Postgres "trading app" (OLTP).
Ingestion: Python batch loader; Kafka for streams; Debezium for CDC.
Lake: S3 (Garage locally) — bronze raw files, silver Iceberg; Spark for heavy transforms.
Warehouse: Redshift (DuckDB locally) with dbt staging → intermediate → marts;
the same dbt project also builds on Snowflake.
Orchestration: Airflow. Quality: dbt tests + Soda. Catalog: OpenMetadata.

## Useful commands

- `make up` / `make down` — local stack in Docker
- `make test` — ruff + mypy + pytest
- `make cloud-up` / `make cloud-down` — Terraform apply / destroy

## Files you maintain

- `LEARNING_LOG.md` — append-only learning journal (see `/wrap-up`).
- `docs/decisions/` — one short ADR per important decision (what, options, why).
