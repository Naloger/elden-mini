---
description: Run automated codebase defect triage and bug hunting using defect-finder
---

# Defect Finder Workflow (`/defect-finder`)

This workflow invokes **`defect-finder`** to run automated error detection, static analysis, concurrency/state audits, and defect taxonomy classification across target codebase files.

## Workflow Execution Steps

### Step 1: Target Scope Ingestion
Pass the target directory, file path, or component module to `defect-finder`:

1. Wrap the target paths inside `<target_scope>` tags to enforce strict data boundary safety.
2. The agent executes **Checklist A: Pre-Debugging Preparation** to establish baseline file trees, dependency graphs, and entry points.

### Step 2: 6-Phase ReAct Inspection Sweep
The agent executes its 6-phase ReAct loop across the target scope:
- **Phase 1 (Ingestion)**: Parse source files, imports, and execution context.
- **Phase 2 (Static Sweep)**: Run syntax, type, and linting checks.
- **Phase 3 (Semantic Analysis)**: Audit control flow, data flow, function preconditions, and postconditions.
- **Phase 4 (Concurrency & State Audit)**: Audit shared mutable state, locks, and async/await primitives.
- **Phase 5 (Dependency Audit)**: Check package versions and import trees for vulnerabilities.

### Step 3: Defect Taxonomy & Severity Ranking
The agent classifies every discovered anomaly:
- **Taxonomy**: `Syntax`, `Semantic`, `Runtime`, `Concurrency`, `Integration`, `Performance`, `Security`.
- **Severity Ranking**: `Critical > High > Medium > Low > Informational`.
- **Confidence Levels**: `Confirmed` vs `Suspected`.

### Step 4: Structured Report Generation
Generate the formal **Defect Findings Report** containing JSON schemas for every finding with exact file paths, line ranges, root cause hypotheses, and remediation recommendations.
