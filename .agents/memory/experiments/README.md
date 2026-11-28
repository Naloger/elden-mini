# Memory — Experiments

## Folder
`.agents/memory/experiments/`

Purpose: long-term, append-only home for controlled experiments, hypotheses, A/B tests, and their results — the empirical evidence base of the workspace. This folder is a **future-use template** — no records exist yet; when experiments run, they are logged here following the conventions below.

Owners: researcher, defect-finder, debug-solver

## Type
Record types stored in this folder:

| Type | ID Prefix | File Naming | Example |
| :--- | :--- | :--- | :--- |
| Experiment | `EXP` | `EXP-[YYYYMMDD]-[name].md` | `EXP-20260806-tokenizer-comparison.md` |
| Hypothesis | `HYP` | `HYP-[YYYYMMDD]-[name].md` | `HYP-20260806-latency-cache.md` |
| A/B or variant trial | `AB` | `AB-[YYYYMMDD]-[name].md` | `AB-20260806-cache-strategy.md` |

Each record is a single markdown file. It is **never deleted** — outcomes are recorded in place with status markers.

## Methodology

### Scientific Method (hypothesis-driven investigation)
Every experiment follows the classic scientific method, applied to code:

1. **Observe** — gather empirical data (logs, stack traces, timings) *before* theorizing. Do not deduce root cause before observing behavior. *(Agans, Debugging: The 9 Indispensable Rules, 2006)*
2. **Hypothesize** — state a **falsifiable** prediction: "If I change X, then measurable Y improves by ≥Z%." A hypothesis with no measurable prediction is not an experiment. *(Popper, The Logic of Scientific Discovery, 1959)*
3. **Experiment** — make one controlled change, with a reproducible trigger and a defined baseline. *(Zeller, Why Programs Fail, 2009)*
4. **Verify** — rerun to confirm the effect is real, not noise; re-test the baseline after any change.
5. **Conclude** — record the outcome (`Accepted` / `Rejected` / `Inconclusive`) and the evidence trail.

### A/B Testing (controlled experiments)
For performance/UX trade-offs, compare a **control** against **treatment(s)** in the same environment. Keep all variables fixed except the one under test, and record sample size, duration, and variance — a result without statistical context is anecdotal. *(Kohavi, Tang & Xu, Trustworthy Online Controlled Experiments, 2020)*

### Delta Debugging (failure isolation)
When an experiment exposes a regression, isolate the minimal failing change rather than guessing: bisect the change set (input space, git history, or configuration) to find the smallest subset that still reproduces the failure. *(Zeller & Hildebrandt, Simplifying and Isolating Failure-Inducing Input, 2002)*

### Divide and Conquer (binary search on code)
Systematically halve the search space — file, function, or line — until the failure domain is isolated. *(Agans, 2006)*

### Change One Variable at a Time
Modify only one element per iteration to preserve causal clarity. Every step must be traceable in the experiment record's audit trail.

### Evidence Traceability
Link every experiment to:
- the `logs/` records and stack traces that produced its data,
- the commit/version under test,
- the feature/bug IDs the experiment supports.

### Escalation
Accepted outcomes that establish new patterns or architecture go to `architect` (ADR/pattern record); otherwise link to the relevant feature/bug.

### Record Template (future use)

```markdown
# EXP-[YYYYMMDD]-[name]

* **Status:** [Planned | Running | Accepted | Rejected | Inconclusive]
* **Date:** YYYY-MM-DD
* **Version under test:** [commit/hash]

## Hypothesis
[falsifiable prediction: "If X, then Y changes by Z%"]

## Method
[setup, controlled variables, baseline, procedure]

## Results
[data, observations, variance/sample size]

## Outcome
[accepted / rejected / inconclusive — with rationale]

## Links
* [logs used]
* [related feature/bug IDs]
```
