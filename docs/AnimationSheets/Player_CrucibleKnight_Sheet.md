# Player Animation Sheet — Crucible Tree Knight (`crucible_knight.glb`)

> **STATUS:** Empirically & Visually Verified in Godot 4.7.2 (Vulkan RTX 3050 screenshots) & Blender 5.2 (`dev` branch, `scripts/player.gd` + `assets/crucible_knight.glb`)
> **FOR AI AGENTS:** `crucible_knight.glb` uses **100% REAL extracted Elden Ring (`c0000`) Havok animations**, converted via `havok_toolset.exe hk_to_gltf` and transferred cleanly in Blender 5.2 onto an X-reflected, right-handed `c0000_Armature` (`det = +1`) that matches rigid-rotated Crucible Tree armor (`+90° X, 180° Z`). **Do NOT reintroduce procedural approximations or swap hands back to X-mirrored naming!**

---

## 1. Metadata & Engine Integration Card

| Field | Value |
|:---|:---|
| **Character Asset** | `res://assets/crucible_knight.glb` (29 textured Crucible Tree armor meshes wired with real FromSoftware DDS `_a`/`_n` maps; 0 stray empties/icospheres) |
| **Skeleton / Armature** | `c0000_Armature` → `Skeleton3D` (150 FromSoftware `c0000` bones, **true right-handed anatomical L=`-X` / R=`+X`, Forward=`-Z`** via `M_X @ (R_x(+90°) @ M_gltf @ R_x(-90°)) @ M_X`) |
| **Controller Script** | `res://scripts/player.gd` (`CharacterBody3D`, explicit `enum State { IDLE, WALK, RUN, ROLL, ATTACK }`) |
| **Exported NLA Tracks (Real Elden Ring)** | `idle` (`a000_000000`, `3.00s`), `walk` (`a000_020000`, `1.32s`), `run` (`a000_020020`, `1.32s`), `roll` (`a000_027100`, `1.68s`), `attack` (`a037_030000`, `2.16s`) |
| **Authoring FPS (Blender)** | **`30 FPS`** (native FromSoftware Havok rate; all 5 clips transferred via exact algebraic `matrix_basis = rest_local^-1 @ (parent_world^-1 @ target_world)`) |
| **Root Motion Mode** | **In-Place** (horizontal `Master` XY drift stripped per frame; `CharacterBody3D.velocity` drives locomotion; vertical `RootPos`/`Pelvis` motion preserved for real roll somersault & stride) |
| **Crossfade Blend** | `0.10s` (`ap.play(cname, 0.10, speed_scale)` in `_play_player_anim()`) |
| **Facing Math (`player.gd`)** | `visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), rate * delta)` — character faces **`-Z`** (toes forward, cape on back); `trigger_dodge()` snaps facing to `_dodge_dir` |
| **Walk vs. Run Trigger** | Keyboard: `WASD` = `WALK` (`7.5 m/s`, `1.15x`), `Shift + WASD` = `RUN` (`11.5 m/s`, `1.45x`); Touch joystick: `> 0.72` magnitude = `RUN` |
| **Rotation Mode** | `QUATERNION` (all unit-normalized `|q| = 1.0`, `bad_q = 0`) |

### StateMachine ↔ Animation Mapping (`scripts/player.gd`)

```mermaid
stateDiagram-v2
    [*] --> IDLE : _ready() -> play("idle", 1.0x)
    IDLE --> WALK : move_dir > 0.05 (7.5 m/s, 1.15x)
    IDLE --> RUN : Shift or touch > 0.72 (11.5 m/s, 1.45x)
    WALK --> RUN : Shift or touch > 0.72
    RUN --> WALK : Shift released / touch <= 0.72
    WALK --> IDLE : move_dir <= 0.05
    RUN --> IDLE : move_dir <= 0.05

    IDLE --> ROLL : trigger_dodge() [25 stam, 2.4x, snaps to _dodge_dir]
    WALK --> ROLL : trigger_dodge()
    RUN --> ROLL : trigger_dodge()
    ATTACK --> ROLL : trigger_dodge() [roll-cancel!]
    ROLL --> IDLE : _state_timer (0.52s) <= 0 & no input
    ROLL --> WALK : _state_timer <= 0 & walk input
    ROLL --> RUN : _state_timer <= 0 & sprint input

    IDLE --> ATTACK : trigger_attack() [20 stam, 1.75x, cd 0.92s, beam @ 0.38s]
    WALK --> ATTACK : trigger_attack()
    RUN --> ATTACK : trigger_attack()
    ATTACK --> IDLE : _state_timer (0.88s) <= 0 & no input
    ATTACK --> WALK : _state_timer <= 0 & walk input
    ATTACK --> RUN : _state_timer <= 0 & sprint input
```

