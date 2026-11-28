# Player Animation Sheet — Crucible Tree Knight (`crucible_knight.glb`)

> **STATUS:** Verified & Active (`dev` branch, `scripts/player.gd` + `assets/crucible_knight.glb`)
> **FOR AI AGENTS:** Read Section 1 & Section 2 in full before touching `crucible_knight.glb`, `serpent_hunter.glb`, `crucible_shield.glb`, or `scripts/player.gd`. Every angle, sign, bone name, and rest basis below was empirically verified in Blender 5.2 and Godot 4.7.2.

---

## 1. Metadata & Engine Integration Card

| Field | Value |
|:---|:---|
| **Character Asset** | `res://assets/crucible_knight.glb` (29 bound Crucible Tree armor meshes, 0 stray empties/icospheres) |
| **Skeleton / Armature** | `c0000_Armature` → `Skeleton3D` (150 FromSoftware `c0000` bones; rest pose sourced from `assets/anims/player/a000_000000.glb`) |
| **Controller Script** | `res://scripts/player.gd` (`CharacterBody3D`, explicit `enum State { IDLE, WALK, RUN, ROLL, ATTACK }`) |
| **Exported NLA Tracks** | `idle` (`2.40s`), `walk` (`1.20s`), `run` (`0.80s`), `roll` (`0.72s`), `attack` (`0.72s`) |
| **Authoring FPS (Blender)** | `25 FPS` (Blender default scene rate on factory settings → `60f = 2.40s`, `30f = 1.20s`, `20f = 0.80s`, `18f = 0.72s`) |
| **Root Motion Mode** | **In-Place** (`CharacterBody3D.velocity` moves capsule; `Master` bone stays locked at `(0, 0, 0)`) |
| **Crossfade Blend** | `0.12s` (`ap.play(cname, 0.12)` in `_play_player_anim()`) |
| **Facing Math (`player.gd`)** | `visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), rate * delta)` — character faces **`-Z`** |
| **Rotation Mode** | `QUATERNION` (baked from `XYZ` Euler in Blender; all quaternions unit-normalized `|q| = 1.0`) |

### StateMachine ↔ Animation Mapping (`scripts/player.gd`)

```mermaid
stateDiagram-v2
    [*] --> IDLE : _ready() -> play("idle")
    IDLE --> WALK : move_dir > 0.05 (speed 7.0)
    IDLE --> RUN : input > 0.7 or SHIFT (speed 11.5)
    WALK --> RUN : input > 0.7 or SHIFT
    RUN --> WALK : input <= 0.7
    WALK --> IDLE : move_dir <= 0.05
    RUN --> IDLE : move_dir <= 0.05

    IDLE --> ROLL : trigger_dodge() [25 stam]
    WALK --> ROLL : trigger_dodge() [25 stam]
    RUN --> ROLL : trigger_dodge() [25 stam]
    ATTACK --> ROLL : trigger_dodge() [roll-cancel allowed!]
    ROLL --> IDLE : _state_timer (0.45s) <= 0 & no input
    ROLL --> WALK : _state_timer <= 0 & walk input
    ROLL --> RUN : _state_timer <= 0 & run input

    IDLE --> ATTACK : trigger_attack() [20 stam, cd 0.65s]
    WALK --> ATTACK : trigger_attack() [20 stam, cd 0.65s]
    RUN --> ATTACK : trigger_attack() [20 stam, cd 0.65s]
    ATTACK --> IDLE : _state_timer (0.60s) <= 0 & no input
    ATTACK --> WALK : _state_timer <= 0 & walk input
    ATTACK --> RUN : _state_timer <= 0 & run input
```

---

## 2. World & Rig Coordinate Contract (`c0000_Armature`)

### 2.1 X-Mirroring Warning (CRITICAL)

> **CRITICAL:** `c0000_Armature` in glTF is **X-MIRRORED** relative to standard English bone names!
> - **`L_*` bones (`L_UpperArm`, `L_Forearm`, `L_Hand`, `L_Weapon`, `L_Thigh`, `L_Calf`)** are at **`+X` (Physical RIGHT side of the knight)** → holds **Serpent-Hunter Spear**!
> - **`R_*` bones (`R_UpperArm`, `R_Forearm`, `R_Hand`, `R_Weapon`, `R_Thigh`, `R_Calf`)** are at **`-X` (Physical LEFT side of the knight)** → holds **Crucible Hornshield**!

