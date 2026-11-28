---
name: update-indexes
description: Appends a one-line link and summary to the appropriate memory domain README after any durable record is created.
---

# Skill: update-indexes

## Steps
1. AFTER any record is added under `.agents/memory/<domain>/`, APPEND a one-line link and summary to that domain's README (`.agents/memory/<domain>/README.md`).
2. Domain mapping: experiments -> `experiments/README.md`, logs -> `logs/README.md`, research -> `research/README.md`.
3. Indexes are append-only - do NOT restate full record content.
4. IDs must match the record filename (e.g. `ADR-001`, `EXP-20260806-name`), never invented numbers.