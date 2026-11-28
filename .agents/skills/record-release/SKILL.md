---
name: record-release
description: Converts the Unreleased section of CHANGELOG.md into a versioned release record using the release template.
---

# Skill: record-release

## Steps
1. READ the `## Unreleased` section of `.agents/memory/logs/CHANGELOG.md`.
2. COPY `.agents/templates/TEMPLATE_RELEASE.md` to `.agents/memory/logs/RELEASE-[VERSION].md`.
3. FILL IN Date, Type, and Included items (FEAT-*/BUG-*/PAT-* IDs) from the Unreleased section.
4. MOVE the Unreleased entries into the new release record and CLEAR the Unreleased section in `CHANGELOG.md`.
5. APPEND a one-line release entry to `CHANGELOG.md` referencing `RELEASE-[VERSION].md`.
6. DO NOT change status of the underlying FEAT/BUG records - they are referenced, not closed.