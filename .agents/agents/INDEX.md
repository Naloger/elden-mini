# Agent Registry

Authoritative catalog of agent personas in this workspace. Each agent is a single markdown file that fully defines a role. Select an agent by reading this index, then load the matching `.agents/agents/<role>.md`.

## Roles

| Agent | File | Spawned By | Purpose |
|:---|:---|:---|:---|
| planner | `.agents/agents/planner.md` | `/plan` | Breaks work into tasks, sequences dependencies, assigns ownership |
| architect | `.agents/agents/architect.md` | `/architect` | Structural decisions, ADRs, pattern enforcement |
| developer | `.agents/agents/developer.md` | `/develop` | Implements features and fixes per plan and patterns |
| reviewer | `.agents/agents/reviewer.md` | `/review` | Pre-merge review, consistency, anti-pattern/security checks |
| researcher | `.agents/agents/researcher.md` | `/research` | External investigation: docs, prior art, dependencies |
| memory | `.agents/agents/memory.md` | `/persist` | Persists decisions/features/bugs/patterns to long-term memory |
| librarian | `.agents/agents/librarian.md` | `/recall` | Scoped context retrieval from memory |
| janitor | `.agents/agents/janitor.md` | `/cleanup` | Prunes runtime memory, archives, summarizes sessions |
| requirements-normalizer | `.agents/agents/requirements-normalizer.md` | `/build-requirements` | Normalizes unstructured input into formal intent |
| requirements-analyst | `.agents/agents/requirements-analyst.md` | `/build-requirements` | Elicitation and formal requirements specifications |
| error-elicitor | `.agents/agents/error-elicitor.md` | `/error-to-req` | User error elicitation protocols (CIT, bias mitigation) |
| defect-finder | `.agents/agents/defect-finder.md` | `/defect-finder` | Automated fault localization and triage |
| debug-solver | `.agents/agents/debug-solver.md` | `/debug-solver` | Systematic root-cause debugging |
| frontend-designer | `.agents/agents/frontend-designer.md` | `/frontend-design` | Frontend engineering and design systems |

## Dispatch

- Name your target role exactly as it appears in the **Agent** column.
- To run any agent ad hoc, use the `/agent <role>` router workflow.
- All agents must read their own file before acting; do not rely on this index alone.