```text
TOP-DOWN VIEW (Godot World Space; Camera behind player at +Z looking toward Rykard at -Z)
                      -Z (FORWARD / Toward Rykard)
                                  ^
            [CrucibleShield]      |      ^  [SerpentHunter Tip: local -Y -> world -Z]
            face = -Z             |      |
        (-X) R_Weapon ------------+------------ L_Weapon (+X)
             (-0.589, 0.956)      |      (+0.589, 0.956)
             Physical LEFT        |      Physical RIGHT
                                  v
                      +Z (BACK / Toward Camera)
```

### 2.2 Per-Bone Signed Local Axis Dictionary (Blender Pose Mode `XYZ` Euler)

| Bone Name | Physical Side | `+X` Effect | `+Y` Effect | `+Z` Effect | Safe Range (Deg) | Primary Action Axis |
|:---|:---|:---|:---|:---|:---|:---|
| `Pelvis` (Loc) | Center of Mass | `±X` sway | `±Y` back/fwd | **`-Z` crouch / drop down** (Blender) | `Z: [-0.45m, 0.00m]` | Loc **`-Z`** (vertical drop) |
| `Spine1` | Upper Torso | Avoid | **`+Y` lean FORWARD** / `-Y` lean back | `±Z` yaw/counter-twist | `Y: [0°, +35°]`, `Z: [-10°, +10°]` | **`+Y`** lean, **`±Z`** sway |
| `L_Thigh` | **Right** Thigh (`+X`) | Sideways micro-shift (avoid!) | **`+Y` swing FORWARD** / `-Y` swing BACK | `+Z` splay outward | `Y: [-45°, +60°]` | **`±Y`** (stride) |
| `R_Thigh` | **Left** Thigh (`-X`) | Sideways micro-shift (avoid!) | **`+Y` swing FORWARD** / `-Y` swing BACK | `-Z` splay outward | `Y: [-45°, +60°]` | **`±Y`** (stride) |
| `L_Calf` | **Right** Knee (`+X`) | No-op (avoid!) | **`-Y` bend knee BACKWARD** *(NEVER `+Y`!)* | Sideways snap (avoid!) | `Y: [-85°, 0°]` | **`-Y` ONLY** |
| `R_Calf` | **Left** Knee (`-X`) | No-op (avoid!) | **`-Y` bend knee BACKWARD** *(NEVER `+Y`!)* | Sideways snap (avoid!) | `Y: [-85°, 0°]` | **`-Y` ONLY** |
| `L_UpperArm` | **Right** Arm (Spear, `+X`) | Minimal twist | **`-Y` reach FORWARD** / `+Y` pull BACK | `+Z` outward/up, `-Z` tuck in | `Y: [-75°, 0°]`, `Z: [-25°, +10°]` | **`-Y`** (spear drive) |
| `L_Forearm` | **Right** Elbow (Spear) | No-op | **`-Y` bend elbow FORWARD** / `0°` extend | Sideways (avoid!) | `Y: [-85°, -10°]` | **`-Y`** (elbow flexion) |
| `R_UpperArm` | **Left** Arm (Shield, `-X`) | Minimal twist | **`-Y` reach FORWARD** / `+Y` pull BACK | `-Z` outward/up, `+Z` tuck in | `Y: [-60°, 0°]`, `Z: [-10°, +25°]` | **`-Y`** (shield guard) |
| `R_Forearm` | **Left** Elbow (Shield) | No-op | **`-Y` bend elbow FORWARD** / `0°` extend | Sideways (avoid!) | `Y: [-85°, -20°]` | **`-Y`** (guard bend) |

### 2.3 Equipment Attachment Contract (`scripts/player.gd`)

