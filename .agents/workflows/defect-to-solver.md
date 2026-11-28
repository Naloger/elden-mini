---
description: Chain defect finder (defect-finder) and debug solver (debug-solver) to automatically discover codebase bugs, triage root causes, apply atomic fixes, and write regression tests.
---

# Defect Audit & Automated Resolution Pipeline Workflow (`/defect-to-solver`)

This workflow chains **`defect-finder`** and **`debug-solver`** into an autonomous 2-phase discovery-to-resolution pipeline:
1. **Phase 1 (Defect Discovery & Taxonomy Sweep)**: `defect-finder` sweeps the target scope, performs static/semantic checks, classifies defects (`Critical` -> `Low`), and generates structured JSON finding schemas.
2. **Phase 2 (Scientific Debugging & Fault Resolution)**: `debug-solver` ingests the discovered findings, executes its 5-state operational state machine, applies atomic code fixes, runs reproduction verification, and generates regression test suites.

---

## Workflow Execution Steps

### Phase 1: Defect Discovery & Taxonomy Classification (`defect-finder`)

1. **Target Ingestion**: Ingest the target directory path, file list, or module scope inside `<target_scope>` tags.
2. **6-Phase ReAct Inspection Sweep**:
   - Run Checklist A (Context), Checklist B (Semantic & Control Flow), Checklist C (Concurrency & async/await), and Checklist D (Data Flow & Memory).
3. **Generate Structured Defect Log**:
   - Output JSON finding schemas ranked by severity (`Critical > High > Medium > Low`).

---

### Phase 2: Scientific Debugging & Fault Resolution (`debug-solver`)

1. **Ingest Findings Log**: Pass the JSON defect report from Phase 1 into `debug-solver`.
2. **Execute 5-State Resolution State Machine**:
   - **State 1 (Triage & Reproduction)**: Establish deterministic reproduction paths for each `Critical` and `High` severity finding.
   - **State 2 (Hypothesis & Instrumentation)**: Formulate falsifiable hypotheses and insert boundary logging/assertions.
   - **State 3 (Investigation)**: Perform binary search bisection to pinpoint exact faulty logic or state mutation.
   - **State 4 (Resolution & Verification)**: Implement minimal atomic code modifications and verify reproduction path passes cleanly.
   - **State 5 (Prevention)**: Write automated regression tests (PHPUnit / Vitest) targeting the edge cases.
3. **Pipeline Delivery**: Output a consolidated **Defect Resolution Audit Report (`DEFECT_RESOLUTION_AUDIT.md`)**.
