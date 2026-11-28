# ARTIFACT_POLICIES.md — Artifact Store Overrides

Self-contained. Governs the `.agents/artifacts/` store in **EldenMini**: where transient outputs live, how they are named, and what overrides apply. Transient outputs are session-scoped and gitignored; durable facts belong in `.agents/memory/`, never here.

## Defaults

- **Location**: `.agents/artifacts/<pipeline>/` (one folder per workflow pipeline).
- **Naming**: zero-padded stage numbers (`01-normalized.md`, `02-spec.md`).
- **Lifespan**: ephemeral — gitignored (except `.gitkeep`) and pruned by the `janitor` agent; never treated as a source of truth.
- **Delivery rule**: no temporary test scripts (`test_*.gd`), scratch `.glb` files, or raw diagnostic dumps should be committed to the Godot project root or `assets/`.

## Overrides

| Override | Applies to | Replaces | Reason | Maintained by |
|:---|:---|:---|:---|:---|
| Godot import & shader caches | `.godot/` | `.agents/artifacts/` | Managed automatically by Godot Engine and excluded via `.gitignore` | Developer |
| Android build outputs | `*.apk`, `*.aab`, `*.pck`, `/android/` | `.agents/artifacts/` | Managed by Godot export presets; release APKs stage in sibling `../deploy/` worktree | Developer |
| Offline Blender baking scripts | Temporary `*.py` asset-bake scripts | Project root | Keep transient scratch scripts in agent scratch dir or `.agents/artifacts/blender/`; promote reusable scripts into a dedicated `tools/` folder only if stabilized | Developer |
| Research documentation | `../research/*.md` | `.agents/memory/research/` | Long-form Elden Ring extraction & boss move-set guides already live on the `research` branch; concise technical facts are indexed in `.agents/memory/research/` | Researcher |

## Escalation

- If a workflow insists on a path that conflicts with this file, this file wins.
- If a new artifact destination is needed, add it here instead of hard-coding it into a workflow.
