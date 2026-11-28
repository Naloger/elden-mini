# Defect Finder Checklists

> Canonical 5 structured checklists for fault localization. Execute Checklist A through E.

## Checklist A: Pre-Debugging Preparation
- [ ] Confirm bug report / symptom logs contain reproduction steps, expected behavior, actual behavior, and environment details.
- [ ] Parse target source files, establish baseline, and identify language, framework, and entry points.
- [ ] Map dependency graph and third-party import trees.

## Checklist B: Fault Localization (Binary Search & Delta Debugging)
- [ ] Confirm deterministic vs nondeterministic reproduction.
- [ ] Isolate failure boundaries (input space bisection, git commit bisection).
- [ ] Evaluate preconditions, postconditions, and invariants for every function.
- [ ] Trace off-by-one errors, boundary conditions, swallowed exceptions, and null references.

## Checklist C: Concurrency & Shared State Audit
- [ ] Identify shared mutable state (`global`, `static`, `AtomicInteger`, `synchronized`, `threading`, `async/await`).
- [ ] Audit call graphs for race conditions, deadlocks, livelocks, and missing/inconsistent synchronization locks.
- [ ] Stress-test timing and thread interleavings.

## Checklist D: Data Flow & Memory Corruption
- [ ] Identify corrupted data elements or unexpected variable mutations.
- [ ] Trace all write operations and data flow pipelines.
- [ ] Audit memory safety, buffer overflows, resource leaks, and unclosed connections.

## Checklist E: Post-Repair & Report Validation
- [ ] Verify root cause is addressed directly (not symptoms).
- [ ] Confirm no regression introduced in existing test suites.
- [ ] Produce structured JSON finding report (per `TEMPLATE_DEFECT_REPORT.md`).