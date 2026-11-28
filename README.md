# EldenMini

Single-scene, mobile-ready 3D boss-rush mini-game built with **Godot 4.7.2 (Mobile renderer)** recreating **Elden Ring — Rykard, Lord of Blasphemy** (God-Devouring Serpent) for Windows and Android APK.

## Workspace Documentation

| Document | Purpose |
|:---|:---|
| [AGENTS.md](AGENTS.md) | Entry point & recommended read order for agents and contributors |
| [ENVIRONMENT.md](ENVIRONMENT.md) | Exact host paths (Godot 4.7.2, Blender 5.2, Elden Ring, SoulsTools, Android SDK/ADB) & CLI recipes |
| [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) | High-level overview, tech stack, and architecture |
| [PROJECT_SKELETON.md](PROJECT_SKELETON.md) | Folder tree, worktree topology, and rigging/StateMachine invariants |
| [PROJECT_DETAIL.md](PROJECT_DETAIL.md) | Per-folder one-line summaries |
| [PROJECT_POLICIES.md](PROJECT_POLICIES.md) | Governing policies, mobile budgets, copyright note, and git rules |
| [ARTIFACT_POLICIES.md](ARTIFACT_POLICIES.md) | Transient artifact store rules |
| [NAMING.md](NAMING.md) | Naming conventions for `.agents/` and Godot files |
| [MCP.md](MCP.md) | Godot, Blender, ADB, Context7, Exa, and Graphify MCP server guide |

## Quick Headless Check

```powershell
& "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --quit-after 120
```

> **Note:** Extracted FromSoftware assets are used strictly for personal, non-commercial learning and prototyping.
