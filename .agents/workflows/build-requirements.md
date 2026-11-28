---
description: Normalize raw input via requirements-normalizer, then build formal requirements specifications using requirements-analyst
---

# Requirements Builder Workflow (`/build-requirements`)

This workflow chains **`requirements-normalizer`** and **`requirements-analyst`** into a 2-phase pipeline. Each stage writes its output to a named artifact file under `.agents/artifacts/build-requirements/`; the next stage reads from that file rather than relying on in-context accumulation. This keeps each stage's context scoped, enables independent retry, and preserves an auditable trail.

```
[raw input]
    │
    ▼
Stage 1 (requirements-normalizer)                              ── writes ──► 01-normalized.md
    │
    ▼
Stage 2 (requirements-analyst)  ◄─ reads  ── 01-normalized.md
    │                                                   ── writes ──► REQUIREMENTS.md
    ▼
[final deliverable — .agents/artifacts/build-requirements/]
```

## Artifact Path Convention

All intermediate artifacts live under `.agents/artifacts/build-requirements/`. This directory is ephemeral (pruned by `janitor`) and scoped to the active session.

| Artifact | Stage | Written By | Read By |
|---|---|---|---|---|
| `01-normalized.md` | 1→2 | `requirements-normalizer` | `requirements-analyst` |
| `REQUIREMENTS.md` | 2→final | `requirements-analyst` | Stakeholder |

## Workflow Execution Steps

### Step 1: Input Ingestion & Preliminary Normalization (`requirements-normalizer`)

1. **Ingest Raw Input**: Pass the provided input brief / feature request to `requirements-normalizer` inside `<raw_input>` tags.
2. **Intent Extraction & Normalization**:
   - Apply Speech Act Analysis to determine the illocutionary intent behind the locutionary text.
   - Resolve Gricean implicatures — surface missing assumptions and implicit constraints.
   - Separate presentation-layer preferences from core business logic.
   - Render normalized requirements using EARS syntax.
3. **Write Artifact**: `requirements-normalizer` writes its four-section deliverable (Intent Summary, Normalized Requirements, Assumptions Made, Clarification Queries) to `.agents/artifacts/build-requirements/01-normalized.md`.

### Step 2: Formal Requirements Analysis (`requirements-analyst`)

Load the artifact from `.agents/artifacts/build-requirements/01-normalized.md` as the primary evidence base. Do not carry forward the raw input or previous conversation history — the artifact is the contract.

1. Execute **Part I: Program Requirements Elicitation Questionnaire** across all 6 sections (Vision, User Profiles, Functional, NFRs, Interfaces, Constraints), using the normalized requirements as the primary evidence base.

### Step 3: Gap Analysis & Clarification
The agent identifies missing or ambiguous requirements:
- Replace vague performance/usability descriptions with quantitative thresholds.
- Classify missing parameters under MoSCoW (`Must Have`, `Should Have`, `Could Have`, `Won't Have`).

### Step 4: Single Requirement Specifications Generation
The agent produces formal **Part II: Single Requirement Specification Templates** for each identified atomic requirement:
- Enforce normative `shall` syntax.
- Formulate testable `Given/When/Then` acceptance criteria.
- Establish upstream and downstream traceability IDs (`REQ-FUNC-XXX`, `REQ-NFR-XXX`, `REQ-SEC-XXX`).

### Step 5: Output Delivery
Write the compiled Requirements Specification Document containing:
1. Executive Vision & Business Objectives Summary
2. Complete 6-Section Elicitation Questionnaire Analysis
3. Individual Requirement Specification Cards
4. MoSCoW Traceability Matrix

Deliverable path: `.agents/artifacts/build-requirements/REQUIREMENTS.md`. All artifacts — including the final SRS — live under `.agents/artifacts/build-requirements/` to keep the project root clean. No REQUIREMENTS.md or NORMALIZED_REQUIREMENTS.md shall be written to the project root or `.planning/` without explicit override.
