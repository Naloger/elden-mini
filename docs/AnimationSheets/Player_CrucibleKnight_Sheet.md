# Player Animation Sheet — Crucible Tree Knight (`crucible_knight.glb`)

> **STATUS:** Empirically Verified in Godot 4.7.2 & Blender 5.2 (`dev` branch, `scripts/player.gd` + `assets/crucible_knight.glb`)
> **FOR AI AGENTS:** Read Section 1 & Section 2 in full before touching `crucible_knight.glb`, `serpent_hunter.glb`, `crucible_shield.glb`, or `scripts/player.gd`. Every sign below was measured directly via Godot `Skeleton3D.get_bone_global_pose()` in `dev` — **NEVER invert these signs based on generic humanoid assumptions!**

---

## 1. Metadata & Engine Integration Card

| Field | Value |
|:---|:---|
| **Character Asset** | `res://assets/crucible_knight.glb` (29 bound Crucible Tree armor meshes, 0 stray empties/icospheres) |
| **Skeleton / Armature** | `c0000_Armature` → `Skeleton3D` (150 FromSoftware `c0000` bones; rest pose sourced from `assets/anims/player/a000_000000.glb`) |
| **Controller Script** | `res://scripts/player.gd` (`CharacterBody3D`, explicit `enum State { IDLE, WALK, RUN, ROLL, ATTACK }`) |
| **Exported NLA Tracks** | `idle` (`2.00s`), `walk` (`1.00s`), `run` (`0.67s`), `roll` (`0.50s`), `attack` (`0.60s`) |
| **Authoring FPS (Blender)** | **`30 FPS`** (`bpy.context.scene.render.fps = 30`) |
| **Root Motion Mode** | **In-Place** (`CharacterBody3D.velocity` moves capsule; `Master` stays locked at `(0,0,0)`; `RootPos` drives vertical bob & roll tuck for BOTH torso & legs) |
| **Crossfade Blend** | `0.12s` (`ap.play(cname, 0.12)` in `_play_player_anim()`) |
| **Facing Math (`player.gd`)** | `visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), rate * delta)` — character faces **`-Z`**; `trigger_dodge()` snaps facing to `_dodge_dir` |
| **Walk vs. Run Trigger** | Keyboard: `WASD` = `WALK` (`7.5 m/s`), `Shift + WASD` = `RUN` (`11.5 m/s`); Touch joystick: `> 0.72` magnitude = `RUN` |
| **Rotation Mode** | `QUATERNION` (baked from `XYZ` Euler in Blender; all quaternions unit-normalized `|q| = 1.0`) |

### StateMachine ↔ Animation Mapping (`scripts/player.gd`)

```mermaid
stateDiagram-v2
    [*] --> IDLE : _ready() -> play("idle")
    IDLE --> WALK : move_dir > 0.05 (7.5 m/s)
    IDLE --> RUN : Shift or touch > 0.72 (11.5 m/s)
    WALK --> RUN : Shift or touch > 0.72
    RUN --> WALK : Shift released / touch <= 0.72
    WALK --> IDLE : move_dir <= 0.05
    RUN --> IDLE : move_dir <= 0.05

    IDLE --> ROLL : trigger_dodge() [25 stam, snaps to _dodge_dir]
    WALK --> ROLL : trigger_dodge()
    RUN --> ROLL : trigger_dodge()
    ATTACK --> ROLL : trigger_dodge() [roll-cancel!]
    ROLL --> IDLE : _state_timer (0.45s) <= 0 & no input
    ROLL --> WALK : _state_timer <= 0 & walk input
    ROLL --> RUN : _state_timer <= 0 & sprint input

    IDLE --> ATTACK : trigger_attack() [20 stam, cd 0.65s, beam @ 0.16s]
    WALK --> ATTACK : trigger_attack()
    RUN --> ATTACK : trigger_attack()
    ATTACK --> IDLE : _state_timer (0.60s) <= 0 & no input
    ATTACK --> WALK : _state_timer <= 0 & walk input
    ATTACK --> RUN : _state_timer <= 0 & sprint input
```

---

## 2. World & Rig Coordinate Contract (`c0000_Armature`)

