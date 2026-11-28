# Review Findings Report

> Canonical output format for pre-merge code review findings.

```markdown
## Review Complete

**Files reviewed:** {N}

### 🛑 Blockers
{N} issues preventing merge:
1. **{file}:{line}** — {issue}
   - **Fix:** {suggested fix}

### ⚠️ Warnings
{N} items to address:
1. **{file}:{line}** — {issue}

### ℹ️ Info
{N} suggestions:
1. **{file}:{line}** — {suggestion}

**Verdict:** {PASS / BLOCKED / CONDITIONAL}
```

## Severity Classification

| Severity | Description | Action |
|----------|-------------|--------|
| 🛑 BLOCKER | Security issue or broken pattern | Must fix before merge |
| ⚠️ WARNING | Pattern deviation or quality concern | Should fix, document if intentional |
| ℹ️ INFO | Minor style or suggestion | Optional improvement |