---
description: Prune runtime memory, archive completed work, and summarize sessions via the janitor agent.
---

# Cleanup Workflow (`/cleanup`)

This workflow invokes **`janitor`** to prune runtime memory, archive completed work, and summarize sessions.

## Workflow Execution Steps

### Step 1: State Assessment
1. Check ACTIVE_CONTEXT.md size (threshold: ~150 lines / ~2000 tokens).
2. Identify completed tasks in TASKS.md (marked `[x]`).
3. Check SESSION.md for content needing summarization.

### Step 2: Task Archival
1. For each completed task, determine the appropriate memory domain (logs or research).
2. Use the matching template to create a permanent record.
3. Update the domain README via `update-indexes` skill.

### Step 3: Session Summarization
1. Read SESSION.md and TASKS.md.
2. Write summary to `.agents/memory/logs/CHANGELOG.md` under "Unreleased".
3. Clear SESSION.md content after summarization.

### Step 4: Context Pruning
1. Move old entries from ACTIVE_CONTEXT.md to archived storage.
2. Keep the most recent 5-10 entries in Current Focus and Recent Changes.
3. Remove completed tasks from TASKS.md.
