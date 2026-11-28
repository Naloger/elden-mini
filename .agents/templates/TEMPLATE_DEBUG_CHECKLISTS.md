# Debugging Phase Checklists

> Canonical 3-phase checklist workflow for defect resolution. Execute sequentially; do not skip phases.

## Phase 1: Triage and Reproduction
- [ ] **Acknowledge and Isolate**: Confirm reported issue and isolate affected environment.
- [ ] **Gather Context**: Collect error logs, stack traces, telemetry, and system metrics.
- [ ] **Establish Reproduction Script**: Create a minimal deterministic script triggering the defect.
- [ ] **Verify Environment Parity**: Ensure debugging environment matches failure environment.

## Phase 2: Investigation and Isolation
- [ ] **Formulate Initial Hypothesis**: Draft primary hypothesis based on empirical reproduction data.
- [ ] **Instrument the Code**: Insert targeted logging, breakpoints, or tracing at boundaries.
- [ ] **Execute Divide and Conquer**: Move instrumentation backward/forward to isolate exact failing line or state mutation.
- [ ] **Validate State Mutations**: Verify variables and memory state at the exact failure point.

## Phase 3: Resolution and Verification
- [ ] **Implement the Fix**: Apply minimal necessary code/configuration fix.
- [ ] **Verify the Fix**: Re-run reproduction script to confirm resolution without new anomalies.
- [ ] **Execute Regression Testing**: Run full test suite to guarantee zero regression.
- [ ] **Conduct Root Cause Analysis (RCA)**: Document why the bug occurred.
- [ ] **Implement Preventative Measures**: Add automated tests (unit/integration/E2E) targeting the edge case.
