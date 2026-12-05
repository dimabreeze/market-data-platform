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
