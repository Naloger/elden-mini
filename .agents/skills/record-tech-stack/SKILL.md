---
name: record-tech-stack
description: Records or updates a technology entry in the workspace stack using the tech stack template, keeping STACK.md in sync.
---

# Skill: record-tech-stack

## Steps
1. COPY `.agents/templates/TEMPLATE_TECH_STACK_ENTRY.md` to `.agents/memory/research/[component-name].md`.
2. FILL IN Role, Version, Configuration, and Notes sections.
3. APPEND or UPDATE a one-line entry for the component in `.agents/memory/research/STACK.md` (create `STACK.md` from component files if missing).
4. IF the component is removed or deprecated, mark its entry in place — never delete historical records.
