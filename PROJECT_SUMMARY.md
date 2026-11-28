# PROJECT_SUMMARY.md — EldenMini Overview

**Self-contained page.** High-level overview of **EldenMini**. Read this to answer "what are we building and with what stack?" before diving into `PROJECT_SKELETON.md` or `PROJECT_DETAIL.md`.

---

## One-Paragraph Summary

**EldenMini** is a single-scene, mobile-ready 3D boss-rush mini-game built in **Godot 4.7.2 (Mobile renderer)** targeting **Android APK** deployment. It recreates the iconic **Elden Ring — Rykard, Lord of Blasphemy** (Volcano Manor / God-Devouring Serpent) boss fight using real extracted FromSoftware 3D assets (decimated and re-baked in Blender 5.2 for mobile budgets): the player controls a **Crucible Tree Knight** wielding the **Serpent-Hunter** spear and **Crucible Hornshield** with touch + keyboard/mouse controls, dodge i-frames, stamina management, and Serpent-Hunter wind-blade projectiles against a two-phase Rykard boss with procedural & skeletal attack patterns, volcanic arena shaders, and Souls-style HUD.

---

## Detected Stack

| Area | Value |
|:---|:---|
| **Engine** | Godot Engine `4.7.2-stable` (`renderer/rendering_method="mobile"`, ETC2/ASTC VRAM compression) |
| **Language(s)** | GDScript (game logic), Godot Shading Language / `.gdshader` (volcanic floor & lava), Python `bpy` (offline Blender 5.2 asset pipeline) |
| **3D Asset Pipeline** | Elden Ring (UXM unpacked) → WitchyBND → SoulsModelTool / FLVER Editor → Blender 5.2 (decimate, cloth weight remap, NLA animation baking, static weapon cleanup) → glTF 2.0 (`.glb`) |
| **Installed Godot Plugins** | `godot_mcp_server` (live editor MCP bridge), `godot_state_charts`, `panku_console` |
| **Target Platform(s)** | Windows desktop (dev/testing) & Android APK (`1280x720`, `canvas_items` stretch, virtual joystick + action buttons) |
| **Testing / Verification** | Godot CLI headless smoke test (`--headless --quit-after 120`) + SceneTree simulation scripts (`-s`) |
| **Version Control** | Git multi-worktree layout (`main`, `dev`, `research`, `deploy`) pushed to `github.com/Naloger/elden-mini` |

---

## Architecture Style

- **Single-Scene Boss Arena (`scenes/main.tscn`)**: All gameplay runs inside one cohesive 3D arena (`Main`) containing the volcanic cavern (`rykard_cavern.glb`), boss arena floor (`rykard_arena.glb` + `volcano_floor.gdshader` + `lava.gdshader`), Volcano Manor props (`scenes/rykard_props.tscn`), `Player`, `Boss`, `BossCamera`, and `HUD`.
- **Explicit Finite State Machines (FSM)**:
  - **Player (`scripts/player.gd`)**: Clean `enum State { IDLE, WALK, RUN, ROLL, ATTACK }` with centralized `change_state()` entry/exit transitions, camera-relative locomotion, boss lock-on facing, stamina regen, dodge i-frames, `BoneAttachment3D` equipment binding, and Serpent-Hunter beam spawning.
  - **Boss (`scripts/rykard_boss.gd`)**: 14-state two-phase FSM (`IDLE`, `TELEGRAPH`, Phase 1 serpent attacks, Phase 2 Blasphemous Blade & skull rain attacks at ≤55% HP, `STAGGERED` at 360 poise, `RECOVER`, `DEAD`) driving `c4710` skeleton bones and spawning projectiles (`scripts/boss_projectile.gd`).
- **Signal-Driven UI & Camera**: `Player` and `Boss` communicate exclusively via signals (`hp_changed`, `stamina_changed`, `phase_changed`, `staggered`, `died`) to `HUD` (`scripts/hud.gd`) and group calls to `BossCamera` (`scripts/boss_camera.gd`).

---

## Coexisting Tooling

- `.agents/` — multi-agent roles, skills, workflows, templates, and durable memory.
- `addons/godot_mcp_server/`, `addons/godot_state_charts/`, `addons/panku_console/` — Godot editor/runtime plugins.
- Sibling worktrees: `../research/` (Elden Ring pipeline & Rykard animation research docs) and `../deploy/` (APK release artifacts).

---

## Last Discovery Run

- `2026-11-28` — Initialized full EldenMini project profile, environment paths, and `.agents/` workspace structure.

## See Also

- `ENVIRONMENT.md` — exact tool and game paths on this host.
- `PROJECT_SKELETON.md` — folder tree and technical invariants.
- `PROJECT_DETAIL.md` — per-folder deep summaries.
- `PROJECT_POLICIES.md` — governing policies and constraints.
