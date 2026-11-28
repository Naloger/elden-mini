# TECH-elden-ring-asset-pipeline

* **Status:** Complete
* **Date:** 2026-11-28

## Research Question
What are the exact FromSoftware asset IDs, local extraction paths, Blender 5.2 → Godot 4.7 rigging/bone-axis mappings, and known failure modes for converting Elden Ring assets into mobile-ready `.glb` files for **EldenMini**?

## Sources Consulted
| Source | Type | Reliability | Included? |
|:---|:---|:---|:---|
| Local unpacked Elden Ring PC install (`C:\Games\EldenRing\Elden Ring\Game\`) | Level 1 | High | Yes |
| Local extracted caches (`C:\CalismaAlani\SoulsTools\extracted_rykard\`, `extracted_crucible\`) | Level 1 | High | Yes |
| Empirical Blender 5.2 & Godot 4.7.2 axis/skinning tests in `EldenMini/dev` | Level 1 | High | Yes |
| Sibling `research` worktree (`rykard-mobile-research.md`, `rykard-animations.md`) | Level 2 | High | Yes |

## Summary
Elden Ring assets are unpacked via `UXM Selective Unpack` (`chr/`, `parts/`, `map/`, `asset/`, `sd/`), extracted with `WitchyBND`, converted from `.flver` to `.fbx` via `SoulsModelTool` / `FLVER Editor` and from `.hkx` to `.glb` via `havok_toolset.exe hk_to_gltf`, then cleaned, textured, decimated, and exported as `.glb` in Blender 5.2. Critical gotchas resolved in EldenMini include aligning rigid-rotated FBX armor (`+90° X, 180° Z`) with X-reflected `c0000` real Havok animations (`M_X @ (R_x(+90°) @ M_gltf @ R_x(-90°)) @ M_X`) so both use true right-handed anatomical bones (`R_Weapon` = right hand, `L_Weapon` = left hand) with toes facing `-Z`, wiring real FromSoftware DDS maps past dummy FBX `'Image'` nodes, stripping nested dummy skeletons from weapons/shields to stop vertex sticking, and remapping Havok cloth vertex groups to `Spine2`/`Pelvis`/`Spine1`.

## Key Facts — Elden Ring Asset ID Map

| Game Asset | Internal ID / Container | Extracted Location | Godot Output (`dev/assets/`) |
|:---|:---|:---|:---|
| **Rykard / God-Devouring Serpent** | `c4710` (`c4710.chrbnd.dcx`, `c4710_l.texbnd.dcx`) | `SoulsTools\extracted_rykard\c4710-chrbnd-dcx` | `rykard.glb` + `rykard_*.png` |
| **Volcano Manor / Rykard Arena** | `m16_00_00_00` (`m16_00_00_00.msb.dcx`, `m16_pieces/`) | `SoulsTools\extracted_rykard\m16_pieces` | `rykard_arena.glb`, `rykard_cavern.glb` |
| **Arena Pillars & Props** | `aeg270_501/502/516/518/520/521/522/523`, `aeg277_089..097` | `SoulsTools\extracted_rykard\aeg_*` | `aeg270_*.glb`, `aeg277_*.glb` |
| **Serpent-Hunter Spear** | `wp_a_0935.partsbnd.dcx` (`WP_A_0935`) | `SoulsTools\extracted_rykard\wp_a_0935-partsbnd-dcx` | `serpent_hunter.glb` (pure static mesh) |
| **Crucible Tree Armor** | `bd_m_2115`, `hd_m_2115`, `am_m_2110`, `lg_m_2110` | `SoulsTools\extracted_crucible\` | `crucible_knight.glb` (29 textured meshes + 5 real ER NLA anims) |
| **Crucible Hornshield** | `wp_a_2013.partsbnd.dcx` (`WP_A_2013`) | `SoulsTools\extracted_crucible\wp_a_2013-partsbnd-dcx` | `crucible_shield.glb` (pure static mesh) |
| **Player Real Animations (`c0000`)** | `c0000_a00_lo` (`a000_000000`), `c0000_a00_hi` (`a000_020000`, `020020`, `027100`), `c0000_a3x` (`a037_030000`) | `dev\assets\anims\player\*.glb` | Baked in-place onto `c0000_Armature` inside `crucible_knight.glb` |

## Usage Guidance — Verified Rigging & Attachment Math

### 1. Hand Bones (Right-Handed X-Reflected `c0000_Armature`)
- **`R_Hand` / `R_Weapon`** sits at `+X` → **True Physical Right Hand** → attaches **Serpent-Hunter** (`RightWeaponAttachment`).
- **`L_Hand` / `L_Weapon`** sits at `-X` → **True Physical Left Hand** → attaches **Crucible Hornshield** (`LeftWeaponAttachment`).

### 2. Weapon & Shield Verified Local Axes & Rest Bases (`scripts/player.gd`)
- **Serpent-Hunter (`serpent_hunter.glb`)**: Blade tip is along local **`+Z`** (`+1.764m`), grip at `0`, pommel at `-0.453m`, crossguard along `±X`. `WEAPON_REST_BASIS` on `R_Weapon` aims `+Z` forward & gently upward `(+0.06, +0.28, -0.96)`.
- **Crucible Shield (`crucible_shield.glb`)**: Front face & horn protrude along local **`+Y`** (`+0.558m`), tall vertical height is along **`±Z`** (`1.024m`), width along `±X` (`0.734m`). `SHIELD_REST_BASIS` on `L_Weapon` aligns `+Z` straight UP (`+Y` world) and `+Y` (horn/face) forward-left `(-0.48, +0.04, -0.88)`.

### 3. Real Havok → Blender → Godot Animation Transfer Recipe
- Place `Skeleton.hkx`, `<compendium>.compendium`, and target `.hkx` clips in one directory and run `havok_toolset.exe hk_to_gltf <dir>`.
- Note: `havok_toolset` stores glTF rotation accessors as normalized `INT16` (`componentType 5122`) — they are **100% valid (`bad_q = 0`)** in Blender and Godot (only manual `FLOAT32` raw binary unpacking misreads them!).
- In Blender, build `c0000_Armature` rest bones with `M_X @ (R_x(+90°) @ world_gltf[i] @ R_x(-90°)) @ M_X` (preserving Blender's glTF conjugation!) and upright `Master` rest `[0, 0.70710678, 0, 0.70710678]`, then bake each clip frame algebraically via `matrix_basis = rest_local^-1 @ (target_world[parent]^-1 @ target_world[bn])` after stripping `Master` XY drift.

### 4. Cloth Weight Remapping & DDS Texture Wiring
- Remap missing cloth vertex groups (`cloak`/`mantle`/`cape` → `Spine2`, `skirt`/`hip`/`waist` → `Pelvis`, others → `Spine1`).
- Explicitly rebuild Principled BSDF materials using `BD_M_2115_H_{a,n}.dds`, `BD_M_2110_NH_{a,n}.dds`, `HD_M_2115_{a,n}.dds`, `AM_M_2110_{a,n}.dds`, `LG_M_2110_{a,n}.dds` (`Metallic = 0.45`, `Roughness = 0.42`) — never skip materials just because FBX import creates a broken dummy `'Image'` node.

## Gotchas & Pitfalls
- **Nested Skeleton Vertex Sticking**: Raw weapon FBXs include a dummy `Armature` (`WP_A_0935_swordspear`) and `Icosphere`. Exporting with `export_skins=False`, deleting non-mesh objects, clearing modifiers and vertex groups prevents Godot skinning uniform corruption.
- **glTF Conjugation Mismatch (`R_x(+90°) @ M` vs `R_x(+90°) @ M @ R_x(-90°)`)**: Omitting `@ R_x(-90°)` when building rest bones from raw glTF JSON rotates child bone local offsets 90° relative to `bpy.ops.import_scene.gltf`, twisting feet sideways during animations.
- **`a000_027000` vs `a000_027100`**: In Elden Ring `c0000_a00_hi`, `a000_027000` is a jump-landing crouch, whereas **`a000_027100`** is the true 360° Forward Medium Roll!
- **Stray `Icosphere` / Empty Nodes**: Always prune every object in Blender except `c0000_Armature` and bound armor meshes before glTF export.
- **Godot Import Cache**: Overwriting a `.glb` does not automatically update headless `-s` runs; remove stale `.godot/imported/<name>.*` and reimport with `--headless --editor --quit` (kill process once `.scn` appears if MCP/console plugins keep editor alive).

## Security & Legal Notes
- All extracted FromSoftware assets are strictly for personal/non-commercial prototyping (see `PROJECT_POLICIES.md`).

## Links
* `ENVIRONMENT.md`
* `PROJECT_SKELETON.md`
* `scripts/player.gd`
* `../research/rykard-mobile-research.md`
* `../research/rykard-animations.md`