### 2.1 Critical Hierarchy & X-Mirroring Rules

1. **Split Torso/Legs Parent (`RootPos` vs `Pelvis`):**
   ```text
   Master
     └── RootPos               <-- TRUE FULL-BODY ROOT (moves BOTH torso AND legs!)
           ├── Pelvis          <-- ONLY legs (L_Thigh, R_Thigh, L_Hip, R_Hip)
           └── RootRotY -> RootRotXZ -> Spine -> Spine1 -> Spine2 -> Head & Arms
   ```
   **NEVER animate `Pelvis.location` for vertical bounce/crouch** — that detaches the hips from the torso! Always animate **`RootPos.location` `(0, -drop, 0)`**!
2. **X-Mirrored Limb Bone Names:**
   - **`L_*` bones (`L_UpperArm`, `L_Forearm`, `L_Hand`, `L_Weapon`, `L_Thigh`, `L_Calf`)** sit at **`+X` (Physical RIGHT side)** → holds **Serpent-Hunter Spear**!
   - **`R_*` bones (`R_UpperArm`, `R_Forearm`, `R_Hand`, `R_Weapon`, `R_Thigh`, `R_Calf`)** sit at **`-X` (Physical LEFT side)** → holds **Crucible Hornshield**!

```text
TOP-DOWN VIEW (Godot World Space; Camera at +Z looking toward Rykard at -Z)
                      -Z (FORWARD / Toward Rykard)
                                  ^
            [CrucibleShield]      |      ^  [SerpentHunter Tip -> (0, +0.18, -0.98)]
            face = (-0.22,0,-0.97)|      |
        (-X) R_Weapon ------------+------------ L_Weapon (+X)
             Physical LEFT        |      Physical RIGHT
                                  v
                      +Z (BACK / Toward Camera)
```

### 2.2 Empirically Verified Per-Bone Signed Local Axis Dictionary (Blender = Godot Local)

Every sign below was measured directly in Godot (`-Z = Forward`, `+Y = Up`, `+X = Right`):

| Bone Name | Physical Part | Local `+X` Effect | Local `+Y` Effect | Local `+Z` Effect | Safe Range | Primary Action |
|:---|:---|:---|:---|:---|:---|:---|
| `RootPos` (Loc) | Full-Body CoM | `-Z` forward | **`+Y` UP / `-Y` DOWN (crouch/bob)** | `+X` right | `Y: [-0.40m, 0.00m]` | Loc **`-Y`** (crouch/bounce) |
| `RootPos` (Rot) | Full-Body Pitch | **`+X` pitch BACK / `-X` pitch FORWARD** | Minimal | `-X` roll | `X: [-35°, 0°]` | Rot **`-X`** (roll dive) |
| `Spine1` | Upper Torso | Minimal | **`+Y` lean BACK / `-Y` lean FORWARD** | `+Z` tilt right | `Y: [-30°, 0°]` | **`-Y`** (forward lean) |
| `L_Thigh` | **Right** Thigh (`+X`) | Avoid | **`+Y` swing BACK / `-Y` swing FORWARD** | `+Z` cross inward | `Y: [-55°, +45°]` | **`-Y`** fwd / **`+Y`** back |
| `R_Thigh` | **Left** Thigh (`-X`) | Avoid | **`+Y` swing BACK / `-Y` swing FORWARD** | `+Z` splay outward | `Y: [-55°, +45°]` | **`-Y`** fwd / **`+Y`** back |
| `L_Calf` | **Right** Knee (`+X`) | No-op | **`+Y` bend knee BACKWARD** *(NEVER `-Y`!)* | Sideways (avoid!) | `Y: [0°, +90°]` | **`+Y` ONLY** |
| `R_Calf` | **Left** Knee (`-X`) | No-op | **`+Y` bend knee BACKWARD** *(NEVER `-Y`!)* | Sideways (avoid!) | `Y: [0°, +90°]` | **`+Y` ONLY** |
| `L_UpperArm` | **Right** Arm (Spear, `+X`) | Minimal | **`+Y` reach FORWARD** / `-Y` pull back | `+Z` raise up/out / **`-Z` lower to side** | `Y: [0°, +70°]`, `Z: [-30°, 0°]` | **`+Y`** reach, **`-Z`** tuck |
| `L_Forearm` | **Right** Elbow (Spear) | No-op | **`+Y` bend elbow FORWARD** / `0°` extend | Sideways (avoid!) | `Y: [0°, +90°]` | **`+Y`** flexion |
| `R_UpperArm` | **Left** Arm (Shield, `-X`) | Minimal | **`+Y` reach FORWARD** / `-Y` pull back | **`+Z` tuck to chest** / `-Z` raise out | `Y: [0°, +60°]`, `Z: [0°, +30°]` | **`+Y`** reach, **`+Z`** guard |
| `R_Forearm` | **Left** Elbow (Shield) | No-op | **`+Y` bend elbow FORWARD** / `0°` extend | Sideways (avoid!) | `Y: [0°, +90°]` | **`+Y`** guard bend |

