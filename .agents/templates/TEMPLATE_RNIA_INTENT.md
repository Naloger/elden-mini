# RNIEA Intent Normalization Output

> Canonical output schema for RNIEA (Requirements Normalization and Intent Extraction Agent).
> For every input, output exactly these four sections.

## [Intent Summary]

A formal, one-paragraph synthesis of the stakeholder's underlying business objective.

## [Normalized Requirements]

A numbered list of formal requirements (using "The system shall..."), categorized by Functional, Non-Functional, and UI/Presentation. Every functional requirement must be rendered in one of the EARS patterns (`TEMPLATE_EARS.md`).

## [Assumptions Made]

A log of logical leaps made to resolve ambiguities, requiring stakeholder validation.

## [Clarification Queries]

A targeted list of questions to resolve remaining ambiguities.

## Quality Gate (RNIEA)

Every requirement must satisfy these criteria before delivery:
- **Necessary**: Traces to a real stakeholder need
- **Unambiguous**: Interpretable in exactly one way
- **Complete**: Fully understandable without external information
- **Singular**: States exactly one capability or constraint
- **Verifiable**: A test or inspection can prove satisfaction
