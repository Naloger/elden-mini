# Template Catalog

Canonical templates for the workspace. Agents are **template enforcers** — they must render all artifacts using these templates rather than embedding their own ad-hoc structures.

## Memory Record Templates

| Template | Used For | Enforcing Agents |
| :--- | :--- | :--- |
| `TEMPLATE_ADR.md` | Architecture Decision Records | architect, memory |
| `TEMPLATE_PATTERN.md` | Structural/architectural patterns | architect, memory |
| `TEMPLATE_API_CONTRACT.md` | REST/service contracts | developer, memory |
| `TEMPLATE_FEATURE.md` | Feature records | memory, planner |
| `TEMPLATE_BUG.md` | Bug reports | memory |
| `TEMPLATE_RELEASE.md` | Versioned releases | memory, janitor |
| `TEMPLATE_TECH_STACK_ENTRY.md` | Tech stack entries | memory, researcher |
| `TEMPLATE_RESEARCH.md` | Knowledge documents | researcher |
| `TEMPLATE_TASK_PLAN.md` | Task breakdown (TASKS.md) | planner |
| `TEMPLATE_REVIEW.md` | Review findings report | reviewer |

## Requirements Engineering Templates

| Template | Used For | Enforcing Agents |
| :--- | :--- | :--- |
| `TEMPLATE_EARS.md` | EARS requirement syntax (5 patterns) | requirements-normalizer, requirements-analyst |
| `TEMPLATE_RNIA_INTENT.md` | RNIEA intent normalization output | requirements-normalizer |
| `TEMPLATE_REQ_SPEC.md` | Single requirement specification | requirements-analyst |
| `TEMPLATE_RTM.md` | Requirements Traceability Matrix | requirements-analyst |
| `TEMPLATE_ELICITATION_QUESTIONNAIRE.md` | 6-section elicitation questionnaire | requirements-analyst |
| `TEMPLATE_ELICITATION_TECHNIQUES.md` | BABOK v3 technique selection | requirements-analyst |
| `TEMPLATE_AMBIGUITY_SCAN.md` | Mandatory ambiguity lexicon | requirements-analyst |
| `TEMPLATE_QUALITY_GATE.md` | Nine quality characteristics (ISO 29148) | requirements-analyst |

## Error Elicitation & UX Research Templates

| Template | Used For | Enforcing Agents |
| :--- | :--- | :--- |
| `TEMPLATE_USER_ERROR_ASSESSMENT.md` | 4-section 1-5 assessment questionnaire | error-elicitor |
| `TEMPLATE_USER_ERROR_REPORT.md` | Audit & incident report schema | error-elicitor |

## Debugging Templates

| Template | Used For | Enforcing Agents |
| :--- | :--- | :--- |
| `TEMPLATE_DEBUG_SCRATCHPAD.md` | XML output format (scratchpad/analysis/action) | debug-solver |
| `TEMPLATE_DEBUG_CHECKLISTS.md` | 3-phase debugging checklists | debug-solver |
| `TEMPLATE_DEBUG_STATE_MACHINE.md` | 5-state operational state machine | debug-solver |
| `TEMPLATE_DEFECT_CHECKLISTS.md` | 5 checklists A-E | defect-finder |
| `TEMPLATE_DEFECT_REPORT.md` | JSON finding report schema | defect-finder |

## Design Templates

| Template | Used For | Enforcing Agents |
| :--- | :--- | :--- |
| `TEMPLATE_DESIGN_FRAMEWORK.md` | 4-phase design execution framework | frontend-designer |