### 2.3 Equipment Attachment Contract (`scripts/player.gd`)

| Equipment | Mesh File | Pure Static? | BoneAttachment3D Parent | Godot Rest Basis (Combat-Guard Aligned) | Verified World Dir (`idle F00`) |
|:---|:---|:---|:---|:---|:---|
| **Serpent-Hunter** | `assets/serpent_hunter.glb` | **YES** (no skeleton/skin) | `RightWeaponAttachment` → `L_Weapon` (`+X`) | `Basis(Vector3(0.156938, 0.338365, -0.927836), Vector3(-0.584929, 0.788821, 0.188731), Vector3(0.795757, 0.513099, 0.321715))` | Tip `(0.00, +0.18, -0.98)` (**-Z Forward, slightly up**) |
| **Crucible Shield** | `assets/crucible_shield.glb` | **YES** (no skeleton/skin) | `LeftWeaponAttachment` → `R_Weapon` (`-X`) | `Basis(Vector3(-0.186361, -0.467113, -0.864335), Vector3(-0.472736, 0.813845, -0.337900), Vector3(0.861272, 0.345631, -0.372490))` | Face `(-0.22, +0.05, -0.97)`, Up `(0.01, +0.999, +0.05)` |

### 2.4 Cloth Weight Remapping (Mandatory on Re-Export)
All Crucible Tree armor parts (`BD_M_2115`, `HD_M_2115`, `AM_M_2110`, `LG_M_2110`) remap Havok cloth vertex groups before export:
- `*cloak*`, `*mantle*`, `*cape*` → `Spine2`
- `*skirt*`, `*hip*`, `*waist*` → `Pelvis`
- Any other missing bone group → `Spine1`

---

## 3. Clip-by-Clip Animation Specifications (All 5 NLA Tracks, 30 FPS)

### Clip 1: `idle` (`State.IDLE` — Combat Ready Guard)
- **Frames / Duration / Loop:** `F00 – F60` (`2.00s` at 30 FPS) | `LOOP_LINEAR` (`F00 == F60`)
- **Motion Story:** Grounded combat guard facing Rykard. Right arm (`L_UpperArm +18°Y, -25°Z`, `L_Forearm +32°Y`) holds Serpent-Hunter in front of right waist (`Z ≈ -0.24m`) aimed straight forward; left arm (`R_UpperArm +22°Y, +25°Z`, `R_Forearm +48°Y`) holds Crucible Shield upright across chest (`Z ≈ -0.29m`). Subtle breathing (`breathe = sin(2πt)`) floats `RootPos.y = -0.015 + 0.008*breathe` and `Spine1.y = -3.0 - 1.5*breathe`.

