# Learning log

Append-only journal, one entry per session, newest at the bottom.
Written by `/wrap-up`; read every Sunday by the mentor review.

Format:

```
## YYYY-MM-DD — Week N — <one-line topic>
- Done: <what was built, with paths>
- Learned: <1–3 concepts I now understand>
- Gaps: <what I could not explain yet>
- Next: <the next concrete step>
- Hours: <time spent>
```

---

## 2026-12-05 — Week 1 — Project skeleton and local Garage S3 lake
- Done: Python tooling skeleton (`pyproject.toml`, `Makefile`, `.gitignore`, README, ADR 0001); local single-node Garage S3 (`docker-compose.yml`, `docker/garage/garage.toml`, `scripts/garage-init.sh`, `scripts/make-env.sh`, `.env.example`, ADR 0002); both merged via PRs #1 and #2.
- Learned: an idempotent init script checks state before each step so re-runs and recovery from partial failures are safe; publishing ports on `127.0.0.1` keeps the local lake off the network; `package = false` fits an application, because a build backend would reject several top-level packages.
- Gaps: secrets committed to git stay in history even after the file is deleted (answered "each developer has own settings"); why the S3 key is imported from `.env` instead of generated (answered "one key for many components", missed reproducibility and single source of truth); `garage-init.sh` checks the key by ID only, so a changed secret in `.env` silently diverges from Garage and clients get 403; Garage cluster layout (partitions, zone, capacity, staged vs applied) not understood.
- Next: write the first real test and drop the exit-code-5 tolerance in `make unit`; spike Iceberg and Spark against Garage in `spark/` (fallback: SeaweedFS); decide how `garage-init.sh` should handle a changed secret.
- Hours: 1.5

## 2026-12-05 — Week 1 — ECB loader design: bronze as a request log
- Done: design of the first batch loader recorded in ADR 0003 (`docs/decisions/0003-first-batch-source-and-bronze-layout.md`): ECB EXR first, raw response in bronze, UUIDv7 `run_id`, manifest written last, `ingest_date` partition, per-key last-write-wins in silver; added `httpx` and `boto3` (+ `boto3-stubs[s3]`); moved the project to Python 3.14 for stdlib `uuid.uuid7()` (ADR 0001 updated); `/wrap-up` now asks only about material worked through in the session. No loader code yet.
- Learned: bronze as an append-only log of requests, with idempotency moved to silver; why UUIDv7 beats a timestamp (collisions) and a counter (needs shared state); ECB API facts: reference rates only against EUR (USD pairs are cross rates), HTTP 200 with an empty body on non-business days, the rate date is a DATE, not a UTC timestamp.
- Gaps: why the manifest is written last (completion marker, so half-written runs are skipped) was missed; per-key vs per-file last-write-wins was explained once and not yet practised. To learn next: grain of a table (Kimball ch. 1–3).
- Next: draft the loader interface in `ingestion/` (signatures only): pure functions vs I/O, CLI arguments, where S3 settings come from, write order and failure behaviour.
- Hours: 1
