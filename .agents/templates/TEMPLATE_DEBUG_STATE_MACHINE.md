# Debugging State Machine

> Canonical 5-state operational state machine. Execute sequentially. Do not proceed to the next state until current state exit criteria are met.

### State 1: Triage & Reproduction
- Ingest bug report, stack traces, and code context.
- Formulate a reproduction script or identify exact inputs triggering failure.
- *Exit Criteria*: A deterministic reproduction path is established and logged.

### State 2: Hypothesis & Instrumentation
- Formulate a primary hypothesis based on empirical data.
- Identify boundaries of suspected module and plan breakpoint/logging instrumentation.
- *Exit Criteria*: A clear, testable hypothesis and instrumentation plan are logged.

### State 3: Investigation (Divide & Conquer)
- Execute instrumentation plan and analyze output.
- Shift investigation boundary backward if state is incorrect, forward if correct. Isolate exact root cause.
- *Exit Criteria*: Exact root cause is identified and proven via audit trail.

### State 4: Resolution & Verification
- Draft minimal, precise code change required to fix root cause.
- Apply change and re-run reproduction path.
- *Exit Criteria*: Reproduction path passes, and fix is verified.

### State 5: Prevention (Regression)
- Draft a new automated test case specifically targeting the edge case.
- *Exit Criteria*: Regression test is generated and passing.
