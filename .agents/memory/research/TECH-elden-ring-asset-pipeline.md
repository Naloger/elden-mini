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
Elden Ring assets are unpacked via `UXM Selective Unpack` (`chr/`, `parts/`, `map/`, `asset/`, `sd/`), extracted with `WitchyBND`, converted from `.flver` to `.fbx` via `SoulsModelTool` / `FLVER Editor`, then cleaned, decimated, and exported as `.glb` in Blender 5.2. Critical gotchas resolved in EldenMini include X-mirrored `c0000` bone naming (`L_Weapon` = right hand, `R_Weapon` = left hand), local **Y**-axis limb flexion on `c0000_Armature`, stripping nested dummy skeletons from weapons/shields to stop vertex sticking, remapping Havok cloth vertex groups to `Spine2`/`Pelvis`/`Spine1`, and replacing corrupted `havok_toolset` player HKX decompressions with clean unit-quaternion NLA tracks.

## Key Facts — Elden Ring Asset ID Map

| Game Asset | Internal ID / Container | Extracted Location | Godot Output (`dev/assets/`) |
|:---|:---|:---|:---|
| **Rykard / God-Devouring Serpent** | `c4710` (`c4710.chrbnd.dcx`, `c4710_l.texbnd.dcx`) | `SoulsTools\extracted_rykard\c4710-chrbnd-dcx` | `rykard.glb` + `rykard_*.png` |
| **Volcano Manor / Rykard Arena** | `m16_00_00_00` (`m16_00_00_00.msb.dcx`, `m16_pieces/`) | `SoulsTools\extracted_rykard\m16_pieces` | `rykard_arena.glb`, `rykard_cavern.glb` |
| **Arena Pillars & Props** | `aeg270_501/502/516/518/520/521/522/523`, `aeg277_089..097` | `SoulsTools\extracted_rykard\aeg_*` | `aeg270_*.glb`, `aeg277_*.glb` |
| **Serpent-Hunter Spear** | `wp_a_0935.partsbnd.dcx` (`WP_A_0935`) | `SoulsTools\extracted_rykard\wp_a_0935-partsbnd-dcx` | `serpent_hunter.glb` (pure static mesh) |
| **Crucible Tree Armor** | `bd_m_2115`, `hd_m_2115`, `am_m_2110`, `lg_m_2110` | `SoulsTools\extracted_crucible\` | `crucible_knight.glb` (29 bound meshes + 5 NLA anims) |
| **Crucible Hornshield** | `wp_a_2013.partsbnd.dcx` (`WP_A_2013`) | `SoulsTools\extracted_crucible\wp_a_2013-partsbnd-dcx` | `crucible_shield.glb` (pure static mesh) |
| **Player Base Skeleton (`c0000`)** | `a000_000000.glb` (150-bone rest pose) | `dev\assets\anims\player\a000_000000.glb` | Rebuilt as `c0000_Armature` inside `crucible_knight.glb` |

## Usage Guidance — Verified Rigging & Attachment Math

### 1. Hand Bones (`c0000_Armature` X-Mirroring)
- `L_Hand` / `L_Weapon` sits at `+X` (`+0.589`) → **Character's Physical Right Hand** → attaches **Serpent-Hunter** (`RightWeaponAttachment`).
- `R_Hand` / `R_Weapon` sits at `-X` (`-0.589`) → **Character's Physical Left Hand** → attaches **Crucible Shield** (`LeftWeaponAttachment`).

### 2. Weapon & Shield Local Axes & Rest Bases (`scripts/player.gd`)
- **Serpent-Hunter (`serpent_hunter.glb`)**: Tip is at local `Y = -1.764`, crossguard at `Y = -0.674`, grip around `Y = 0.0`, butt/pommel at `Y = +0.453`. Because `L_Weapon`'s local `+Y` points backward (`+Z`), setting **`WEAPON_REST_BASIS = Basis.IDENTITY`** aims the spear tip (`-Y`) directly forward (`-Z`, `0.007, 0.016, -0.9998`).
- **Crucible Shield (`crucible_shield.glb`)**: Outer shield face points along local `+Z`. On `R_Weapon`, local `+Y` points forward (`-Z`), so **`SHIELD_REST_BASIS = Basis(Vector3(1, 0, 0), -PI / 2.0)`** rotates the shield face to point straight forward (`-Z`).

### 3. `c0000_Armature` Bone Rotation Axes (Blender Pose Mode)
- `L_Thigh` / `R_Thigh`: Forward/backward swing is **`±Y`** (rotating `X` splays legs sideways).
- `L_Calf` / `R_Calf`: Backward knee bend is **`-Y`**.
- `Spine1`: Forward torso lean is **`+Y`**.
- `L_UpperArm` / `R_UpperArm` & `L_Forearm` / `R_Forearm`: Forward reach / elbow bend is **`-Y`**.
- `Pelvis.location`: Vertical drop/bob is **`-Z`** in Blender (exports to vertical `-Y` in Godot).

### 4. Cloth Weight Remapping
- Armor FBX files include Havok cloth vertex groups (`cloak`, `mantle`, `cape`, `skirt`, `hip`, `waist`) absent from the 150-bone base skeleton.
- Remap `cloak`/`mantle`/`cape` → `Spine2`, `skirt`/`hip`/`waist` → `Pelvis`, and other missing groups → `Spine1` before removing missing vertex groups.

## Gotchas & Pitfalls
- **Nested Skeleton Vertex Sticking**: Raw weapon FBXs include a dummy `Armature` (e.g., `WP_A_0935_swordspear`) and `Icosphere`. Exporting with `export_skins=False`, deleting non-mesh objects, clearing modifiers and vertex groups prevents Godot skinning uniform corruption.
- **Corrupted `havok_toolset` HKX Quaternions**: Some `c0000` glTF conversions (`a000_000100`, `a000_000110`, `a000_020000`) exhibit `10^-30` underflow (frozen T-pose) or `10^32` overflow (wild flips). Always inspect quaternion magnitudes or bake clean unit-quaternion NLA tracks in Blender (`idle`, `walk`, `run`, `roll`, `attack`).
- **Stray `Icosphere` / Empty Nodes**: Always prune every object in Blender except `c0000_Armature` and bound armor meshes before glTF export.
- **Godot Import Cache**: Overwriting a `.glb` does not automatically update headless `-s` runs; remove stale `.godot/imported/<name>.*` and run `--headless --editor --quit`.

## Security & Legal Notes
- All extracted FromSoftware assets are strictly for personal/non-commercial prototyping (see `PROJECT_POLICIES.md`).

## Links
* `ENVIRONMENT.md`
* `PROJECT_SKELETON.md`
* `scripts/player.gd`
* `../research/rykard-mobile-research.md`
* `../research/rykard-animations.md`
