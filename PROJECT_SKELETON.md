# PROJECT_SKELETON.md — Project Profile & Folder Tree

**Self-contained page.** The canonical project profile, folder tree, and technical invariants for **EldenMini**. Read this second (after `ENVIRONMENT.md` and `PROJECT_SUMMARY.md`) to answer "what is where?" without listing directories.

---

## Project Profile

| Property | Value |
|:---|:---|
| Language(s) | GDScript, GLSL (`.gdshader`), Python (`bpy` offline pipeline scripts) |
| Framework / Engine | Godot `4.7.2-stable` (Mobile renderer, GLES/Vulkan mobile compatible) |
| Architecture style | Single-scene 3D boss-rush, explicit enum State Machines, signal-driven HUD |
| Plugins | `godot_mcp_server`, `godot_state_charts`, `panku_console` |
| Build / test commands | Full 4-gate QA suite: `powershell -ExecutionPolicy Bypass -File tools/run_all_qa.ps1` (or `-SkipVisual` headless-only) |
| Key conventions | Pure static meshes for weapons/shields; real Elden Ring `c0000`/`c4710` Havok NLA animations; right-handed X-reflected `c0000_Armature` (`R_Weapon`=Right, `L_Weapon`=Left) |

---

## Multi-Worktree Repository Topology

```text
C:\CalismaAlani\CodingC++\EldenMini\        # [main] repo root (minimal README)
├── dev\                                    # [dev] ACTIVE GODOT PROJECT ROOT (this worktree)
├── research\                               # [research] asset extraction & boss move-set research docs
└── deploy\                                 # [deploy] Android APK release staging
```

## Folder Tree (`dev/`)

```text
dev/
├── AGENTS.md                               # Workspace boot & cache chain
├── ENVIRONMENT.md                          # Host OS, exact paths (Godot, Blender, Elden Ring, SoulsTools, ADB)
├── PROJECT_SUMMARY.md                      # High-level overview & stack
├── PROJECT_SKELETON.md                     # This file — folder tree & invariants
├── PROJECT_DETAIL.md                       # Per-folder one-line summaries
├── PROJECT_POLICIES.md                     # Governing rules, mobile budgets, copyright & git policies
├── ARTIFACT_POLICIES.md                    # Transient artifact store rules
├── NAMING.md                               # Naming rules for .agents/ and Godot files
├── MCP.md                                  # Godot, Blender, ADB, Context7, Exa MCP guide
├── project.godot                           # Godot 4.7 project config (Mobile renderer, 1280x720)
├── .gitignore                              # Ignores .godot/, /android/, *.apk, export_presets.cfg, artifacts
├── .agents/
│   ├── agents/                             # Agent role definitions + INDEX.md
│   ├── skills/                             # Modular skills + INDEX.md
│   ├── workflows/                          # Orchestration workflows
│   ├── templates/                          # Deliverable schemas + INDEX.md
│   ├── memory/                             # Durable records (experiments/, logs/, research/)
│   └── artifacts/                          # Ephemeral session outputs (gitignored)
├── docs/
│   ├── AnimationSheets/                    # AI-readable 3D animation specs + real Elden Ring TAE3 JSON (elden_ring_tae_data.json)
│   └── VisualQA/                           # Data-driven multi-frame Visual Inspection test scenarios (VisualTestScenarios.md + scenarios.json)
├── scenes/
│   ├── main.tscn                           # Master boss-fight scene (Arena, Player, Boss, Camera, HUD)
│   └── rykard_props.tscn                   # Instanced Volcano Manor pillars, rubble & skull piles
├── scripts/
│   ├── player.gd                           # Crucible Knight controller + enum StateMachine + equipment attachment
│   ├── rykard_boss.gd                      # Two-phase Rykard (c4710) FSM, bone animation & attack patterns
│   ├── boss_camera.gd                      # Boss-tracking 3rd-person camera with screen shake
│   ├── boss_projectile.gd                  # Boss hazards (homing/sky skulls, shockwave, lava blob/pool, flame pillar)
│   ├── serpent_beam.gd                     # Serpent-Hunter golden wind-blade projectile
│   ├── hud.gd                              # Souls-style HP/Stamina/Boss bars + mobile virtual joystick & buttons
│   └── inspect_rykard.gd                   # Utility script for inspecting Rykard skeleton/bones
├── shaders/
│   ├── volcano_floor.gdshader              # Basalt volcanic arena floor with glowing magma cracks
│   ├── lava.gdshader                       # Animated glowing magma lake / lava pool shader
│   ├── volcano_sky.gdshader                # Procedural Volcano Manor caldera skybox shader
│   ├── serpent_wind_blade.gdshader         # Serpent-Hunter radiant spectral wind-lance shader (s34060_a / s34041_a)
│   └── rykard_magma_vfx.gdshader           # Rykard volcanic magma & screaming souls shader (s84005_a / s44010_a)
├── tools/
│   ├── run_all_qa.ps1                      # One-command 4-gate QA runner (Rig + E2E + Vulkan Visual QA + Diff Gate)
│   ├── verify_rig_and_anims.gd             # Headless automated rig/anim/HUD/skybox QA test (19 assertions)
│   ├── test_gameplay_e2e.gd                # Headless end-to-end locomotion, TAE i-frames, combat & phase E2E suite
│   ├── capture_visual_qa.gd                # Vulkan 8-view Visual QA screenshot harness (.agents/artifacts/visual_qa/)
│   ├── visual_diff_gate.gd                 # Zero-dependency Godot Image regression comparator + diff heatmap generator
│   ├── extract_elden_tae.py                # Binary Elden Ring TAE3 (v0x1000D) parser -> docs/AnimationSheets/elden_ring_tae_data.json
│   └── README.md                           # QA toolkit usage reference
├── assets/
│   ├── crucible_knight.glb                 # Player armor (29 meshes, c0000_Armature, 5 clean NLA animations)
│   ├── serpent_hunter.glb                  # Pure static Serpent-Hunter spear mesh (WP_A_0935)
│   ├── crucible_shield.glb                 # Pure static Crucible Hornshield mesh (WP_A_2013)
│   ├── rykard.glb                          # Rykard / God-Devouring Serpent boss mesh + Skeleton3D (c4710)
│   ├── rykard_arena.glb                    # Volcano Manor boss arena geometry
│   ├── rykard_cavern.glb                   # Surrounding volcanic caldera shell
│   ├── aeg270_*.glb / aeg277_*.glb         # Extracted Volcano Manor pillars, rocks, and prop pieces + textures
│   ├── textures/                           # Shared volcanic floor / environment textures
│   ├── ui/                                 # Real Elden Ring HUD sprites sliced from 01_common.tpf.dcx (SB_FE / SB_FE_01)
│   ├── vfx/                                # Real Elden Ring 3D VFX meshes & textures (s88830, s83063, s84042, s84005, s84711)
│   └── anims/
│       ├── player/                         # Raw extracted c0000 glTF animation references (a000_*)
│       └── rykard/                         # Raw extracted c4710 glTF animation references (a000_*)
└── addons/
    ├── godot_mcp_server/                   # Godot MCP live editor WebSocket server
    ├── godot_state_charts/                 # StateCharts addon
    └── panku_console/                      # Runtime developer console
```

