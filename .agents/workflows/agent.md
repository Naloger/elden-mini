---
description: Dynamically lookup and invoke an agent persona from .agents/agents/ matching the specified agent role or topic, executing the user input with that persona's exact instructions and role constraints.
---

# Universal Agent Router & Runner Workflow (`/agent`)

This workflow dynamically resolves and executes any agent persona registered in `.agents/agents/` based on the specified role or query (e.g. `/agent planner`, `/agent defect-finder`, `/agent frontend-designer`).

---

## Workflow Execution Steps

### Step 1: Agent Resolution
1. Parse the requested agent role/query provided after `/agent` (e.g., `requirements-analyst`, `error-elicitor`, `architect`).
2. Look up the exact role in the agent registry (`.agents/agents/INDEX.md`) for the exact match, or fuzzy-match to the single best role.
3. If the name is partial (e.g. `/agent frontend`), resolve to the single best matching agent file (`frontend-designer.md`).
4. If no match, fall back to topic-based resolution: select the agent whose stated purpose best covers the query.

### Step 2: Persona Context Ingestion
1. Read the matched agent's markdown prompt file (`.agents/agents/<role>.md`).
2. Adopt the agent's exact `<role>`, `<security_boundary>`, `<academic_foundations>`, `<operational_constraints>`, and `<output_format>`.

### Step 3: Input Processing & Persona Execution
1. Wrap the remaining user prompt / input brief inside `<agent_input>` tags.
2. Execute the input strictly using the rules, checklists, and output formatting mandated by the loaded agent prompt.
3. Deliver the final output formatted according to that specific agent's schema.