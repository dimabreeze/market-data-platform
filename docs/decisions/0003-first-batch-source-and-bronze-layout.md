# 0003. First batch source and bronze layout

- Status: accepted
- Date: 2026-12-05

## Context

The first batch loader takes data from a public API and writes it to the `bronze` bucket
in Garage. It sets the pattern later loaders will copy, so four things need deciding
up front: which source goes first, what bronze stores, how a run is identified, and how
object keys are laid out.

## Options considered

Source:

1. **ECB reference FX rates**: one request per date range, no paging, no rate limits.
   Walks the whole chain (API, S3, tests) with little noise. Teaches nothing about
   retries or paging.
2. **Exchange 1-minute candles**: paging, rate limits, retries; closer to real work,
   but slower to reach a working end-to-end loader.

Bronze content:

1. **The API response as received**: can be re-parsed if the schema or types turn out
   wrong, with no new API calls. Typing and parsing move to silver.
2. **Parquet with an explicit schema**: smaller and typed, but a wrong type means
   downloading from the API again.

Re-runs:

1. **Deterministic key per partition, overwrite on re-run**: no duplicates by
   construction; the previous load is lost.
2. **Every run is a new object, append-only**: every load is kept and auditable;
   duplicates exist in bronze by design and must be removed downstream.

Run id:

1. **Timestamp with milli- or microseconds**: sortable, but uniqueness is only likely,
   not guaranteed.
2. **Counter**: unique and ordered, but needs shared state that every worker increments
   atomically, which means a coordinator such as a database sequence.
3. **UUIDv7**: 48-bit millisecond timestamp followed by random bits (RFC 9562). Sortable
   by time and unique without coordination.

Request parameters:

1. **S3 user metadata (`x-amz-meta-*`)**: attached to the object, but limited to 2 KB of
   strings, not returned by `ListObjects`, and invisible to Spark, dbt and DuckDB.
2. **A manifest file next to the response**: readable by any engine as plain data, and
   written last it marks the run as complete.

Partitioning:

1. **By request parameters**: every run gets its own partition, so nothing is grouped.
2. **By ingestion date**: each run has exactly one; answers "what was loaded on day X"
   with one prefix listing.

## Decision

- **ECB first**, the `EXR` dataset (daily reference rates, series type `SP00`). Candles
  follow on the same skeleton.
- **Bronze is a log of requests.** Each run stores the response body unchanged, including
  an empty body (HTTP 200 with 0 bytes on weekends and holidays). A failed request
  (timeout, 5xx) stores nothing.
- **`run_id` is a UUIDv7**, from `uuid.uuid7()`. The standard library has it since
  Python 3.14, so the project moved from 3.12 to 3.14 instead of adding a package
  (see ADR 0001). `ingest_date` is the UTC date of the same timestamp.
- **A manifest is written last** and holds the request parameters, HTTP status, response
  headers that matter (`Last-Modified`) and fetch time in UTC. A run without a manifest
  is incomplete and is ignored downstream.
- **Key layout** in the `bronze` bucket:

  ```
  ecb/exr/ingest_date=2026-12-05/run_id=<uuidv7>/response.csv
  ecb/exr/ingest_date=2026-12-05/run_id=<uuidv7>/manifest.json
  ```

- **Silver rule: last write wins per business key** (currency pair, rate date), ordered
  by `run_id`. An empty response deletes nothing.

## Consequences

- Re-running a day in bronze adds objects instead of replacing them. Idempotency moves to
  silver: re-running any range, including an overlapping backfill, must give the same
  silver result.
- Rates for X/USD are not published by ECB (all reference rates are against EUR). They
  are cross rates, derived in silver or gold.
- The rate date is a calendar date of the ECB business day and stays a `DATE`; only
  timestamps (fetch time, load time) are stored in UTC.
- Bronze grows with every run; a retention rule may be needed later.