| Equipment | Mesh File | Pure Static? | BoneAttachment3D Parent | Local Mesh Geometry | Godot Rest Basis | Verified World Dir (`F00`) |
|:---|:---|:---|:---|:---|:---|:---|
| **Serpent-Hunter** | `assets/serpent_hunter.glb` | **YES** (no skeleton/skin) | `RightWeaponAttachment` → `L_Weapon` (`+X`) | Tip `Y=-1.764`, Guard `Y=-0.674`, Grip `Y=0.0`, Butt `Y=+0.453` | `Basis.IDENTITY` | `(0.007, 0.016, -0.9998)` (**-Z Forward**) |
| **Crucible Shield** | `assets/crucible_shield.glb` | **YES** (no skeleton/skin) | `LeftWeaponAttachment` → `R_Weapon` (`-X`) | Outer Face `+Z` (`[-0.015, +0.558]`) | `Basis(Vector3(1, 0, 0), -PI / 2.0)` | `(-0.007, 0.016, -0.9998)` (**-Z Forward**) |

### 2.4 Cloth Weight Remapping (Mandatory on Re-Export)
All Crucible Tree armor parts (`BD_M_2115`, `HD_M_2115`, `AM_M_2110`, `LG_M_2110`) remap Havok cloth vertex groups before export:
- `*cloak*`, `*mantle*`, `*cape*` → `Spine2`
- `*skirt*`, `*hip*`, `*waist*` → `Pelvis`
- Any other missing bone group → `Spine1`

---

## 3. Clip-by-Clip Animation Specifications (All 5 NLA Tracks)

### Clip 1: `idle` (`State.IDLE` — Combat Ready Stance)
- **Frames / Duration / Loop:** `F00 – F60` (`2.40s` at 25 FPS) | `LOOP_LINEAR` (`F00 == F60`)
- **Motion Story:** Grounded combat guard facing Rykard. Right arm (`L_UpperArm -22°Y, -12°Z`, `L_Forearm -38°Y`) holds Serpent-Hunter leveled forward; left arm (`R_UpperArm -28°Y, +14°Z`, `R_Forearm -52°Y`) holds Crucible Shield across chest. Smooth sinusoidal breathing cycle (`sin(2πt)`) subtly expands torso (`Spine1 ±1.8°Y`) and floats Pelvis (`Z = -0.012 ± 0.005m`).

| Frame | `t` | Phase | `Pelvis.loc.z` | `Spine1.rot` | `L_UpperArm.rot` | `R_UpperArm.rot` | Legs (`L_Thigh / L_Calf / R_Thigh / R_Calf`) |
|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | Mid-Breath | `-0.012m` | `(0, 0.0, 0)` | `(0, -22.0, -12)` | `(0, -28.0, 14)` | `(0,6,2) / (0,-8,0) / (0,-4,-2) / (0,-3,0)` |
| `F15` | `0.25` | Inhale Peak | `-0.007m` | `(0, +1.8, 0)` | `(0, -20.5, -12)` | `(0, -27.0, 14)` | Constant ready stance |
| `F30` | `0.50` | Mid-Breath | `-0.012m` | `(0, 0.0, 0)` | `(0, -22.0, -12)` | `(0, -28.0, 14)` | Constant ready stance |
| `F45` | `0.75` | Exhale Low | `-0.017m` | `(0, -1.8, 0)` | `(0, -23.5, -12)` | `(0, -29.0, 14)` | Constant ready stance |
| `F60` | `1.00` | Loop Close | `-0.012m` | `(0, 0.0, 0)` | `(0, -22.0, -12)` | `(0, -28.0, 14)` | Identical to `F00` |

---

### Clip 2: `walk` (`State.WALK` — Armored Combat Stride)
- **Frames / Duration / Loop:** `F00 – F30` (`1.20s` at 25 FPS) | `LOOP_LINEAR` (`F00 == F30`) | Engine Speed: `7.0 m/s`
- **Motion Story:** Measured heavy-armor walk. Alternating thigh swing (`±22°Y`), backward knee bend (`-28°Y`) strictly on the forward-swinging leg (`max(0, ±sin)`), double-frequency pelvis drop (`-0.015 - 0.02|sin|`), slight forward lean (`Spine1 +3.5°Y`) with counter-sway (`-2.5°Z * sin`), and restrained counter-swing on weapon/shield arms (`±8°Y`).

