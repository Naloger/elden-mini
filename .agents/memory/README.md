# Memory — Domain Index

Typed, durable, append-only records. Each domain has its own `README.md` defining record types and methodology. Resolve by domain index — do not search the tree.

## Domains

| Domain | Purpose | Record types | Entry point |
|:---|:---|:---|:---|
| `experiments/` | Empirical evidence: controlled tests, hypotheses, A/B trials | EXP, HYP, AB | `experiments/README.md` |
| `logs/` | Audit trail: events, runs, diagnostics | LOG, DIAG | `logs/README.md` |
| `research/` | External investigation & prior art | RSRCH, TECH | `research/README.md` |

## Rules

- Durable facts belong here, never in `artifacts/`.
- Append-only: records are never deleted; corrections are additive.
- Every record follows its domain README template and is indexed per `update-indexes`.
- Current session state (active context, tasks) is runtime state, not a durable domain.