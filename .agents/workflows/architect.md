---
description: Evaluate structural decisions, record ADRs, and maintain pattern catalog via the architect agent.
---

# Architect Workflow (`/architect`)

This workflow invokes **`architect`** to evaluate design trade-offs, record Architecture Decision Records, and enforce pattern consistency.

## Workflow Execution Steps

### Step 1: Decision Context
1. Read `project.md`, existing ADRs in `.agents/memory/logs/`, and patterns in `.agents/memory/research/`.
2. Identify what decision is needed (module structure, technology choice, cross-cutting pattern).

### Step 2: Evaluation
1. Evaluate options against fit, complexity, maintainability, and risk.
2. Check existing patterns before recommending new ones. Use `find-patterns` skill.

### Step 3: ADR Creation
1. Copy `.agents/templates/TEMPLATE_ADR.md` to `.agents/memory/logs/ADR-[NEXT].md`.
2. Fill in Context, Decision, Impacted Files, and Consequences.
3. Update the domain README via `persist-decision` skill.

### Step 4: Pattern Catalog Update
If a new pattern is established, create pattern entry in `.agents/memory/research/` using TEMPLATE_PATTERN.md.
