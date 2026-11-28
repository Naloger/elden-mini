---
description: Execute systematic single-agent error investigation and fault resolution using debug-solver
---

# Debug & Error Solver Workflow (`/debug-solver`)

This workflow invokes **`debug-solver`** to systematically triage, isolate, resolve, and verify runtime errors, test failures, or bug reports across the application.

## Workflow Execution Steps

### Step 1: Ingestion & Log Context Extraction
Pass the reported bug description, stack trace, or failing test command to `debug-solver`:

1. Wrap the error output or test log inside `<error_log>` tags to enforce strict data boundary safety.
2. The agent executes **Phase 1: Triage and Reproduction** to isolate the environment and establish a deterministic reproduction script or command.

### Step 2: Scientific Hypothesis & Code Instrumentation
The agent transitions to **State 2 (Hypothesis & Instrumentation)**:
- Formulate a falsifiable hypothesis based on empirical evidence (never guess).
- Insert targeted logging, assertions, or tracer code at suspected module boundaries.

### Step 3: Investigation (Divide & Conquer)
The agent executes **State 3 (Investigation)**:
- Perform binary search narrowing on codebase, inputs, or states.
- Shift investigation boundaries backward/forward until the exact failing line or state mutation is isolated.
- Maintain a continuous `<scratchpad>` audit trail of every step and observation.

### Step 4: Resolution & Empirical Verification
The agent transitions to **State 4 (Resolution & Verification)**:
- Implement the minimal atomic code fix for the identified root cause.
- Re-run the reproduction command/test to empirically verify resolution.
- Execute full regression test suite to ensure zero regressions.

### Step 5: Regression Prevention & Root Cause Summary
The agent executes **State 5 (Prevention)**:
- Write a new automated regression test (Unit/Feature/Integration) targeting the specific edge case.
- Present a concise Root Cause Analysis (RCA) summary including cause, fix, and verified test results.