---

## 2. World & Rig Coordinate Contract (`c0000_Armature`)

### 2.1 True Anatomical Right-Handed Rig Alignment (No More X-Mirroring!)

Raw `havok_toolset` exports are left-handed X-mirrored (`L` at `+X`, `R` at `-X`), while raw FromSoftware FBX armor faces `+Z`. In `crucible_knight.glb`, BOTH are corrected to a single consistent right-handed frame (`det = +1`):
- **Armor FBXs (`BD_M_2115`, `HD_M_2115`, `AM_M_2110`, `LG_M_2110`):** rigid rotation `(+90° X, 0, 180° Z)` → toes at `+Y` in Blender = **`-Z` Forward in Godot**, `L = -X`, `R = +X`.
- **Skeleton & All 5 Real Clips:** `M_X @ (R_x(+90°) @ M_gltf @ R_x(-90°)) @ M_X` (preserving Blender's glTF conjugation!) with upright `Master` rest `[0, 0.70710678, 0, 0.70710678]`.
- **Resulting Verified Rest & Idle Poses (Godot Space):**
  - `IDLE Pelvis`: `(0.000, +0.935, 0.000)` (upright, centered)
  - `IDLE L_Foot` / `L_Toe0`: `(-0.248, +0.110, -0.069)` → `(-0.265, 0.000, -0.203)` (**True Left `-X`, toes pointing `-Z` forward!**)
  - `IDLE R_Foot` / `R_Toe0`: `(+0.248, +0.111, +0.169)` → `(+0.330, +0.001, +0.062)` (**True Right `+X`, toes pointing `-Z` forward!**)
  - `IDLE L_Weapon`: `(-0.334, +0.805, -0.125)` → **True Physical Left Hand (`-X`) = Crucible Hornshield**
  - `IDLE R_Weapon`: `(+0.363, +0.788, +0.067)` → **True Physical Right Hand (`+X`) = Serpent-Hunter Spear**

```text
TOP-DOWN VIEW (Godot World Space; Camera at +Z looking toward Rykard at -Z)
                      -Z (FORWARD / Toward Rykard)
                                  ^
            [CrucibleShield]      |      ^  [SerpentHunter Tip (+Z local) -> (+0.06, +0.28, -0.96)]
            horn/face (+Y local)  |      |
            = (-0.48,+0.04,-0.88) |      |
        (-X) L_Weapon ------------+------------ R_Weapon (+X)
             TRUE LEFT HAND       |       TRUE RIGHT HAND
                                  v
                      +Z (BACK / Cape facing Camera)
```

### 2.2 Verified Equipment Local Geometry & Attachment Contract (`scripts/player.gd`)

| Equipment | Mesh File | Verified Local Geometry Axes (Godot) | BoneAttachment3D Parent | Godot Rest Basis (`scripts/player.gd`) | Verified World Dir (`idle F00`) |
|:---|:---|:---|:---|:---|:---|
| **Serpent-Hunter** | `assets/serpent_hunter.glb` (pure static) | **`+Z` = Blade Tip (`+1.764m`)**, `-Z` = Pommel (`-0.453m`), `±X` = Crossguard width, `±Y` = Flat thickness | `RightWeaponAttachment` → **`R_Weapon`** (`+X`) | `Basis(Vector3(0.144317, -0.953806, -0.263490), Vector3(0.868875, 0.249569, -0.427519), Vector3(0.473529, -0.167242, 0.864755))` | Tip `+Z` → `(+0.06, +0.28, -0.96)` (forward & gently up) |
| **Crucible Shield** | `assets/crucible_shield.glb` (pure static) | **`+Y` = Front Face & Horn (`+0.558m`)**, **`±Z` = Tall Vertical Axis (`1.024m`)**, `±X` = Width (`0.734m`) | `LeftWeaponAttachment` → **`L_Weapon`** (`-X`) | `Basis(Vector3(0.089599, -0.514702, -0.852674), Vector3(-0.194558, 0.830579, -0.521810), Vector3(0.976790, 0.212648, -0.025720))` | Face `+Y` → `(-0.48, +0.04, -0.88)`, Tall `+Z` → `(+0.02, +0.999, +0.04)` (**100% upright!**) |

### 2.3 Cloth Weight Remapping & Real DDS Material Wiring (Mandatory on Re-Export)
1. **Havok Cloth Vertex Groups** on armor FBXs must remap before export:
   - `*cloak*`, `*mantle*`, `*cape*` → `Spine2`
   - `*skirt*`, `*hip*`, `*waist*` → `Pelvis`
   - Any other missing bone group → `Spine1`
2. **Real FromSoftware DDS Textures:** FBX import attaches broken dummy `'Image'` nodes; re-bake scripts must rebuild each material's Principled BSDF (`Metallic = 0.45`, `Roughness = 0.42`) wired explicitly to `BD_M_2115_H_{a,n}.dds`, `BD_M_2110_NH_{a,n}.dds`, `HD_M_2115_{a,n}.dds`, `AM_M_2110_{a,n}.dds`, and `LG_M_2110_{a,n}.dds`.

---

## 3. Real Elden Ring Animation Specifications (All 5 NLA Tracks)

| Track Name | Source Elden Ring HKX/GLB | Raw Frames / Len | Loop Mode | Playback Speed | Engine Hook / Timing | Motion Summary |
|:---|:---|:---|:---|:---|:---|:---|
| `idle` | `a000_000000.glb` (`c0000_a00_lo`) | 76f / `3.00s` | `LOOP_LINEAR` | `1.00x` | Default resting guard | Authentic Elden Ring combat idle; left foot slightly forward, subtle breathing & weapon poise |
| `walk` | `a000_020000.glb` (`c0000_a00_hi`) | 34f / `1.32s` | `LOOP_LINEAR` | `1.15x` | `move_speed = 7.5 m/s` | Authentic Elden Ring knight walk cycle; toes forward, natural counter-rotation |
| `run` | `a000_020020.glb` (`c0000_a00_hi`) | 34f / `1.32s` | `LOOP_LINEAR` | `1.45x` | `run_speed = 11.5 m/s` | Authentic Elden Ring sprint cycle; forward lean, vigorous stride |
| `roll` | `a000_027100.glb` (`c0000_a00_hi`) | 43f / `1.68s` | `LOOP_NONE` | `2.40x` | `dodge_duration = 0.52s`, `18.0 m/s`, i-frames | Genuine Elden Ring 360° Forward Medium Roll: airborne dive (`0.20s`), upside-down shoulder roll (`0.40s`, `Head.y=0.31m`), roll-through (`0.60s`), spring recovery (`1.00s+`) |
| `attack` | `a037_030000.glb` (`c0000_a3x`, Great Spear 1H R1) | 55f / `2.16s` | `LOOP_NONE` | `1.75x` | `_state_timer = 0.88s`, cd `0.92s`, beam @ **`0.38s`** | Genuine Elden Ring Great Spear 1H R1 Thrust: coil back (`0.20–0.35s`, `R_Hand.z=+0.34m`), explosive lunge thrust (`0.65–0.80s`, `R_Hand.z=-0.57m`, `+92cm` reach!), clean guard recovery (`1.50–2.00s`) |

### Attack Thrust Reach Profile (`a037_030000`, `R_Hand.z` in Godot; more negative = further forward)

```text
R_Hand.z (m)
+0.35 |   *---* (0.20–0.35s: Wind-up coil back)
+0.13 | *      \                              .* (2.00s: Guard)
 0.00 |---------*---------------------------*---
-0.57 |          \___*---*---* (0.65–1.00s: Full Great Spear Lunge Thrust! Beam @ 0.66s / 1.75x = 0.38s)
      +----+----+----+----+----+----+----+----+
      0.0  0.2  0.4  0.6  0.8  1.0  1.2  1.5  2.0s (raw clip time)
```

---

## 4. Visual & Kinematic Verification Gate (Run After Any Edit)

1. **Idle Posture & Equipment (`idle @ 0.0s`):**
   - `Pelvis.y ≈ 0.935`, `L_Toe0.z < L_Foot.z - 0.10`, `R_Toe0.z < R_Foot.z - 0.08` (toes point `-Z` forward!).
   - `R_Weapon.x > +0.30` (True Right Hand), `L_Weapon.x < -0.30` (True Left Hand).
   - Serpent-Hunter tip (`+Z` local) aims `z < -0.90, y > +0.15`; Crucible Shield front face/horn (`+Y` local) aims `z < -0.80` and tall axis (`+Z` local) aims `y > +0.95` (**never skyward horn!**).
2. **Real Attack Lunge (`attack @ 0.78s`):** `R_Hand.z < -0.50m` (`>= 0.85m` forward travel from wind-up!).
3. **Real 360° Forward Roll (`roll @ 0.40s`):** `Head.y < Pelvis.y` (inverted mid-somersault) recovering to `Head.y > 1.40` by `1.15s`.
4. **In-Game Vulkan Screenshot Check:** Visually confirm bronze-gold DDS armor textures, upright hornshield, forward spear tip, cape on back, forward toes, and non-overlapping HUD Boss HP bar (bottom-center).