```text
F-Curve: L_Thigh.rot_Y (Right Leg) & L_Calf.rot_Y (Knee Bend) across F00..F30
+22° |       * (F07: Max Fwd Stride)
  0° | *           * (F15: Passing)            * (F30: Loop)
-22° |                   * (F22: Max Back)
-28° |       v (F07: L_Calf = -28° backward bend; 0° during back stance)
     +---+---+---+---+---+---+---+---+
     F00 F04 F07 F11 F15 F19 F22 F30
```

| Frame | `t` | Pose | `Pelvis.loc.z` | `Spine1` | `L_Thigh / L_Calf` | `R_Thigh / R_Calf` | `L_UpperArm / R_UpperArm` |
|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | Passing Neutral | `-0.015m` | `(0, 3.5, 0.0)` | `(0, 0, 2) / (0, 0, 0)` | `(0, 0, -2) / (0, 0, 0)` | `(0, -22, -12) / (0, -28, 14)` |
| `F07` | `0.25` | Right Fwd Contact | `-0.035m` | `(0, 3.5, -2.5)` | `(0, +22, 2) / (0, -28, 0)` | `(0, -22, -2) / (0, 0, 0)` | `(0, -14, -12) / (0, -36, 14)` |
| `F15` | `0.50` | Passing Mid | `-0.015m` | `(0, 3.5, 0.0)` | `(0, 0, 2) / (0, 0, 0)` | `(0, 0, -2) / (0, 0, 0)` | `(0, -22, -12) / (0, -28, 14)` |
| `F22` | `0.75` | Left Fwd Contact | `-0.035m` | `(0, 3.5, +2.5)` | `(0, -22, 2) / (0, 0, 0)` | `(0, +22, -2) / (0, -28, 0)` | `(0, -30, -12) / (0, -20, 14)` |
| `F30` | `1.00` | Loop Close | `-0.015m` | `(0, 3.5, 0.0)` | `(0, 0, 2) / (0, 0, 0)` | `(0, 0, -2) / (0, 0, 0)` | Identical to `F00` |

---

### Clip 3: `run` (`State.RUN` — Athletic Combat Sprint)
- **Frames / Duration / Loop:** `F00 – F20` (`0.80s` at 25 FPS) | `LOOP_LINEAR` (`F00 == F20`) | Engine Speed: `11.5 m/s`
- **Motion Story:** Aggressive forward sprint lean (`Spine1 +10°Y`, sway `±3.5°Z`), deep pelvis drive (`-0.035 - 0.04|sin|`), wide strides (`±38°Y`), high backward knee lift (`-52°Y`), tighter elbow tuck (`L_Forearm -45°Y`, `R_Forearm -58°Y`), and strong arm counter-pump (`±16°Y`).

| Frame | `t` | Pose | `Pelvis.loc.z` | `Spine1` | `L_Thigh / L_Calf` | `R_Thigh / R_Calf` | `L_UpperArm / R_UpperArm` |
|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | Mid-Stride | `-0.035m` | `(0, 10, 0.0)` | `(0, 0, 2) / (0, 0, 0)` | `(0, 0, -2) / (0, 0, 0)` | `(0, -22, -12) / (0, -28, 14)` |
| `F05` | `0.25` | Right Drive Apex | `-0.075m` | `(0, 10, -3.5)` | `(0, +38, 2) / (0, -52, 0)` | `(0, -38, -2) / (0, 0, 0)` | `(0, -6, -12) / (0, -44, 14)` |
| `F10` | `0.50` | Mid-Stride | `-0.035m` | `(0, 10, 0.0)` | `(0, 0, 2) / (0, 0, 0)` | `(0, 0, -2) / (0, 0, 0)` | `(0, -22, -12) / (0, -28, 14)` |
| `F15` | `0.75` | Left Drive Apex | `-0.075m` | `(0, 10, +3.5)` | `(0, -38, 2) / (0, 0, 0)` | `(0, +38, -2) / (0, -52, 0)` | `(0, -38, -12) / (0, -12, 14)` |
| `F20` | `1.00` | Loop Close | `-0.035m` | `(0, 10, 0.0)` | `(0, 0, 2) / (0, 0, 0)` | `(0, 0, -2) / (0, 0, 0)` | Identical to `F00` |

