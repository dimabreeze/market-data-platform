---
name: wrap-up
description: End-of-session routine - check my understanding and append an entry to LEARNING_LOG.md. Use when I type /wrap-up or say the session is over.
---

# Session wrap-up

1. Look at what changed this session (`git log` since the last LEARNING_LOG entry date,
   plus uncommitted diff).
2. Ask me **3 questions** about this session's work, one at a time:
   - one "why did we do it this way" question,
   - one "what breaks if…" question,
   - one concept question (e.g. "what is the grain of this fact table?").
   Grade each answer: ✅ understood / ⚠️ partly / ❌ gap. Be honest, not encouraging.
3. Append an entry to `LEARNING_LOG.md` (create it from the template if missing).
   Write it in English, short, in this exact format:

   ```
   ## YYYY-MM-DD — Week N — <one-line topic>
   - Done: <what was built, with paths>
   - Learned: <1–3 concepts I now understand>
   - Gaps: <questions graded ⚠️ or ❌, and anything I said I don't understand>
   - Next: <the next concrete step>
   - Hours: <ask me>
   ```

4. If the cloud stack was used this session, remind me to run `make cloud-down`.
5. Suggest a commit message for the log entry. Do not commit unless I say so.

Talk to me in Russian; the log entry stays in English.
