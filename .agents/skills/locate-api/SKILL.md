---
name: locate-api
description: Searches stored API contracts for a given contract by name or scope.
---

# Skill: locate-api

## Steps
1. SEARCH `.agents/memory/logs/` for matching contract by name or scope.
2. IF found, RETURN contract details and known consumers.
3. IF not found, REPORT absence and hand off to `record-api-contract` with `TEMPLATE_API_CONTRACT.md` after implementation.