---

### Clip 4: `roll` (`State.ROLL` — Evasive Crouch-Tuck Dash)
- **Frames / Duration / Loop:** `F00 – F18` (`0.72s` at 25 FPS; engine state active `dodge_duration = 0.45s`) | `LOOP_NONE` | Speed: `18.0 m/s`
- **Gameplay Hooks:** `_invulnerable = true` for entire `State.ROLL` (`0.00s – 0.45s`), costs `25` stamina, `0.55s` regen delay, transitions smoothly into `IDLE`/`WALK`/`RUN` upon exit.
- **Motion Story:** Smooth sinusoidal crouch-and-tuck (`crouch = sin(πt)`). Pelvis drops `-0.40m` at midpoint (`F09`), spine curls forward `+35°Y`, both thighs tuck `+55°Y` with calves folded `-75°Y`, and both arms pull tight (`UpperArm -45°Y`, `Forearm -80°Y`) so shield and spear stay tucked safely without clipping wildly. *(Deliberately omits 360° Pelvis X-tumbling to prevent cloth/cape inversion.)*

| Frame | `t` | `crouch` | `Pelvis.loc.z` | `Spine1` | `L/R Thigh` | `L/R Calf` | `L_UpperArm / L_Forearm` | `R_UpperArm / R_Forearm` |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | `0.00` | `0.00m` | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0, 0)` | `(0, -22, -12) / (0, -38, 0)` | `(0, -28, 14) / (0, -52, 0)` |
| `F09` | `0.50` | `1.00` | `-0.40m` | `(0, +35, 0)` | `(0, +55, 0)` | `(0, -75, 0)` | `(0, -45, -12) / (0, -80, 0)` | `(0, -45, 14) / (0, -80, 0)` |
| `F18` | `1.00` | `0.00` | `0.00m` | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0, 0)` | `(0, -22, -12) / (0, -38, 0)` | `(0, -28, 14) / (0, -52, 0)` |

---

### Clip 5: `attack` (`State.ATTACK` — Serpent-Hunter Forward Thrust)
- **Frames / Duration / Loop:** `F00 – F18` (`0.72s` at 25 FPS; engine state timer `0.60s`, cooldown `0.65s`) | `LOOP_NONE`
- **Gameplay Hooks:** Costs `20` stamina (`0.65s` regen delay); snaps facing toward Rykard and spawns golden wind-blade (`serpent_beam.gd`, speed `36 m/s`, damage `95`, radius `1.4m`). Roll-cancelable via `trigger_dodge()`.
- **Phases:**
  - **Wind-Up (`F00 – F04`, `t: 0.00–0.22`):** `thrust` pulls back `0 → -0.35` (right arm draws back to `-6.3°Y`, elbow bends to `-46.8°Y`).
  - **Active Thrust (`F04 – F09`, `t: 0.22–0.50`):** `thrust` snaps `-0.35 → +1.0` (right arm drives straight forward to **`-67°Y`**, elbow extends to **`-13°Y`**, torso lunges `+13.5°Y` with `-4°Z` twist, Pelvis drops `-0.04m`, stance steps forward).
  - **Recovery (`F09 – F18`, `t: 0.50–1.00`):** `thrust` eases `+1.0 → 0.0` back to neutral combat stance.

```text
Timing Chart (attack):
F00        F04       F09                       F18
|--•--•----|====|====|---•----•----•-----•-----|
  [Pull]   [THRUST!]        [Slow Recovery]

Side View Silhouette (-Z Right = Toward Boss):
  [F04 Wind-Up]         [F09 Thrust Apex]        [F18 Neutral]
       O                       O                       O
     ==|\                     /|\======> (-Z!)        /|\===> (-Z)
      / \                    /   \                    / \
```