| Frame | `t` | Phase | `RootPos.loc.y` | `Spine1.rot` | `L_UpperArm / L_Forearm` | `R_UpperArm / R_Forearm` | Legs (`L_Thigh / L_Calf / R_Thigh / R_Calf`) |
|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | Mid-Breath | `-0.015m` | `(0, -3.0, 0)` | `(0, +18.0, -25) / (0, +32, 0)` | `(0, +22.0, +25) / (0, +48, 0)` | `(0,-8,0) / (0,+12,0) / (0,+6,0) / (0,+6,0)` |
| `F15` | `0.25` | Inhale Peak | `-0.007m` | `(0, -4.5, 0)` | `(0, +19.5, -25) / (0, +32, 0)` | `(0, +23.0, +25) / (0, +48, 0)` | Constant ready stance |
| `F30` | `0.50` | Mid-Breath | `-0.015m` | `(0, -3.0, 0)` | `(0, +18.0, -25) / (0, +32, 0)` | `(0, +22.0, +25) / (0, +48, 0)` | Constant ready stance |
| `F45` | `0.75` | Exhale Low | `-0.023m` | `(0, -1.5, 0)` | `(0, +16.5, -25) / (0, +32, 0)` | `(0, +21.0, +25) / (0, +48, 0)` | Constant ready stance |
| `F60` | `1.00` | Loop Close | `-0.015m` | `(0, -3.0, 0)` | Identical to `F00` | Identical to `F00` | Identical to `F00` |

---

### Clip 2: `walk` (`State.WALK` — Textbook Contact/Passing Armored Stride)
- **Frames / Duration / Loop:** `F00 – F30` (`1.00s` at 30 FPS) | `LOOP_LINEAR` (`F00 == F30`) | Engine Speed: `7.5 m/s`
- **Motion Story:** Authentic Richard Williams gait (`s = sin(2πt)`, `c = cos(2πt)`): thigh swings forward (`-26°Y * s`), while knee bends backward (`+8° + 36° * max(0, ±c)`) during the **Passing** swing phase to clear the ground and **extends** cleanly to `+8°` for **Heel-Strike Contact** (`FootZ < -0.15m`)! Double-frequency bounce on `RootPos.y = -0.02 - 0.025|s|`, slight forward lean `Spine1 = -5°Y`, and counter-swinging combat arms (`L_UpperArm = 18 - 7s`, `R_UpperArm = 22 + 6s`).

| Frame | `t` | Gait Phase | `RootPos.loc.y` | `L_Thigh / L_Calf` (Right Leg) | `R_Thigh / R_Calf` (Left Leg) | `L_UpperArm / R_UpperArm` |
|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | **Passing R** (`c=+1`) | `-0.020m` | `(0, 0, 0) / (0, +44, 0)` *(knee bent back)* | `(0, 0, 0) / (0, +8, 0)` *(support)* | `(0, +18, -25) / (0, +22, +25)` |
| `F07.5` | `0.25` | **Contact R** (`s=+1`) | `-0.045m` | `(0, -26, 0) / (0, +8, 0)` *(heel fwd)* | `(0, +26, 0) / (0, +8, 0)` *(push back)* | `(0, +11, -25) / (0, +28, +25)` |
| `F15` | `0.50` | **Passing L** (`c=-1`) | `-0.020m` | `(0, 0, 0) / (0, +8, 0)` *(support)* | `(0, 0, 0) / (0, +44, 0)` *(knee bent back)* | `(0, +18, -25) / (0, +22, +25)` |
| `F22.5` | `0.75` | **Contact L** (`s=-1`) | `-0.045m` | `(0, +26, 0) / (0, +8, 0)` *(push back)* | `(0, -26, 0) / (0, +8, 0)` *(heel fwd)* | `(0, +25, -25) / (0, +16, +25)` |
| `F30` | `1.00` | Loop Close | `-0.020m` | Identical to `F00` | Identical to `F00` | Identical to `F00` |

---

### Clip 3: `run` (`State.RUN` — Athletic Combat Sprint)
- **Frames / Duration / Loop:** `F00 – F20` (`0.67s` at 30 FPS) | `LOOP_LINEAR` (`F00 == F20`) | Engine Speed: `11.5 m/s`
- **Motion Story:** Strong forward sprint lean (`Spine1 -14°Y`), deep `RootPos.y = -0.045 - 0.04|s|` drive, wide `±40°Y` thigh sweep, high `+70°Y` passing knee lift (`12 + 58*max(0, ±c)`), tighter elbows (`L_Forearm +42°Y`, `R_Forearm +56°Y`), and vigorous `±14°Y` arm drive.

