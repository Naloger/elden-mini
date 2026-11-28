---
name: record-api-contract
description: Records a REST or service contract in permanent memory using the API contract template for later resolution by locate-api.
---

# Skill: record-api-contract

## Steps
1. COPY `.agents/templates/TEMPLATE_API_CONTRACT.md` to `.agents/memory/logs/[endpoint-name].md`.
2. FILL IN Method + Path, Request, Response, and Consumers sections.
3. Contracts are resolved by `locate-api` — no separate index entry required for endpoints.
4. IF the contract supersedes an existing one, mark the old file's status in place — never delete.