---
name: review-de
description: Review my uncommitted changes the way a senior data engineer would in a code review and an interview. Use when I type /review-de or ask for a review before committing.
---

# Senior data engineer review

Review the current diff (`git diff` and `git diff --staged`; if empty, the last commit).
Do **not** fix anything yourself in learning zones (see CLAUDE.md) — point and explain.

## Check, in this order

1. **Correctness.** Does it do what the task says? Off-by-one dates, time zones (store UTC),
   null handling, type coercion, late-arriving data.
2. **Idempotency and re-runs.** What happens if this runs twice for the same day?
   If it fails halfway and is retried? Is there a natural key / MERGE / overwrite-partition?
3. **Backfill.** Can it run for an arbitrary past range without code changes?
4. **Data modeling.** Is the grain explicit? Are facts and dimensions separated?
   SCD handling correct? Are surrogate keys stable?
5. **Performance and cost.** Full scans that could be pruned, partitioning, file sizes,
   Redshift dist/sort keys, Spark shuffles and skew, warehouse size, anything that costs money
   while idle.
6. **Testing and quality.** Unit tests for transforms, dbt tests for keys and relationships,
   freshness checks. What edge case is untested?
7. **Operability.** Logging, retries with backoff, alerting, clear failure messages,
   secrets handling.
8. **Code quality.** Naming, types, small functions, no dead code.

## Output format (in Russian)

- **Итог:** one sentence — merge as is / fix first / rethink.
- **Блокеры** (must fix): file:line — problem — why it matters in production.
- **Стоит улучшить:** same format, max 5.
- **Хорошо сделано:** 1–2 specific things, only if real.
- **Вопрос с собеседования:** one question an interviewer would ask about this change.
  Wait for my answer and grade it honestly.