---

### Clip 4: `roll` (`State.ROLL` — Forward Combat Dash-Tuck)
- **Frames / Duration / Loop:** `F00 – F15` (`0.50s` at 30 FPS; engine `dodge_duration = 0.45s`) | `LOOP_NONE` | Speed: `18.0 m/s`
- **Gameplay Hooks:** `_invulnerable = true`, `25` stamina, snaps `visual.rotation.y` toward `_dodge_dir` on entry.
- **Motion Story:** Smooth sinusoidal forward dive-tuck (`crouch = sin(πt)`). Entire body drops `-0.38m` (`RootPos.y`) and pitches `-32°X` forward (`RootPos.rot.x`), torso curls `-28°Y` forward (`Spine1`), knees tuck forward (`Thigh -52°Y`) with heels folded tightly behind thighs (`Calf +82°Y`), and arms shield the chest (`UpperArm +46°/+54°Y`, `Forearm +77°/+86°Y`).

---

### Clip 5: `attack` (`State.ATTACK` — Serpent-Hunter Forward Thrust)
- **Frames / Duration / Loop:** `F00 – F18` (`0.60s` at 30 FPS; engine timer `0.60s`, cooldown `0.65s`) | `LOOP_NONE`
- **Gameplay Hooks:** `20` stamina; faces boss; releases golden `serpent_beam.gd` at **`t = 0.16s` (~F05)** synced to thrust extension. Roll-cancelable.
- **Phases:**
  - **Wind-Up (`F00 – F04`, `t: 0.00–0.22`):** `thrust = 0 → -0.40` (draws right arm back from `+18°` to `+0.4°Y`, cocks elbow to `+37.6°Y`).
  - **Active Thrust (`F04 – F09`, `t: 0.22–0.50`):** `thrust = -0.40 → +1.00` (drives right arm **STRAIGHT FORWARD** to **`+62°Y`**, extends elbow to **`+6°Y`**, lunges torso **`-16°Y`** forward, drops `RootPos.y` `-0.065m`, steps right leg forward `-26°Y` / `+30°Y` knee).
  - **Recovery (`F09 – F18`, `t: 0.50–1.00`):** Smoothly returns `1.0 → 0.0` to combat guard.

```text
F-Curve: L_UpperArm.rot_Y (MORE POSITIVE = FURTHER FORWARD!)
+65° |              *-----------* (F09: Thrust Apex = +62°)
+40° |             /             \
+20° | *          /               `..* (F18: Neutral = +18°)
  0° |  `..*....' (F04: Wind-up pull-back = +0.4°)
     +----+----+----+----+----+----+
     F00  F04  F07  F09  F14  F18
```

---

## 4. Automated Kinematic Verification Gate (Run After Any Edit)

1. **Idle Arms & Equipment Check (`idle @ 0.0s`):** `L_Hand.z < Pelvis.z - 0.15`, `R_Hand.z < Pelvis.z - 0.15`, `spear_dir.z < -0.90` & `spear_dir.y > 0.0`, `shield_face.z < -0.90` & `shield_up.y > 0.85`.
2. **Walk Gait Biomechanics (`walk @ 0.0s` & `0.25s`):** Passing knee bends backward (`L_Foot.z > L_Knee.z + 0.15`); Heel Strike reaches forward (`L_Foot.z < Pelvis.z - 0.15`) while opposite leg pushes back (`R_Foot.z > Pelvis.z + 0.15`).
3. **Roll Tuck Check (`roll @ 0.25s`):** `Pelvis.y < 0.70`, `Head.z < Pelvis.z - 0.15`, `L_Knee.z < Pelvis.z - 0.15`, `L_Foot.z > L_Knee.z`.
4. **Attack Thrust Check (`attack @ 0.30s` vs `0.0s`):** `L_Hand.z` advances forward (`-Z`) by **`>= 0.20m`**.
5. **Gameplay & Combat Check:** Low joystick → `WALK`, high joystick / Shift → `RUN`, sideways `ROLL` faces dodge vector (`dot > 0.85`), `ATTACK` spawns beam at `0.16s` and reduces Rykard HP.
