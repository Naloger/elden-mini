---
name: find-patterns
description: Searches workspace patterns for entries matching a description or domain, returning rules and anti-patterns.
---

# Skill: find-patterns

## Steps
1. SEARCH `.agents/memory/research/` for files matching the target domain description.
2. READ matching pattern files.
3. RETURN matching rules and anti-patterns to the caller.
4. IF no matching pattern exists, FLAG to `architect` persona as a candidate, then RECORD via `record-pattern` with `TEMPLATE_PATTERN.md`.