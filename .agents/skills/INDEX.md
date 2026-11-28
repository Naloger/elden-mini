# Workspace Skills Index

This index catalog defines all modular skills installed in the **EldenMini** workspace (`.agents/skills/`).

| Skill Name | Path | Description | Trigger / Usage |
|:---|:---|:---|:---|
| **`hydrate-context`** | `.agents/skills/hydrate-context/SKILL.md` | Synthesizes project profile, active context, and stack into task constraints. | Startup, task init |
| **`discover-project`** | `.agents/skills/discover-project/SKILL.md` | Detects tech stack, package manager, and build/test configuration. | Stack change, missing docs |
| **`persist-decision`** | `.agents/skills/persist-decision/SKILL.md` | Records architectural decisions as ADRs using templates. | `/architect`, structural changes |
| **`record-feature`** | `.agents/skills/record-feature/SKILL.md` | Creates feature cards under roadmap and updates features index. | `/plan`, feature additions |
| **`record-bug`** | `.agents/skills/record-bug/SKILL.md` | Logs bug reports with symptoms and reproduction steps. | `/defect-finder`, `/debug-solver` |
| **`find-patterns`** | `.agents/skills/find-patterns/SKILL.md` | Searches structural rules and anti-patterns matching domain. | `/develop`, `/review` |
| **`locate-api`** | `.agents/skills/locate-api/SKILL.md` | Resolves service/node contracts across modules. | `/develop`, cross-module work |
| **`update-memory`** | `.agents/skills/update-memory/SKILL.md` | Updates durable facts in correct memory domains. | `/persist` |
| **`update-indexes`** | `.agents/skills/update-indexes/SKILL.md` | Appends fast-path index entries after record creation. | After any durable memory write |
| **`archive`** | `.agents/skills/archive/SKILL.md` | Archives completed runtime records to permanent memory. | Context threshold (~150 lines) |
| **`summarize-session`** | `.agents/skills/summarize-session/SKILL.md` | Appends session trace summary into `CHANGELOG.md`. | `/cleanup`, session end |
| **`error-to-req`** | `.agents/skills/error-to-req/SKILL.md` | Normalizes raw user complaints into ISO 29148 SRS cards. | `/error-to-req`, feedback triage |
| **`record-pattern`** | `.agents/skills/record-pattern/SKILL.md` | Records structural patterns via `TEMPLATE_PATTERN`. | `find-patterns` miss, architect approval |
| **`record-api-contract`** | `.agents/skills/record-api-contract/SKILL.md` | Records interface/signal contracts via `TEMPLATE_API_CONTRACT`. | After contract implementation |
| **`record-release`** | `.agents/skills/record-release/SKILL.md` | Folds `Unreleased` into versioned releases via `TEMPLATE_RELEASE`. | `/archive`, release cut |
| **`record-tech-stack`** | `.agents/skills/record-tech-stack/SKILL.md` | Records stack entries via `TEMPLATE_TECH_STACK_ENTRY`. | Stack change, discover-project |
| **`find-docs`** | `.agents/skills/find-docs/SKILL.md` | Retrieves up-to-date docs and API references for any developer technology. | Library/engine questions |
| **`context7-mcp`** | `.agents/skills/context7-mcp/SKILL.md` | Query current library/framework docs via Context7. | Godot/Blender API docs |
| **`exa-search`** | `.agents/skills/exa-search/SKILL.md` | Semantic web search via Exa POST /search. | Web retrieval, ranked results |
| **`exa-contents`** | `.agents/skills/exa-contents/SKILL.md` | Exa POST /contents for extracted text and subpages. | Reading known URLs |
| **`build-with-exa`** | `.agents/skills/build-with-exa/SKILL.md` | Builds apps and agents on Exa API and SDKs. | Exa integrations |
| **`graphify-mcp`** | `.agents/skills/graphify-mcp/SKILL.md` | Codebase knowledge-graph queries, architectural node lookup, and PR blast radius. | Architecture analysis, PR impact |
