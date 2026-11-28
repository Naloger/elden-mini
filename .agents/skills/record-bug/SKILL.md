---
name: record-bug
description: Records a confirmed bug report in permanent memory using the standard bug template.
---

# Skill: record-bug

## Steps
1. COPY `.agents/templates/TEMPLATE_BUG.md` to `.agents/memory/logs/BUG-[NEXT_NUM].md`.
2. DETERMINE next number by scanning existing `BUG-*.md` files in `.agents/memory/logs/`.
3. FILL IN Status, Date, Symptom, and Reproduction Steps sections.
4. Leave Root Cause blank until confirmed by debugging.
5. IF a fix is applied, UPDATE the record's Status to Fixed and fill in Root Cause in place.