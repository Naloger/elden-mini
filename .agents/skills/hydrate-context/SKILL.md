---
name: hydrate-context
description: Reads project profile, active context, stack, and relevant patterns, synthesizing them into 3-5 constraints scoped to the current task.
---

# Skill: hydrate-context

## Steps
0. READ `ENVIRONMENT.md` for host OS, shell, toolchain, and common failure modes. Do not assume a shell or language runtime exists where it does not.
1. READ `PROJECT_SKELETON.md` for language, framework, and architecture details.
2. READ `.agents/memory/logs/ACTIVE_CONTEXT.md` for current focus and recent changes.
3. READ `.agents/memory/research/STACK.md` for technology stack details.
4. SEARCH `.agents/memory/research/` for patterns matching the current task domain.
5. SYNTHESIZE findings into 3-5 actionable constraints.
6. RETURN synthesized context to caller.
