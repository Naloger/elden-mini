---
name: archive
description: Archives completed or stale runtime records to permanent memory without deletion, using the release template for versioned releases.
---

# Skill: archive

## Steps
1. TRIGGER when `ACTIVE_CONTEXT.md` (or equivalent runtime log) exceeds ~150 lines or a record reaches terminal status.
2. Mark finished items Finalized in place under `.agents/memory/logs/` — never delete.
3. IF a versioned release is due, use `record-release` with `TEMPLATE_RELEASE.md` to fold Unreleased items into a `RELEASE-[VERSION].md`.