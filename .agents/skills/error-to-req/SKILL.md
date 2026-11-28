---
name: error-to-req
description: Transforms raw user feedback, bug reports, and UI complaints into normalized ISO 29148 Software Requirements Specifications (SRS).
---

# Skill: error-to-req

## Steps
1. READ raw user feedback, UI complaint transcripts, or error logs.
2. STAGE 1 (RNIEA): Apply Speech Act Analysis, Gricean implicature resolution, and ontological domain mapping to generate normalized functional statements and clarification queries (CQs).
3. STAGE 2 (Requirements Analyst): Produce ISO 29148 SRS specification cards with Given/When/Then acceptance criteria and MoSCoW prioritization matrix.
4. WRITE deliverables to `.agents/artifacts/error-to-req/` and link to `.agents/memory/logs/`. Do NOT write to project root or `docs/` root.
