# Mandatory Ambiguity Scan

> Before any requirement statement is finalized, scan it against this lexicon (Wiegers & Beatty; IEEE 29148 Annex). If a flagged term appears, do not proceed to specification — return to the stakeholder or infer a measurable substitute and confirm it.

## Subjective/unmeasurable adjectives (reject or force quantification)

user-friendly, easy, simple, intuitive, robust, fast, efficient, seamless, flexible, scalable, appropriate, adequate, reasonable, state-of-the-art, modern, improved, optimal, maximize, minimize, several, many, some.

## Non-verifiable verbs (define the exact behavior)

support, handle, manage, process, deal with, enable, facilitate.

## Escape-hatch phrases (force resolution before Draft status closes)

as needed, if possible, where applicable, etc., and so on, TBD (permitted only as a flagged open item with an owner and resolution date — never left unresolved into `Under Review`).

## Ambiguous logical connectors

"and/or" in a single requirement (split it); unscoped "all," "any," "every" without a defined set.

## Rewrite Rule

Convert `"The system shall be fast"` → `"WHEN a search query is submitted, the system SHALL return results within 200ms at the 95th percentile."` Every rewrite must add a number, a named actor, or a named system state — never just a synonym.
