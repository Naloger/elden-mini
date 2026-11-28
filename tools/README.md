# EldenMini AI & Developer QA Toolkit (`dev/tools/`)

One-command automated verification suite designed for both human developers and AI agents (prevents regressions in rigs, animations, combat timing, HUD, and visuals).

## Quick Run (All 4 Gates)
```powershell
# Run full suite (Rig QA + E2E Gameplay + Vulkan Visual Capture + Visual Diff Gate):
powershell -ExecutionPolicy Bypass -File tools/run_all_qa.ps1

# First-time setup (or after intentional visual changes) — record golden baseline PNGs:
powershell -ExecutionPolicy Bypass -File tools/run_all_qa.ps1 -UpdateBaseline

# Headless-only fast CI check (no GPU window needed):
powershell -ExecutionPolicy Bypass -File tools/run_all_qa.ps1 -SkipVisual
```

## Tools Included

| Script | Mode | What It Checks / Does |
|:---|:---|:---|
| `verify_rig_and_anims.gd` | Headless Godot | 19 structural/kinematic assertions: skybox active, HUD non-overlap, 6 real `c0000` clips + 5 real `c4710` clips, `bad_q == 0`, upright Pelvis, forward toes (`-Z`), true anatomical `R_Weapon`/`L_Weapon`, spear tip & upright hornshield directions, roll inversion, attack reach. |
| `test_gameplay_e2e.gd` | Headless Godot | End-to-end physics/combat simulation: `WALK` (`1.9 m/s`), `RUN` (`5.0 m/s`), `SPRINT` (`7.6 m/s` + stamina drain), `ROLL` real TAE i-frames (`0.4333s` blocks dmg -> vulnerable after) & `~4.34m` distance, `ATTACK` beam hit on Rykard, Phase 2 transition + HUD update, arena boundary clamps. |
| `capture_visual_qa.gd` | Vulkan Godot | **Data-driven multi-frame Visual QA harness**: reads `docs/VisualQA/scenarios.json` (8 scenarios, **32 distinct frames** stitched into 1x1, 2x2 & 3x2 filmstrips including 360° knight turnaround, locomotion gears, 6-frame roll, 6-frame spear+lance attack, Rykard attacks/VFX, and all 4 HUD states) and generates `visual_qa_report.md` in `.agents/artifacts/visual_qa/`. Supports `-- --scenario=<id>` for fast single-scenario runs. |
| `visual_diff_gate.gd` | Headless Godot | Zero-dependency Godot `Image` comparator vs `.agents/artifacts/visual_qa_baseline/`. Fails if changed pixels `> 3.5%` or MAE `> 0.030`, and writes red-highlighted `diff_*.png` heatmaps to `.agents/artifacts/visual_qa_diffs/` for visual triage. |
| `extract_elden_tae.py` | Python 3 (stdlib) | Binary FromSoftware Elden Ring `TAE3 (v0x1000D)` parser. Extracts exact i-frame (`JumpTable`), hitbox (`InvokeAttackBehavior`), and projectile (`InvokeBulletBehavior`) windows for `c0000` & `c4710` into `docs/AnimationSheets/elden_ring_tae_data.json`. |
