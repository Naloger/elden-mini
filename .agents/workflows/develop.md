---
description: Implement features and fixes following plans and patterns via the developer agent.
---

# Develop Workflow (`/develop`)

This workflow invokes **`developer`** to implement features and fixes according to task plans, established patterns, and API contracts.

## Workflow Execution Steps

### Step 1: Task & Context Load
1. Read task from `.agents/memory/logs/TASKS.md` and active context from `ACTIVE_CONTEXT.md`.
2. Read relevant patterns from `.agents/memory/research/` and API contracts from `.agents/memory/logs/`.

### Step 2: Locate Analogs
1. Use `locate-api` skill to find existing contracts for new endpoints.
2. Read existing analog files for pattern reference.

### Step 3: Implementation
1. Follow project conventions (snake_case PHP, camelCase TS, PascalCase Vue, Controller→Service→Model).
2. Make targeted edits using the Edit tool. Never overwrite without reading first.

### Step 4: Update Memory
1. Record changes in `ACTIVE_CONTEXT.md`.
2. Document new API contracts in `.agents/memory/logs/` using TEMPLATE_API_CONTRACT.md.
3. Mark task complete in `TASKS.md` and signal `reviewer`.
