---
name: persist-decision
description: Records an architectural or design decision as an ADR in permanent memory using the standard ADR template.
---

# Skill: persist-decision

## Steps
1. COPY `.agents/templates/TEMPLATE_ADR.md` to `.agents/memory/logs/ADR-[NEXT_NUM].md`.
2. DETERMINE next number by scanning existing `ADR-*.md` files in `.agents/memory/logs/`.
3. FILL IN Status, Date, Context, Decision, Impacted Files, and Consequences sections.