| Frame | `t` | Phase (`thrust`) | `Pelvis.loc.z` | `Spine1` | `L_UpperArm` (Spear) | `L_Forearm` (Spear) | `R_UpperArm` (Shield) | `L_Thigh / L_Calf / R_Thigh` |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | Neutral (`0.00`) | `0.000m` | `(0, 3.5, 0.0)` | `(0, -22.0, -12.0)` | `(0, -38.0, 0)` | `(0, -28.0, 14)` | `(0,6,2) / (0,-8,0) / (0,-4,-2)` |
| `F04` | `0.22` | Wind-Up (`-0.35`) | `+0.014m` | `(0, 0.0, +1.4)` | `(0, -6.3, -14.8)` | `(0, -46.8, 0)` | `(0, -31.5, 14)` | `(0,7.4,2) / (0,-9.2,0) / (0,-5.6,-2)` |
| `F09` | `0.50` | **Thrust Apex (`+1.00`)** | **`-0.040m`** | **`(0, +13.5, -4.0)`** | **`(0, -67.0, -4.0)`** | **`(0, -13.0, 0)`** | `(0, -18.0, 14)` | `(0,12.3,2) / (0,-13.4,0) / (0,-11.2,-2)` |
| `F14` | `0.78` | Recovery (`+0.44`) | `-0.018m` | `(0, +7.9, -1.8)` | `(0, -41.8, -8.5)` | `(0, -27.0, 0)` | `(0, -23.6, 14)` | `(0,8.8,2) / (0,-10.4,0) / (0,-7.2,-2)` |
| `F18` | `1.00` | Neutral (`0.00`) | `0.000m` | `(0, 3.5, 0.0)` | `(0, -22.0, -12.0)` | `(0, -38.0, 0)` | `(0, -28.0, 14)` | `(0,6,2) / (0,-8,0) / (0,-4,-2)` |

---

## 4. Machine-Readable Summary Block (JSON)

```json
{
  "asset": "res://assets/crucible_knight.glb",
  "rig": "c0000_Armature",
  "x_mirrored": true,
  "authoring_fps": 25,
  "equipment": {
    "spear": { "mesh": "res://assets/serpent_hunter.glb", "bone": "L_Weapon", "basis": "IDENTITY", "local_tip": [0, -1.764, 0], "local_butt": [0, 0.453, 0] },
    "shield": { "mesh": "res://assets/crucible_shield.glb", "bone": "R_Weapon", "basis_euler_deg": [-90, 0, 0], "local_face": [0, 0, 1] }
  },
  "clips": {
    "idle": { "frames": [0, 60], "duration_s": 2.40, "loop": true },
    "walk": { "frames": [0, 30], "duration_s": 1.20, "loop": true },
    "run": { "frames": [0, 20], "duration_s": 0.80, "loop": true },
    "roll": { "frames": [0, 18], "duration_s": 0.72, "loop": false, "state_timer_s": 0.45 },
    "attack": { "frames": [0, 18], "duration_s": 0.72, "loop": false, "state_timer_s": 0.60 }
  }
}
```

---

## 5. Automated Kinematic Verification Gate (Run After Any Edit)

1. **Spear Forward Check (`F00` & `attack` `F09`):** `(world_tip - world_butt).normalized().z < -0.75` and `L_Weapon.global_position.x > 0` (right hand).
2. **Shield Forward Check (`F00`):** `shield_face_world_dir.z < -0.75` and `R_Weapon.global_position.x < 0` (left hand).
3. **Walk/Run Stride Axis Check (`walk` `F07`, `run` `F05`):** `abs(L_Foot.z - rest.z) > 0.20` AND `abs(L_Foot.x - rest.x) < 0.08` (no crab-walk on X!).
4. **Attack Reach Check (`attack` `F09` vs `F00`):** `L_Hand(F09).z < L_Hand(F00).z - 0.15` (hand thrusts forward toward `-Z`, not backward).
5. **Static Equipment Check:** `SerpentHunter` and `CrucibleShield` have `skeleton == NodePath("")` and `skin == null`.
6. **Zero Stray Nodes Check:** `CrucibleKnight` children are strictly `c0000_Armature` (`Skeleton3D` + 29 armor meshes) and `AnimationPlayer`.
7. **StateMachine Simulation:** `IDLE (0) → WALK (1) → RUN (2) → ROLL (3, invuln=true) → IDLE (0) → ATTACK (4) → IDLE (0)` passes under `await physics_frame`.
