---
description: Decompose goals into tasks, sequence dependencies, and produce TASKS.md via the planner agent.
---

# Plan Phase Workflow (`/plan`)

This workflow invokes **`planner`** to decompose high-level goals into actionable task lists with dependency chains and execution waves.

## Workflow Execution Steps

### Step 1: Context Hydration
1. Read `project.md` and `.agents/memory/logs/ACTIVE_CONTEXT.md` for current focus and constraints.
2. Check `.agents/memory/logs/README.md` and `.agents/memory/research/README.md` for existing work items.

### Step 2: Task Decomposition
1. Invoke `planner` agent with the goal statement.
2. Agent identifies dependencies, classifies them as BLOCKING/PARALLELIZABLE/INFORMATIONAL.
3. Agent breaks work into independently completable tasks sized for single sessions.

### Step 3: Wave Sequencing & Assignment
1. Tasks grouped into parallel execution waves.
2. Each task assigned to the appropriate agent per `.agents/agents/INDEX.md`.
3. Output written to `.agents/memory/logs/TASKS.md` with structured dependency annotations.

### Step 4: Feature Recording
If the work introduces new functionality, invoke `record-feature` skill to persist a feature record.
