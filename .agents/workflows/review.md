---
description: Pre-merge code review and pattern compliance checks via the reviewer agent.
---

# Review Workflow (`/review`)

This workflow invokes **`reviewer`** to perform pre-merge code review, pattern compliance checks, and security scanning.

## Workflow Execution Steps

### Step 1: Collect Changes
1. Gather changed files via `git diff` or from `ACTIVE_CONTEXT.md`.
2. Load relevant patterns from `.agents/memory/research/` using `find-patterns` skill.

### Step 2: Pattern Compliance
1. Verify naming conventions, module placement, and API patterns.
2. Check error handling consistency across changed files.

### Step 3: Security Scan
1. Check for SQL injection (raw queries without binding), hardcoded secrets, mass assignment.
2. Check for XSS in Vue templates (v-html without DOMPurify).

### Step 4: Quality Check & Report
1. Scan for debug remnants (console.log, dd, var_dump), placeholders (TODO, FIXME, HACK).
2. Classify findings as BLOCKER, WARNING, or INFO.
3. Return structured verdict with concrete fix suggestions.
