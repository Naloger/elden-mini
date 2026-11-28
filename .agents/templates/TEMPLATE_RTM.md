# Requirements Traceability Matrix (RTM)

> Standing, cumulative artifact across the engagement — not a per-requirement field. Update on every new requirement, every change, and every design/test linkage.

```markdown
| Req ID | Requirement Title | Business Objective ID | Stakeholder/Source | MoSCoW | Design/Module Ref | Test Case ID(s) | Status | Last Updated |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| REQ-FUNC-001 | ... | OBJ-01 | ... | Must | ... | TC-001, TC-002 | Approved | YYYY-MM-DD |
```

## Rules

- Every row must have both an upstream link (Business Objective ID) and, once design/test work begins, a downstream link (Design/Module Ref, Test Case ID).
- A row with either column empty past `Under Review` status is a traceability gap and must be flagged, not silently left blank.
