---
description: Fast context retrieval from memory — query past decisions, patterns, and contracts via the librarian agent.
---

# Recall Workflow (`/recall`)

This workflow invokes **`librarian`** to retrieve context about past decisions, patterns, and contracts from memory.

## Workflow Execution Steps

### Step 1: Query Parsing
1. Parse what the caller is looking for (decision, pattern, API contract, feature, bug, technology).
2. Determine which memory domains to search (experiments, logs, research).

### Step 2: Domain README Search (Fast Path)
1. Search the domain READMEs first: `.agents/memory/logs/README.md`, `.agents/memory/research/README.md`, `.agents/memory/experiments/README.md`.
2. For each matching entry, read the full record.

### Step 3: Direct Search (Fallback)
1. If READMEs don't contain the answer, grep directly in domain directories.
2. `.agents/memory/logs/` (ADR, feature, bug, API, changelog), `.agents/memory/research/` (patterns, stack), `.agents/memory/experiments/`.

### Step 4: Synthesis
1. Combine findings grouped by domain with file paths.
2. If nothing found, report absence and suggest creating a record via `/persist`.
