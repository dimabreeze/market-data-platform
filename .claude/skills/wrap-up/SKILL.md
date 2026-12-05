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
   - one concept question about a concept we worked through in this session.
   **Only ask about what I worked through myself**: decisions I made, options I compared,
   code I wrote. Never ask about a concept we have not covered yet, and never about
   something you only mentioned once in an explanation. A new concept that came up goes
   to the log as "to learn", not as a graded gap.
   Grade each answer: ✅ understood / ⚠️ partly / ❌ gap. Be honest, not encouraging.
3. Append an entry to `LEARNING_LOG.md` (create it from the template if missing).
   Write it in English, short, in this exact format:

   ```
   ## YYYY-MM-DD — Week N — <one-line topic>
   - Done: <what was built, with paths>
   - Learned: <1–3 concepts I now understand>
   - Gaps: <questions graded ⚠️ or ❌, anything I said I don't understand, and new concepts to learn>
   - Next: <the next concrete step>
   - Hours: <ask me>
   ```

4. If the cloud stack was used this session, remind me to run `make cloud-down`.
5. Suggest a commit message for the log entry. Do not commit unless I say so.

Talk to me in Russian; the log entry stays in English.
