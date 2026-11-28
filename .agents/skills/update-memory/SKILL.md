---
name: update-memory
description: Writes or updates a fact in the correct memory domain without duplication, linking to canonical sources of truth and applying standard templates.
---

# Skill: update-memory

## Steps
1. DETERMINE the target domain: experiments, logs, or research (see `.agents/memory/README.md`).
2. WRITE to the corresponding file under `.agents/memory/<domain>/`.
3. Never duplicate facts across domains — link to canonical source of truth.
4. IF the update changes a decision, pattern, or contract, use the matching template from `.agents/templates/`.
5. AFTER creating a durable record, run `update-indexes` to append the entry to the domain README.
6. Template mapping: `TEMPLATE_ADR` → logs, `TEMPLATE_PATTERN` → research, `TEMPLATE_API_CONTRACT` → logs, `TEMPLATE_FEATURE` → logs, `TEMPLATE_BUG` → logs, `TEMPLATE_RELEASE` → logs, `TEMPLATE_TECH_STACK_ENTRY` → research.