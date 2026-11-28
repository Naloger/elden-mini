# Task Plan (TASKS.md)

> Canonical task breakdown structure written to `.agents/memory/logs/TASKS.md`.

## Task Structure

Each task must be independently completable, produce a verifiable artifact, and be sized for single-session completion:

```markdown
- [ ] **Task: [name]**
  - **Owner:** [agent]
  - **Depends on:** [task IDs]
  - **Files:** [paths to create/modify]
  - **Verification:** [how to confirm completeness]
```

## Wave Structure

Group parallelizable work into waves:

| Wave | Tasks | Dependencies |
|------|-------|--------------|
| 1 | Task A, Task B | None (parallel) |
| 2 | Task C | Depends on A |
| 3 | Task D, Task E | Depends on B, C |

## Dependency Classification

- **BLOCKING** — Task B cannot start until Task A completes
- **PARALLELIZABLE** — Tasks A and B share no dependencies and can run concurrently
- **INFORMATIONAL** — Task B needs output from Task A but can start with stubs

## Output Document Format

```markdown
# Active Tasks

## Objective: [one-line goal]

### Wave 1 (Parallel)
- [ ] **Task: [name]** — [owner]
  - **Files:** [paths]
  - **Verification:** [criterion]

### Wave 2
- [ ] **Task: [name]** — [owner]
  - **Depends on:** Wave 1
  - **Files:** [paths]
```