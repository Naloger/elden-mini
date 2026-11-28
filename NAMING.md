# Naming Conventions

Canonical naming rules for both the `.agents/` framework and the **EldenMini** Godot project. Every new entry must conform to these rules before it is added.

---

## 1. Agent Workspace Structure (`.agents/`)

| Folder | Question | Unit |
|:---|:---|:---|
| `.agents/agents/` | WHO acts? | One role per file |
| `.agents/skills/` | HOW to do it? | One reusable capability per folder |
| `.agents/workflows/` | WHAT sequence? | One orchestrated flow per file |
| `.agents/templates/` | WHAT output schema? | One canonical form per file |
| `.agents/memory/` | WHAT do we know? | Typed, durable records |
| `.agents/artifacts/` | WHAT was produced this session? | Transient outputs |

### Agents — `.agents/agents/<role>.md`
- Lowercase, kebab-case, single role noun (`planner.md`, `debug-solver.md`, `developer.md`).
- No `custom-` prefix, no `-agent` suffix, no acronyms.

### Skills — `.agents/skills/<verb>-<object>/`
- Verb-first action phrase, lowercase, kebab-case, containing `SKILL.md` (`discover-project/`, `find-patterns/`, `error-to-req/`).

### Workflows — `.agents/workflows/<role-or-action>.md`
- Named after the role (`plan.md`), utility verb (`cleanup.md`, `recall.md`), or `<input>-to-<output>` pipeline (`defect-to-solver.md`).

### Memory Records — `.agents/memory/<domain>/<TYPE>-...md`
- Domains: `experiments/` (`EXP`, `HYP`, `AB`), `logs/` (`LOG`, `DIAG`), `research/` (`RSRCH`, `TECH`).
- Uppercase prefix + date or kebab-case topic (e.g., `TECH-elden-ring-asset-pipeline.md`).
- Durable and append-only; indexed in the domain's `README.md`.

### Indexes
- `.agents/agents/INDEX.md`, `.agents/skills/INDEX.md`, `.agents/templates/INDEX.md` are authoritative registries.

---

## 2. Godot Project Naming Conventions (`dev/`)

| Category | Convention | Examples |
|:---|:---|:---|
| **Folders** | `snake_case` | `scenes/`, `scripts/`, `shaders/`, `assets/anims/player/` |
| **Scenes (`.tscn`)** | `snake_case` | `main.tscn`, `rykard_props.tscn` |
| **Scripts (`.gd`)** | `snake_case` | `player.gd`, `rykard_boss.gd`, `serpent_beam.gd`, `boss_camera.gd` |
| **Shaders (`.gdshader`)** | `snake_case` | `volcano_floor.gdshader`, `lava.gdshader` |
| **3D Assets (`.glb`)** | `snake_case` (or FromSoft ID prefix for map props) | `crucible_knight.glb`, `serpent_hunter.glb`, `rykard.glb`, `aeg270_501.glb` |
| **Textures (`.png`)** | `<asset>_<map>_<a\|n>.png` (`_a` albedo, `_n` normal) | `volcano_rock_a.png`, `volcano_rock_n.png`, `serpent_hunter_WP_A_0935_a.png` |
| **Scene Nodes** | `PascalCase` | `Player`, `Visual`, `WeaponPivot`, `RightWeaponAttachment`, `BossCamera`, `HUD` |
| **GDScript Functions / Vars** | `snake_case` (leading `_` for private) | `change_state()`, `_state_timer`, `trigger_attack()` |
| **Constants & Enums** | `UPPER_SNAKE_CASE` values, `PascalCase` enum name | `enum State { IDLE, WALK, RUN, ROLL, ATTACK }`, `WEAPON_REST_BASIS` |
| **Animation NLA Tracks** | lowercase `snake_case` | `idle`, `walk`, `run`, `roll`, `attack` |
| **Signals** | `snake_case` past tense | `hp_changed`, `stamina_changed`, `phase_changed`, `staggered`, `died` |
