---
description: Chain user error elicitation (error-elicitor), requirements normalization (requirements-normalizer), and requirements analysis (requirements-analyst) to turn raw problem statements into non-leading questions and normalized SRS specifications.
---

# User Error to Requirement Chained Workflow (`/error-to-req`)

This workflow chains **`error-elicitor`**, **`requirements-normalizer`**, and **`requirements-analyst`** into a 3-stage pipeline. Each stage writes its output to a named artifact file under `.agents/artifacts/error-to-req/`; the next stage reads from that file rather than carrying forward full conversation history. This keeps each stage's context scoped, enables independent retry, and preserves an auditable trail.

```
[raw problem statement]
    │
    ▼
Stage 1 (error-elicitor)   ── writes ──► 01-elicitation.md
    │
    ▼
Stage 2 (requirements-normalizer)                                  ◄─ reads  ── 01-elicitation.md
    │                                             ── writes ──► 02-normalized.md
    ▼
Stage 3 (requirements-analyst)      ◄─ reads  ── 02-normalized.md
    │                                             ── writes ──► NORMALIZED_REQUIREMENTS.md
    ▼
[final deliverable — .agents/artifacts/error-to-req/]
```

## Artifact Path Convention

All intermediate artifacts live under `.agents/artifacts/error-to-req/`. This directory is ephemeral (pruned by `janitor`) and scoped to the active session.

| Artifact | Stage | Written By | Read By |
|---|---|---|---|---|
| `01-elicitation.md` | 1→2 | `error-elicitor` | `requirements-normalizer` |
| `02-normalized.md` | 2→3 | `requirements-normalizer` | `requirements-analyst` |
| `NORMALIZED_REQUIREMENTS.md` | 3→final | `requirements-analyst` | Stakeholder |

---

## Workflow Execution Steps

### Stage 1: Problem Elicitation & Elicitative Questioning (`error-elicitor`)

1. **Input Ingestion**: Ingest the raw user problem statement, complaint report, or bug description inside `<raw_problem_statement>` tags.
2. **Critical Incident Technique (CIT) Analysis**:
   - Extract the user's intended goal, environmental context, observed failure, and emotional friction point.
   - Map observed failure modes to ISO 25010 Quality Model attributes (Fault Tolerance, Recoverability, Appropriateness Recognizability).
3. **Formulate Non-Leading Elicitation Questionnaire**:
   - Generate non-leading, open-ended interrogatives to clarify ambiguous problem areas without corrupting recall or introducing practitioner bias.
   - Establish psychological safety framing ("The system is being evaluated, not the user").
4. **Write Artifact**: Write the CIT analysis, questionnaire responses, and non-leading elicitation output to `.agents/artifacts/error-to-req/01-elicitation.md`.

---

### Stage 2: Intent Extraction & Requirements Normalization (`requirements-normalizer`)

1. **Load Artifact**: Read `.agents/artifacts/error-to-req/01-elicitation.md` as the sole input. Do not carry forward the raw problem statement or Stage 1 conversation history — the artifact is the contract.
2. **Speech Act Analysis & Implicature Resolution**:
   - Deconstruct utterances into locutionary/illocutionary/perlocutionary components to extract true systemic obligation.
   - Resolve Gricean implicatures — surface information the stakeholder assumed but failed to articulate.
3. **Ontological Mapping & Intent Decomposition**:
   - Map ambiguous business nouns to formal data entities and ambiguous verbs to discrete system operations.
   - Isolate core business intent from presentation-layer preferences (e.g., "button" → "session termination mechanism").
4. **Structural Formalization**:
   - Render normalized requirements using EARS syntax (Ubiquitous, Event-Driven, State-Driven, Optional Feature, Unwanted Behavior patterns).
   - Output four-section deliverable: Intent Summary, Normalized Requirements, Assumptions Made, Clarification Queries.
5. **Write Artifact**: Write the four-section deliverable to `.agents/artifacts/error-to-req/02-normalized.md`.

---

### Stage 3: Requirement Formalization & SRS Synthesis (`requirements-analyst`)

1. **Load Artifact**: Read `.agents/artifacts/error-to-req/02-normalized.md` as the sole input. Do not carry forward the raw problem statement or Stages 1-2 conversation history — the artifact is the contract.
2. **Standard Normative Translation**:
   - Convert subjective user complaints ("the app crashed and felt confusing") into concrete, testable normative statements ("The system shall handle network dropouts gracefully and display a recovery action within 200ms").
3. **Generate Normalized SRS Artifact (`NORMALIZED_REQUIREMENTS.md`)**:
   - Render formal **Single Requirement Specification Cards** for every identified functional/non-functional requirement.
   - Assign MoSCoW priorities (`Must Have`, `Should Have`, `Could Have`, `Won't Have`).
   - Formulate testable `Given/When/Then` acceptance criteria and establish bidirectional traceability keys (`REQ-FUNC-XXX`, `REQ-NFR-XXX`).
4. **Write Deliverable**: Write the compiled SRS to `.agents/artifacts/error-to-req/NORMALIZED_REQUIREMENTS.md`. All artifacts — including the final SRS — live under `.agents/artifacts/error-to-req/` to keep the project root clean. No NORMALIZED_REQUIREMENTS.md shall be written to the project root or `.planning/` without explicit override.
