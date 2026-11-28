---
name: summarize-session
description: At session end, reads runtime session/task data and writes a session trace summary into CHANGELOG.md under Unreleased.
---

# Skill: summarize-session

## Steps
1. AT session end, READ `.agents/memory/logs/SESSION.md` and `.agents/memory/logs/TASKS.md`.
2. WRITE a summary entry into `.agents/memory/logs/CHANGELOG.md` under "## Unreleased".
3. CLEAR completed items from `.agents/memory/logs/TASKS.md`.
