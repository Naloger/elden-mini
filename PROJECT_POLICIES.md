# PROJECT_POLICIES.md — Governing Policies & Overrides

**Self-contained page.** The authoritative source for policy decisions and overrides in **EldenMini**. Everything an agent is *not allowed to guess* is ruled here.

---

## Policy Table

| Policy | Rule | Overrides | Maintained by |
|:---|:---|:---|:---|
| **Non-Commercial Asset Usage** | Original Elden Ring models, textures, animations, and audio belong to FromSoftware / Bandai Namco. Use extracted assets strictly for personal learning, prototyping, and non-commercial experiments; replace with original/licensed assets before any public store release. | — | User / Architect |
| **Mobile Renderer First** | All shaders, materials, and lighting must stay compatible with Godot's `mobile` renderer (`ETC2/ASTC` VRAM compression) and Android GPU budgets (decimated meshes, reasonable texture sizes, zero desktop-only post-processing assumptions). | — | Architect / Developer |
| **Static Equipment Meshes Only** | Held weapons and shields (`serpent_hunter.glb`, `crucible_shield.glb`) must be exported as pure static `MeshInstance3D` without nested `Skeleton3D`, dummy armatures, or stray `Icosphere` nodes. | — | Developer |
| **Clean Explicit State Machines** | Character and boss behaviors (`player.gd`, `rykard_boss.gd`) must use explicit `enum State` transitions with centralized enter/exit handling — no ad-hoc overlapping action booleans. | — | Architect / Developer |
| **No Secrets Committed to Git** | Never commit API keys, tokens, passwords, phone numbers, or local private credentials into `MCP.md`, scripts, or configs. Use env placeholders (e.g., `"{env:EXA_API_KEY}"`). | `C:\CalismaAlani\AI\MCP.md` raw-key examples | Reviewer / Developer |
| **Headless Verification Before Push** | Every code, scene, or asset milestone must pass a headless Godot run (`--headless --path . --quit-after 120`) with 0 script/scene errors before committing. | — | Developer / Reviewer |
| **Clean Git Worktree Hygiene** | Active development happens on branch `dev` (`C:\CalismaAlani\CodingC++\EldenMini\dev`). Delete temporary diagnostic scripts (`test_*.gd*`) before committing, and push verified milestones to `origin/dev`. | — | Developer |
| **Verify Reimport After `.glb` Edits** | Whenever Blender overwrites a `.glb` in `assets/`, force a Godot editor import scan (and clear stale `.godot/imported/<asset>.*` if needed) before testing. | — | Developer |

---

## Personal / Preference Overrides

1. **Communication language**: Respond concisely in **Turkish** when conversing with the user, with honest status reporting and clickable `file://` Markdown links using forward slashes.
2. **Git sync routine**: After completing and verifying a milestone on `dev`, commit with a clear conventional commit message and push to `origin/dev`.
3. **Sandbox awareness on Windows**: Run Godot, Blender, and file edits inside the standard sandbox; elevate only commands strictly blocked by the sandbox (such as git worktree `index.lock` writes or reading outside-workspace `C:\Games\EldenRing`).

---

## Process Rules

- Written policies here outrank defaults in `.agents/templates/`, `NAMING.md`, and `AGENTS.md`.
- Record durable architectural or asset-pipeline discoveries in `.agents/memory/research/` so future sessions never rediscover them from scratch.

## See Also

- `NAMING.md` — naming conventions.
- `ARTIFACT_POLICIES.md` — artifact store overrides.
- `ENVIRONMENT.md` — exact tool paths and common failure workarounds.
