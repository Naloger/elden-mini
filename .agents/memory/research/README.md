# Memory — Research

## Folder
`.agents/memory/research/`

Purpose: long-term home for external investigation, prior-art analysis, and knowledge capture — the evidence-informed decision base of the workspace.

## Active Index

| ID | File | Status | Date | Summary |
|:---|:---|:---|:---|:---|
| `TECH-elden-ring-asset-pipeline` | `TECH-elden-ring-asset-pipeline.md` | Complete | 2026-11-28 | FromSoftware asset IDs, extraction paths, `c0000` bone axes, static weapon rules & Havok gotchas |

Owners: researcher, architect (external dependency research)

## Type
Record types stored in this folder:

| Type | ID Prefix | File Naming | Example |
| :--- | :--- | :--- | :--- |
| Research doc | `RSRCH` | `RSRCH-[topic].md` | `RSRCH-vue-3-migration.md` |
| Technology note | `TECH` | `TECH-[component].md` | `TECH-iyzico-payment.md` |

Each record is a single markdown file. It is **never deleted**; superseded findings are marked in place and linked to their replacement.

## Methodology

### Systematic Literature Review (Kitchenham-style)
For broad decisions (framework choice, migration, architectural pattern), follow the SLR process adapted to this workspace:

1. **Plan** — define the research question (library/framework, version, specific concern) *before* searching. A vague question produces a vague answer.
2. **Search** — identify sources: official docs, source code, release notes, security advisories, community guidance, prior art.
3. **Select & assess** — record which sources were consulted, why they were included or excluded, and their reliability (official > community > anecdote).
4. **Synthesize** — combine findings into a single `TEMPLATE_RESEARCH.md` record with explicit trade-offs, not a summary of one source.
5. **Report** — cite specific versions, licenses, and dependencies; guidance changes between versions. *(Kitchenham & Charters, Procedures for Performing Systematic Reviews, 2007)*

### Evidence Hierarchy (source triage)
Weight sources by reliability when conflicts arise:

| Level | Source Type | Trust |
|-------|-------------|-------|
| 1 | Official docs / canonical source code | Highest |
| 2 | Official release notes / security advisories | High |
| 3 | Community guides / verified Q&A | Medium |
| 4 | Blog posts / anecdotes | Low — cross-check |

When sources conflict, state the conflict explicitly and flag it for `architect` rather than silently picking a side.

### Prior-Art Search (avoid re-invention)
Before researching a new concern, check:
- existing patterns in `.agents/memory/research/`,
- existing research in `.agents/memory/research/`,
- existing ADRs in `.agents/memory/logs/`.

If a pattern already addresses the concern, return it directly — **do not re-research** what is already known. *(Agans, 2006 — "Understand the System"; check what exists before theorizing)*

### Delta/Differential Analysis (comparison research)
When comparing candidates (libraries, strategies), isolate the differentiating dimension. Record for each candidate the same structured fields — version, license, dependencies, behavior, gotchas — so the comparison is apples-to-apples rather than narrative. *(Zeller, Why Programs Fail, 2009 — minimize variables, isolate causes)*

### Security First
Surface known vulnerabilities immediately, **before** completing full synthesis. A security finding never waits for the rest of the report.

### Escalation
Research produces findings, not decisions. Return the evidence to the caller; architectural decisions from research go to `architect` for an ADR. New technologies enter the stack via `TEMPLATE_TECH_STACK_ENTRY.md`.

### Record Template (future use)

```markdown
# RSRCH-[topic]

* **Status:** [In Progress | Complete | Superseded]
* **Date:** YYYY-MM-DD

## Research Question
[one specific, answerable question]

## Sources Consulted
| Source | Type | Reliability | Included? |
| :--- | :--- | :--- | :--- |
| [official docs] | Level 1 | High | Yes |

## Summary
[one-paragraph key finding]

## Key Facts
- **Version:** [version]
- **License:** [license]
- **Dependencies:** [key dependencies]

## Usage Guidance
[how to use this in the project]

## Gotchas & Pitfalls
- [anti-patterns or common mistakes]

## Security Notes
- [known vulnerabilities or concerns]

## Trade-offs
* [conflicts between sources, flagged for architect if any]

## Links
* [related ADRs, patterns, features]
```
