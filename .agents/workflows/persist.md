---
description: Persist decisions, features, bugs, and patterns to long-term memory via the memory agent.
---

# Persist Memory Workflow (`/persist`)

This workflow invokes **`memory`** to write structured records to the correct memory domain and update the domain README.

## Workflow Execution Steps

### Step 1: Domain & Type Determination
1. Classify the content (decision → logs, feature → logs, bug → logs, pattern → research, tech/research → research).
2. Select the matching template from `.agents/templates/` (TEMPLATE_ADR.md, TEMPLATE_FEATURE.md, TEMPLATE_BUG.md, TEMPLATE_PATTERN.md, TEMPLATE_API_CONTRACT.md, TEMPLATE_TECH_STACK_ENTRY.md).

### Step 2: Duplicate Check
1. Search existing records and domain READMEs for the same topic.
2. If found, update existing record instead of creating duplicate.

### Step 3: Record Creation
1. Assign next sequential ID (ADR-[N], FEAT-[N], BUG-[N], etc.).
2. Copy template to target directory and fill all sections using the Write tool.

### Step 4: Index Update
1. Run `update-indexes` to append a one-line entry to the domain README.