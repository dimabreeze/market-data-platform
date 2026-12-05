# 0001. Python tooling: uv, ruff, mypy, pytest

- Status: accepted
- Date: 2026-12-05

## Context

The project needs a reproducible Python environment and automated quality gates from
day one. The engineer comes from C++, where the compiler already enforces types, so
static checks should play that role in Python.

## Options considered

1. **uv + ruff + mypy + pytest**: one fast tool for environments and the lockfile, one
   for lint and format. Few moving parts; `uv.lock` pins every dependency.
2. **poetry + black + flake8 + isort**: mature but slower, and more tools to configure.
3. **pip + venv + requirements.txt**: no lockfile for transitive dependencies, so
   builds are not reproducible.

## Decision

Option 1.

- **Python 3.14** is pinned in `.python-version`. The first pin was 3.12, because
  Airflow, dbt and PySpark usually lag behind the newest CPython. Moved to 3.14 on
  2026-12-05 for `uuid.uuid7()` in the standard library (ADR 0003), after checking that
  Airflow 3.4, PySpark 4.3, dbt-core 1.12, dbt-duckdb 1.11 and PyIceberg 0.12 declare
  3.14 support. Airflow excludes 3.15, so the next upgrade needs the same check.
- **`package = false`** in `[tool.uv]`: this is an application, not a library. Top-level
  folders are imported from the repo root (`pythonpath = ["."]` for pytest).
- **`mypy --strict` only on `ingestion/` and `streaming/`**, as the standards require.
  DAGs and dbt-related code are not held to strict typing.
- **Ruff rules** include `DTZ` (naive datetimes) and `S` (bandit), because timezone
  bugs and leaked secrets are the typical failures in market-data pipelines.
- **`make test`** runs ruff, mypy and pytest, so one command is the gate before review.

## Consequences

- `uv.lock` is committed; dependencies are added with `uv add`, never by editing
  `pyproject.toml` by hand.
- `ingestion/` and `streaming/` contain only an empty `__init__.py` so that mypy has
  something to check before any real code exists.
- `make unit` tolerates "no tests collected" (pytest exit code 5) until the first test
  is written. The tolerance must be removed afterwards.
