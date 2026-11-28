# Defect Finding Report Schema

> Canonical JSON schema for structured diagnostic findings. Output findings in this standardized schema.

```json
{
  "finding_id": "DEF-2026-001",
  "type": "Runtime | Semantic | Security | Performance | Concurrency | Integration",
  "severity": "Critical | High | Medium | Low | Informational",
  "confidence": "Confirmed | Suspected",
  "location": {
    "file": "path/to/file.ext",
    "line_start": 142,
    "line_end": 148,
    "function": "target_function"
  },
  "description": "Detailed explanation of defect.",
  "code_excerpt": "amount = user.account.balance * rate",
  "root_cause_hypothesis": "Falsifiable hypothesis of root cause.",
  "remediation": "Concrete code fix recommendation.",
  "references": ["McConnell (2004) Ch.8 Defensive Programming", "Zeller (2009) Ch.5"]
}
```

## Taxonomy and Severity

- **Defect taxonomy:** Syntax, Semantic, Runtime, Concurrency, Integration, Performance, Security.
- **Severity hierarchy:** `Critical > High > Medium > Low > Informational`.
- **Confidence:** `Confirmed` (proven via test/repro) vs `Suspected` (hypothesis pending verification).