---

## Critical Technical Invariants (Do Not Break)

1. **Right-Handed True Anatomical `c0000_Armature` (`crucible_knight.glb`)**:
   - Both Crucible Tree armor FBXs (`+90° X, 180° Z` rigid rotation) and the 150-bone `c0000_Armature` + all 5 real Elden Ring animations (`M_X @ (R_x(+90°) @ M_gltf @ R_x(-90°)) @ M_X`) are aligned to a single right-handed frame (`-Z` forward, `+Y` up, `+X` right).
   - Physical **right hand** (`+X` in Godot) is bone **`R_Weapon` / `R_Hand`** → holds **Serpent-Hunter** (`RightWeaponAttachment`).
   - Physical **left hand** (`-X` in Godot) is bone **`L_Weapon` / `L_Hand`** → holds **Crucible Hornshield** (`LeftWeaponAttachment`).
2. **Weapon & Shield Local Geometry Axes & Rest Bases (`scripts/player.gd`)**:
   - **Serpent-Hunter (`serpent_hunter.glb`)**: local **`+Z`** is blade tip (`+1.76m`, pommel `-0.45m`). `WEAPON_REST_BASIS` aims `+Z` forward & gently up `(+0.06, +0.28, -0.96)`.
   - **Crucible Shield (`crucible_shield.glb`)**: local **`+Y`** is front face & horn (`+0.558m`), local **`±Z`** is tall vertical height (`1.024m`). `SHIELD_REST_BASIS` stands the shield upright (`+Z` → `+Y` world) with horn/face pointing forward-left `(-0.48, +0.04, -0.88)`.
3. **Pure Static Weapon Meshes**:
   - Weapons/shields attached via `BoneAttachment3D` MUST NOT contain their own `Armature`/`Skeleton3D` or dummy `Icosphere` nodes; nested `Skeleton3D` under a character skeleton corrupts Godot skinning buffers (vertex sticking).
4. **Real Elden Ring Player & Boss Animations**:
   - Player (`crucible_knight.glb`) bakes 5 genuine FromSoftware `c0000` animations in-place: `idle` (`a000_000000`), `walk` (`a000_020000`), `run` (`a000_020020`), `roll` (`a000_027100` 360° medium forward roll), `attack` (`a037_030000` Great Spear 1H R1 thrust).
   - Boss (`rykard_boss.gd`) loads 5 genuine `c4710` Havok clips (`a000_000000`, `003000`, `003001`, `003004`, `003010`) onto `BossAnimPlayer`.
5. **Cloth Vertex Group Remapping & Real DDS Textures**:
   - FromSoftware Havok cloth bones (`cloak`/`mantle`/`cape`, `skirt`/`hip`/`waist`) not present in the base skeleton must be remapped to `Spine2`, `Pelvis`, and `Spine1` before export, and FBX materials must have real DDS `_a`/`_n` maps wired explicitly (ignoring broken dummy `'Image'` nodes).
6. **Clean StateMachine Discipline**:
   - Player locomotion and actions must flow strictly through `enum State { IDLE, WALK, RUN, ROLL, ATTACK }` and `change_state()` — never reintroduce overlapping `_is_dodging` / `_is_attacking` booleans.
7. **No Transient Artifacts in Project Tree**:
   - Temporary test/capture scripts (`test_*.gd`, `capture_shot.gd`, `calc_real_weapons.gd`) must be deleted before committing; ephemeral workflow outputs live in `.agents/artifacts/`.

## See Also

- `PROJECT_DETAIL.md` — per-folder one-line summaries.
- `ENVIRONMENT.md` — exact paths & CLI recipes.
- `.agents/memory/research/TECH-elden-ring-asset-pipeline.md` — full extraction & rigging reference.
