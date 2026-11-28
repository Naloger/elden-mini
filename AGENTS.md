# AGENTS.md — EldenMini Workspace Boot

This is the entry point for any agent working in the **EldenMini** workspace (`dev` branch/worktree). Read this file first: it tells you *what* exists, *how the pieces relate*, and *where to look before you act* — so you avoid wasted tool calls, wrong binary paths, and repeated asset-pipeline mistakes.

---

## What this workspace is

A Godot 4.7.2 mobile-ready 3D boss-rush mini-game recreating **Elden Ring — Rykard, Lord of Blasphemy**, paired with a structured multi-agent `.agents/` framework. Project-specific facts, local tool paths, and invariants live in `ENVIRONMENT.md` and `PROJECT_*.md`; durable technical findings live in `.agents/memory/`.

## Top-level layout

| Path | Question it answers | Entry point |
|:---|:---|:---|
| `.agents/agents/` | WHO acts? (one role per file) | `.agents/agents/INDEX.md` |
| `.agents/skills/` | HOW to do something (one capability per folder) | `.agents/skills/INDEX.md` |
| `.agents/workflows/` | WHAT sequence drives an agent/pipeline | `.agents/workflows/*.md` |
| `.agents/templates/` | WHAT output schema each deliverable must follow | `.agents/templates/INDEX.md` |
| `.agents/memory/` | WHAT facts are already known (durable) | `.agents/memory/README.md` |
| `.agents/artifacts/` | WHAT this session produced (transient) | `ARTIFACT_POLICIES.md` |

## Recommended read order (the cache chain)

Each page is self-contained. Read them in this priority before running commands or editing scenes/assets:

1. `ENVIRONMENT.md` — host OS, PowerShell, exact paths for **Godot 4.7.2**, **Blender 5.2**, **Elden Ring**, **SoulsTools**, **Android SDK / ADB**, and known pitfalls.
2. `PROJECT_SUMMARY.md` — concise overview of EldenMini, tech stack, and combat/asset architecture.
3. `PROJECT_SKELETON.md` — project folder tree, worktree topology, and critical rigging/GDScript invariants.
4. `PROJECT_DETAIL.md` — per-folder one-line summaries across `scenes/`, `scripts/`, `shaders/`, `assets/`, `addons/`.
5. `PROJECT_POLICIES.md` — governing policies, asset/mobile budgets, copyright rules, and git rules.
6. `ARTIFACT_POLICIES.md` — transient artifact store rules.
7. `MCP.md` — connected MCP servers relevant to EldenMini (`godot`, `blender`, `adb`, `context7`, `exa`).

## Working rules

- **Never guess tool paths**: always read `ENVIRONMENT.md` before invoking Godot, Blender, SoulsTools, `adb`, or accessing Elden Ring game files.
- **Load the role before acting**: an agent executes from its own file in `.agents/agents/`, not from a summary.
- **Load the schema before producing output**: every deliverable must match its template in `.agents/templates/`.
- **Resolve by index, not by search**: check `.agents/agents/INDEX.md`, `.agents/skills/INDEX.md`, `.agents/templates/INDEX.md`, and `.agents/memory/research/` first.
- **Persist before it is lost**: durable technical discoveries (bone axes, asset IDs, shader fixes, export gotchas) go to `.agents/memory/` (`experiments/`, `logs/`, `research/`). Transient outputs go to `.agents/artifacts/`.
- **Verify headlessly before committing**: run Godot headless smoke verification (`--headless --path . --quit-after 120`) after scene/script/asset edits.
- **Conventions**: see `NAMING.md` for naming rules across `.agents/` and Godot (`scripts/`, `scenes/`, `shaders/`, `assets/`).
- **3D Animation Changes**: ALWAYS read/use `docs/AnimationSheets/AnimationTemplate.md` before modifying any rig bone, keyframe, or NLA track so coordinate spaces and signed bone axes are never inverted.

## See also

- `ENVIRONMENT.md` — exact machine paths and CLI recipes.
- `NAMING.md` — canonical naming conventions.
- `MCP.md` — Godot, Blender, and ADB MCP integration guide.
- `.agents/memory/research/TECH-elden-ring-asset-pipeline.md` — FromSoftware asset IDs, skeleton conventions, and Blender→Godot baking notes.
