# PROJECT_DETAIL.md — Per-Folder Deep Summaries

**Self-contained page.** One-line responsibility map for every folder in **EldenMini** (`dev/` worktree and sibling worktrees). Read this to answer "which folder holds X?" before searching the tree.

---

## How to maintain

- Update a row whenever a folder's responsibility changes or a new folder is added.
- Keep summaries **one line each** — full technical detail lives in code or `.agents/memory/`.

---

## Folder Summaries

### Workspace skeleton (`dev/.agents/`)

- `.agents/agents/` — Agent persona definitions (WHO acts). See `.agents/agents/INDEX.md`.
- `.agents/skills/` — Reusable procedural capabilities (HOW). See `.agents/skills/INDEX.md`.
- `.agents/workflows/` — Multi-step orchestration pipelines (WHAT sequence).
- `.agents/templates/` — Canonical Markdown/JSON deliverable schemas. See `.agents/templates/INDEX.md`.
- `.agents/memory/` — Durable append-only project facts (`experiments/`, `logs/`, `research/`). See `.agents/memory/README.md`.
- `.agents/artifacts/` — Ephemeral session outputs (gitignored, pruned by `janitor`). See `ARTIFACT_POLICIES.md`.

### Godot Project Code & Assets (`dev/`)

| Folder | Responsibility | Last looked |
|:---|:---|:---|
| `docs/AnimationSheets/` | AI-readable 3D animation breakdown specs, signed bone-axis contracts, F-curve charts, and kinematic verification gates (`AnimationTemplate.md`) | 2026-11-28 |
| `scenes/` | Godot `.tscn` scenes (`main.tscn` master boss arena and `rykard_props.tscn` prop cluster) | 2026-11-28 |
| `scripts/` | Core GDScript gameplay logic: player FSM, Rykard boss AI/bones, camera, projectiles, HUD | 2026-11-28 |
| `shaders/` | Mobile-compatible `.gdshader` files for glowing volcanic floor cracks and animated lava | 2026-11-28 |
| `assets/` | Optimized `.glb` 3D models (Crucible Knight, Serpent-Hunter, Shield, Rykard, Arena, Cavern, Volcano Manor props) and PNG albedo/normal textures | 2026-11-28 |
| `assets/anims/player/` | Reference `c0000` glTF skeleton rest pose (`a000_000000.glb`) and raw extracted HKX-converted player clips | 2026-11-28 |
| `assets/anims/rykard/` | Raw extracted `c4710` Rykard animation reference `.glb` files | 2026-11-28 |
| `assets/textures/` | Shared tileable environment textures (e.g., `volcano_rock_a.png`, `volcano_rock_n.png`) | 2026-11-28 |
| `addons/godot_mcp_server/` | Live Godot Editor MCP WebSocket plugin (connects to `godot-mcp-enhanced`) | 2026-11-28 |
| `addons/godot_state_charts/` | Godot StateCharts addon (installed/enabled in `project.godot`) | 2026-11-28 |
| `addons/panku_console/` | In-game runtime developer console & expression monitor plugin | 2026-11-28 |
| `.godot/` | Auto-generated Godot import cache & shader cache (gitignored; delete matching entries to force `.glb` reimport) | 2026-11-28 |

### Sibling Worktrees & External Asset Caches

| Folder | Responsibility | Last looked |
|:---|:---|:---|
| `../research/` | `research` branch: Elden Ring extraction pipeline guide (`rykard-mobile-research.md`) and Rykard bone/move-set map (`rykard-animations.md`) | 2026-11-28 |
| `../deploy/` | `deploy` branch: Android APK build/export staging | 2026-11-28 |
| `C:\CalismaAlani\SoulsTools\extracted_rykard\` | Intermediate unpacked FBX/FLVER/DDS files for Rykard, Serpent-Hunter, and Volcano Manor arena | 2026-11-28 |
| `C:\CalismaAlani\SoulsTools\extracted_crucible\` | Intermediate unpacked FBX/FLVER/DDS files for Crucible Tree armor and Crucible Hornshield | 2026-11-28 |

## See Also

- `PROJECT_SKELETON.md` — folder tree and rigging/code invariants.
- `PROJECT_SUMMARY.md` — high-level overview.
- `ENVIRONMENT.md` — exact tool paths and CLI commands.
