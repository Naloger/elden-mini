# Memory — Logs

## Folder
`.agents/memory/logs/`

Purpose: append-only operational record of events, runs, decisions, and diagnostics — the raw evidence trail of the workspace. This folder is a **future-use template** — no records exist yet; when activities occur, they are logged here following the conventions below.

Owners: janitor, debug-solver, defect-finder

## Type
Record types stored in this folder:

| Type | ID Prefix | File Naming | Example |
| :--- | :--- | :--- | :--- |
| Session log | `LOG` | `LOG-[YYYYMMDD]-[name].md` | `LOG-20260806-persist-run.md` |
| Diagnostic log | `DIAG` | `DIAG-[YYYYMMDD]-[scope].md` | `DIAG-20260806-api-timeouts.md` |

Each record is a single markdown file. Logs are **append-only and immutable** — never rewrite history, only add new entries.

## Methodology

### Audit Trail Discipline (forensic logging)
Maintain a rigorous, continuous audit trail of every action, hypothesis, and observation. The audit trail is what makes a debugging session reproducible and verifiable — without it, an investigation cannot be trusted or reconstructed. *(Agans, Debugging: The 9 Indispensable Rules, 2006 — rule: "Keep an Audit Trail")*

### Evidence-Based Logging (empirical observation over theory)
Log **observed facts** (what happened, exact messages, timings, stack traces) before any interpretation. Keep raw telemetry verbatim and separate from analysis — never let hypothesis contaminate the record. *(Zeller, Why Programs Fail, 2009)*

### Event Sourcing (append-only state)
Treat logs as an event stream, not a mutable document:
- Every entry is an immutable fact with a timestamp and sequence number.
- Corrections are appended as new entries, never edited in place.
- The current understanding is a projection derived from the full stream — preserving history is what enables post-hoc reconstruction.

### Reproducibility Protocol
For every recorded event, capture what is needed to re-run or re-observe it:
- exact command / reproduction step,
- environment context (OS, versions, config),
- the observable output or error.

If it cannot be reproduced, record it as such rather than assuming a cause.

### Anomaly Flagging (severity classification)
Classify each logged event by impact so follow-up is prioritized:

| Level | Meaning | Action |
|-------|---------|--------|
| INFO | Normal operation | Archive as-is |
| WARN | Deviant but non-fatal | Monitor, document |
| ERROR | Failed operation | Assign to relevant agent |
| CRITICAL | Data loss / security / outage | Immediate escalation |

### Archival (never delete)
When logs grow large or a session ends, summarize them into the operational changelog via `summarize-session` / `archive`. The raw record remains in place — summarization is additive, never destructive.

### Record Template (future use)

```markdown
# LOG-[YYYYMMDD]-[name]

* **Date:** YYYY-MM-DD
* **Source:** [agent / workflow / command]

## Entries
- `HH:MM` [INFO] — [observable event]
- `HH:MM` [WARN] — [deviation observed]
- `HH:MM` [ERROR] — [failed operation + exact message]

## Anomalies
* [issues flagged for follow-up, with severity and owner]

## Reproduction Notes
* [commands / environment needed to re-observe]
```
