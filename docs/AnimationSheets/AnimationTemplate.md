# 3D Animation Handoff & Specification Sheet Template (`AnimationTemplate.md`)

> **CRITICAL RULE FOR AI AGENTS (READ BEFORE EDITING ANY ANIMATION):**
> Never guess bone axes, sign directions, or rest poses from generic humanoid assumptions.
> Before creating, editing, or baking ANY animation in Blender or Godot, you MUST fill out (or read the existing) Animation Sheet based on this template, obey the **Coordinate & Signed Axis Contract** in Section 2, and pass every **Kinematic Verification Assertion** in Section 7.
>
> *Why this template exists:* Traditional 3D animators share motion via **Exposure Sheets (X-Sheets)**, **Dope Sheets**, **Pose-to-Pose Breakdowns**, **Timing Charts**, and **F-Curves**. Because text-based AI models cannot visually inspect a 3D viewport, this template translates all five animator artifacts into unambiguous text, signed axis tables, ASCII coordinate/curve diagrams, machine-readable keyframe blocks, and automated geometric assertions.

---

## 1. Metadata & Engine Integration Card

Fill every field. Do not leave defaults unverified.

| Field | Value | Notes / Examples |
|:---|:---|:---|
| **Animation Name (NLA / Track)** | `<snake_case_name>` | e.g., `idle`, `walk`, `run`, `roll`, `attack`, `p2_takers_flames` |
| **Target Character / Rig** | `<model.glb>` / `<ArmatureName>` | e.g., `assets/crucible_knight.glb` / `c0000_Armature` |
| **StateMachine State** | `<Enum.State>` | e.g., `Player.State.ATTACK` (`scripts/player.gd`) |
| **Category** | `[Locomotion \| Combat \| Dodge \| Reaction \| BossPhase]` | Determines whether Contact/Down/Passing/Up or Anticipation/Active/Recovery applies |
| **Frame Rate (Authoring)** | `<30 \| 24 \| 60> FPS` | Standardize before writing frame numbers (Blender default in EldenMini: `30 FPS`) |
| **Frame Range & Duration** | `F00 – F<N>` (`<X.XX>s`) | e.g., `F00 – F18` (`0.60s` at 30 FPS) |
| **Loop Mode** | `[LOOP_LINEAR \| LOOP_NONE]` | If `LOOP_LINEAR`, **Frame 0 MUST equal Frame N** identically |
| **Root Motion Mode** | `[In-Place (Code Driven) \| Root Motion]` | EldenMini player = `In-Place` (`CharacterBody3D.velocity` moves capsule; `Master`/`Root` stays locked at `0,0,0`) |
| **Blend-In / Blend-Out** | `<0.12s> / <0.12s>` | Godot `AnimationPlayer.play(name, custom_blend)` |
| **Rotation Mode & Order** | `QUATERNION` (authored from `XYZ` Euler) | Always export normalized unit quaternions (`|q| == 1.0 ± 0.001`) |
| **Interrupt / Cancel Rules** | `<frames or states allowed>` | e.g., `Roll-cancelable after F14; locked during F00–F13` |

---

## 2. World & Rig Coordinate Contract (Anti-Hallucination Guardrail)

> **STOP AND VERIFY THIS SECTION FIRST.** Most AI animation bugs happen because the model assumes the wrong Forward/Up axis or swaps Left/Right bone names.

### 2.1 Engine vs. Authoring Coordinate Space Map

```text
          GODOT 4 (Runtime World Space)                   BLENDER 5.2 (Authoring Space)
                     +Y (UP)                                         +Z (UP)
                        |                                               |
                        |   -Z (FORWARD / Toward Boss)                  |   -Y (FORWARD / Toward Boss)
                        |  /                                            |  /
                        | /                                             | /
    -X (LEFT) ----------+---------- +X (RIGHT)      -X (LEFT) ----------+---------- +X (RIGHT)
                       /|                                              /|
                      / |                                             / |
        +Z (BACK) ---'  |                               +Y (BACK) ---'  |
                     -Y (DOWN)                                       -Z (DOWN)
```

| Direction | Godot World Vector | Blender World Vector | Visual Check (Camera Behind Player Looking at Boss) |
|:---|:---|:---|:---|
| **Forward (Facing Boss)** | `(0, 0, -1)` (`-Z`) | `(0, -1, 0)` (`-Y`) | Away from camera, toward Rykard |
| **Backward (Toward Camera)** | `(0, 0, +1)` (`+Z`) | `(0, +1, 0)` (`+Y`) | Toward camera |
| **Character's Physical Right** | `(+1, 0, 0)` (`+X`) | `(+1, 0, 0)` (`+X`) | Right side of screen (Spear side) |
| **Character's Physical Left** | `(-1, 0, 0)` (`-X`) | `(-1, 0, 0)` (`-X`) | Left side of screen (Shield side) |
| **Up (Sky)** | `(0, +1, 0)` (`+Y`) | `(0, 0, +1)` (`+Z`) | Top of screen |
| **Down (Floor)** | `(0, -1, 0)` (`-Y`) | `(0, 0, -1)` (`-Z`) | Ground plane (`y = 0`) |

### 2.2 Left/Right Bone-Name Mirroring Warning

> **WARNING (Project-Specific Mirror Check):**
> State explicitly whether bone names match anatomical sides or are mirrored!
> - *EldenMini `c0000_Armature` example:* **X-MIRRORED!**
>   - `L_*` bones (`L_UpperArm`, `L_Forearm`, `L_Hand`, `L_Weapon`, `L_Thigh`) sit at **`+X` (Physical RIGHT side — Spear / Weapon side)**.
>   - `R_*` bones (`R_UpperArm`, `R_Forearm`, `R_Hand`, `R_Weapon`, `R_Thigh`) sit at **`-X` (Physical LEFT side — Shield side)**.
> - *Fill for this rig:* `[ ] Standard (L = -X, R = +X)` / `[ ] X-Mirrored (L = +X, R = -X)`

### 2.3 Per-Bone Signed Local Axis Dictionary

Every animated bone MUST have its empirical `+` / `-` world-space effect documented before writing keyframes. **(Never rotate an axis marked `FORBIDDEN / SIDEWAYS` for forward flexion!)**

| Bone Name | Physical Limb / Part | Local `+X` Effect | Local `+Y` Effect | Local `+Z` Effect | Safe Range (Deg) | Primary Action Axis |
|:---|:---|:---|:---|:---|:---|:---|
| `Pelvis` (Loc) | Center of Mass | `±X` lateral shift | `±Y` back/forward | **`-Z` crouch / drop down** (Blender) | `Z: [-0.45m, +0.05m]` | Loc `Z` (vertical bob) |
| `Spine1` | Upper Torso | Roll/tilt | **`+Y` lean FORWARD** / `-Y` lean back | **`±Z` torso yaw/twist** | `Y: [-10°, +40°]`, `Z: [-25°, +25°]` | **`Y`** (lean), `Z` (twist) |
| `L_Thigh` | `<Left or Right>` Thigh | Minimal / avoid | **`+Y` swing FORWARD** / `-Y` swing BACK | `+Z` adduction/splay | `Y: [-45°, +70°]` | **`Y`** (stride) |
| `R_Thigh` | `<Left or Right>` Thigh | Minimal / avoid | **`+Y` swing FORWARD** / `-Y` swing BACK | `-Z` adduction/splay | `Y: [-45°, +70°]` | **`Y`** (stride) |
| `L_Calf` | `<Left or Right>` Knee/Shin | No-op / avoid | **`-Y` bend knee BACKWARD** *(never `+Y`!)* | Sideways snap (avoid) | `Y: [-95°, 0°]` | **`-Y` ONLY** |
| `R_Calf` | `<Left or Right>` Knee/Shin | No-op / avoid | **`-Y` bend knee BACKWARD** *(never `+Y`!)* | Sideways snap (avoid) | `Y: [-95°, 0°]` | **`-Y` ONLY** |
| `L_UpperArm` | `<Right (c0000)>` Upper Arm | Minimal twist | **`-Y` reach FORWARD** / `+Y` pull BACK | `+Z` raise outward / `-Z` tuck inward | `Y: [-90°, +45°]`, `Z: [-45°, +45°]` | **`-Y`** (forward) |
| `L_Forearm` | `<Right (c0000)>` Elbow | Minimal | **`-Y` bend elbow FORWARD** / `0°` extend | Sideways (avoid) | `Y: [-110°, 0°]` | **`-Y`** (flexion) |
| `R_UpperArm` | `<Left (c0000)>` Upper Arm | Minimal twist | **`-Y` reach FORWARD** / `+Y` pull BACK | `-Z` raise outward / `+Z` tuck inward | `Y: [-90°, +45°]`, `Z: [-45°, +45°]` | **`-Y`** (forward) |
| `R_Forearm` | `<Left (c0000)>` Elbow | Minimal | **`-Y` bend elbow FORWARD** / `0°` extend | Sideways (avoid) | `Y: [-110°, 0°]` | **`-Y`** (flexion) |

*(Replace or extend rows for non-humanoid rigs such as Rykard `c4710`: `Body2_04..01`, `Body1_04..01`, `Head21`, `Jaw21`, `R UpperArmSub`, `Ctrl_R_Sword1`.)*

### 2.4 Attached Equipment / Weapon Vector Contract

| Prop / Weapon | Attached Bone | Local Mesh Axis (Tip / Face) | Godot `BoneAttachment3D` Basis | Expected World Direction at Rest (`F00`) |
|:---|:---|:---|:---|:---|
| `<Weapon Name>` | `<BoneName>` | Tip = `(0, -1, 0)`, Butt = `(0, +1, 0)` | `Basis.IDENTITY` | Forward `(0, 0, -1)` ±15° |
| `<Shield Name>` | `<BoneName>` | Front Face = `(0, 0, +1)` | `Basis(Vector3.RIGHT, -PI/2)` | Forward `(0, 0, -1)` ±20° |

---

## 3. High-Level Motion Story & Phase Flow

Describe the physical intent in 3–5 concrete sentences (NO vague words like "cool" or "dynamic"):
1. **Line of Action & Weight:** Where is the center of mass (hips/pelvis) at start, apex, and end? Which foot bears weight?
2. **Primary Limb Trajectory:** Exact 3D path of the main driving limb/weapon (e.g., *"Right hand pulls spear back +0.15m along +Z, then thrusts straight forward -0.55m along -Z at chest height, elbow extending from -38° to -13°"*).
3. **Counter-Balance / Off-Hand:** What does the opposite limb/shield/torso do to keep believable balance?
4. **Secondary Motion & Silhouette:** How do spine, head, and cloth (cape/skirt bound to `Spine2`/`Pelvis`) follow through, and is the silhouette readable from the 3rd-person boss camera behind the player?

### Phase Flow Diagram (Mermaid)

```mermaid
flowchart LR
    Start["F00: Neutral / Stance"] --> P1["F00-F04: Anticipation / Wind-Up<br/>(Pull back, store weight)"]
    P1 --> P2["F04-F09: Active Strike / Apex<br/>(Fast snap, Hitbox / Beam ON)"]
    P2 --> P3["F09-F14: Follow-Through<br/>(Decelerate, weight settle)"]
    P3 --> End["F14-F18: Recovery<br/>(Return to Neutral / Cancelable)"]
```

*(For locomotion loops, use: `Contact L -> Down L -> Passing L -> Up L -> Contact R -> Down R -> Passing R -> Up R -> Contact L`.)*

---

## 4. Exposure Sheet / Dope Sheet (Frame Data & Gameplay Sync)

Maps animator frame numbers to engine seconds, normalized `t`, phase labels, and exact gameplay hooks.

| Phase / Key Pose | Frame (`30fps`) | Time (`s`) | Normalized (`t`) | Spacing / Easing | Gameplay / Engine Hook (Notifies) |
|:---|:---|:---|:---|:---|:---|
| **Start / Neutral** | `F00` | `0.00s` | `0.00` | — | Enter state, lock locomotion (if action) |
| **Anticipation / Wind-Up** | `F00 – F04` | `0.00s – 0.13s` | `0.00 – 0.22` | Ease-Out (Slow-In to apex) | Play wind-up SFX; non-interruptible |
| **Strike / Active Window** | **`F04 – F09`** | **`0.13s – 0.30s`** | **`0.22 – 0.50`** | **Linear / Fast Snap** | **Hitbox / Projectile Spawn (`_spawn_serpent_beam`)** |
| **Follow-Through** | `F09 – F14` | `0.30s – 0.47s` | `0.50 – 0.78` | Ease-Out (Slow-Out) | Hitbox OFF; secondary settle |
| **Recovery / Return** | `F14 – F18` | `0.47s – 0.60s` | `0.78 – 1.00` | Smooth settle | Dodge/Combo cancel window open; exit to `IDLE`/`WALK` |

---

## 5. Visual Timing Chart, F-Curve Plot & Silhouette Projections

> **Why ASCII charts matter for AI:** Numbers alone hide sudden sign flips or flat curves. Plotting the primary driving channels makes errors immediately visible in plain text.

### 5.1 Animator's Timing & Spacing Chart

```text
F00           F04      F09                   F14          F18
|---•--•-•----|====|====|----•---•----•-------|---•--•--•--|
   [Slow-In]   [FAST]         [Slow-Out]        [Settle]
   Wind-Up     Thrust        Deceleration       Neutral
```

### 5.2 Primary Channel F-Curve Plot (ASCII Graph)

Plot the 1–3 most critical bone angles or Pelvis height across the timeline (`F00` → `F<N>`):

```text
Channel: L_UpperArm.rot_Y (Right Arm Forward Reach; MORE NEGATIVE = FURTHER FORWARD)
  0° |
-10° |  ..*..  (F04: Wind-up pull-back = -6°)
-20° | *     \                             ..* (F18: Neutral = -22°)
-30° |        \                         ..*
-40° |         \                     ..*
-50° |          \                 ..*
-60° |           \             ..*
-70° |            *-----------* (F09: Thrust Apex = -67°)
     +----+----+----+----+----+----+----+----+
     F00  F02  F04  F06  F09  F11  F14  F16  F18
```

### 5.3 Orthographic Key Pose Silhouettes (Side View & Top-Down View)

Always draw **Side View (`+Z` Back ← → `-Z` Forward)** AND **Top-Down View (`-X` Left ← → `+X` Right)** with the weapon/shield direction explicitly marked!

```text
SIDE VIEW (Looking from +X toward -X; LEFT = Back/+Z, RIGHT = Forward/-Z)

  [F04: WIND-UP]              [F09: THRUST APEX]             [F18: NEUTRAL]
        O                            O                              O
       /|\  <-- spear back          /|\====> (TIP -Z!)             /|\==> (TIP -Z)
       / \                         /  \                            / \
   (+Z)   (-Z)                 (+Z)    (-Z)                    (+Z)   (-Z)

TOP-DOWN VIEW (Looking down from +Y; UP = Forward/-Z toward Boss)
            -Z (Boss)
               ^
         [S]   |   ^ (Spear Tip -Z)
      (-X) O---+---O (+X)
     Shield    |   Spear Hand (L_Weapon)
               v
            +Z (Camera)
```

---

## 6. Pose-to-Pose Keyframe Matrix (Canonical Values)

### 6.1 Human-Readable Keyframe Table (Degrees, Euler `XYZ` → Unit Quaternion)

Every pose row lists exact local bone rotations `(rx, ry, rz)` in degrees and Pelvis location `(lx, ly, lz)` in meters (Blender local space).

| Frame | `t` | Pose Label | `Pelvis` Loc `(x,y,z)` | `Spine1` `(rx,ry,rz)` | `L_Thigh` `(rx,ry,rz)` | `L_Calf` `(rx,ry,rz)` | `R_Thigh` `(rx,ry,rz)` | `R_Calf` `(rx,ry,rz)` | `L_UpperArm` `(rx,ry,rz)` | `L_Forearm` `(rx,ry,rz)` | `R_UpperArm` `(rx,ry,rz)` | `R_Forearm` `(rx,ry,rz)` |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| `F00` | `0.00` | Neutral | `(0, 0, 0.00)` | `(0, 3.5, 0)` | `(0, 6, 2)` | `(0, -8, 0)` | `(0, -4, -2)` | `(0, -3, 0)` | `(0, -22, -12)` | `(0, -38, 0)` | `(0, -28, 14)` | `(0, -52, 0)` |
| `F04` | `0.22` | Wind-Up | `(0, 0, +0.014)` | `(0, 0.0, 1.4)` | `(0, 7.4, 2)` | `(0, -9.2, 0)` | `(0, -5.6, -2)` | `(0, -3, 0)` | `(0, -6.3, -14.8)` | `(0, -46.8, 0)` | `(0, -31.5, 14)` | `(0, -52, 0)` |
| `F09` | `0.50` | Thrust Apex | `(0, 0, -0.04)` | `(0, 13.5, -4)` | `(0, 12.3, 2)` | `(0, -13.4, 0)` | `(0, -11.2, -2)` | `(0, -3, 0)` | `(0, -67, -4)` | `(0, -13, 0)` | `(0, -18, 14)` | `(0, -52, 0)` |
| `F18` | `1.00` | Recovery | `(0, 0, 0.00)` | `(0, 3.5, 0)` | `(0, 6, 2)` | `(0, -8, 0)` | `(0, -4, -2)` | `(0, -3, 0)` | `(0, -22, -12)` | `(0, -38, 0)` | `(0, -28, 14)` | `(0, -52, 0)` |

### 6.2 Machine-Readable Keyframe Specification (JSON)

Paste/update this JSON block so Python baking scripts (`bpy`) or verification scripts can consume exact data without parsing prose:

```json
{
  "animation_name": "<snake_case_name>",
  "rig": "c0000_Armature",
  "fps": 30,
  "frame_start": 0,
  "frame_end": 18,
  "loop": false,
  "rotation_order": "XYZ",
  "units": { "angle": "degrees", "translation": "meters" },
  "axis_contract": {
    "thigh_forward": "+Y",
    "calf_bend_back": "-Y",
    "spine_lean_forward": "+Y",
    "arm_reach_forward": "-Y",
    "pelvis_crouch": "-Z_blender / -Y_godot"
  },
  "keyframes": [
    {
      "frame": 0,
      "label": "neutral",
      "interpolation": "BEZIER",
      "bones": {
        "Pelvis": { "loc": [0.0, 0.0, 0.0], "rot": [0.0, 0.0, 0.0] },
        "Spine1": { "rot": [0.0, 3.5, 0.0] },
        "L_UpperArm": { "rot": [0.0, -22.0, -12.0] },
        "L_Forearm": { "rot": [0.0, -38.0, 0.0] },
        "R_UpperArm": { "rot": [0.0, -28.0, 14.0] },
        "R_Forearm": { "rot": [0.0, -52.0, 0.0] },
        "L_Thigh": { "rot": [0.0, 6.0, 2.0] },
        "L_Calf": { "rot": [0.0, -8.0, 0.0] },
        "R_Thigh": { "rot": [0.0, -4.0, -2.0] },
        "R_Calf": { "rot": [0.0, -3.0, 0.0] }
      }
    }
  ]
}
```

### 6.3 Secondary Motion, Foot-Lock & Loop Closure Notes
- **Loop Closure Check:** If `loop == true`, verify `keyframes[0].bones == keyframes[-1].bones` with `0.000` tolerance.
- **Cloth / Cape:** Bound to `Spine2` (cloak/cape) and `Pelvis` (skirt/faulds) — avoid sudden 180° Pelvis flips that invert cape normals.
- **Root Lock:** `Master` / `Root` bone translation MUST remain `(0, 0, 0)` for all frames in `In-Place` animations.

---

## 7. Automated Kinematic Verification Assertions (Anti-Regression Gate)

> **MANDATORY GATE:** An AI agent MUST NOT claim an animation is fixed until every assertion below is verified via a headless Blender or Godot diagnostic run.

### 7.1 Universal Sanity Checks (All Animations)
- [ ] **Unit Quaternions Only:** Every exported rotation keyframe satisfies `0.999 <= |q| <= 1.001` (no Havok `10^-30` underflow or `10^32` overflow).
- [ ] **Zero Stray Nodes:** Exported `.glb` contains ONLY the target `Armature` + bound character meshes (no stray `Icosphere`, no unparented empties, no nested weapon `Skeleton3D`).
- [ ] **Godot Reimport Verified:** Stale `.godot/imported/<asset>.*` cleared and re-scanned so headless Godot loads the newly baked tracks.
- [ ] **Headless Smoke Test Passes:** `Godot --headless --path dev --quit-after 120` exits with `0` errors.

### 7.2 Animation-Specific World-Space Assertions (Fill Per Sheet)

Write concrete inequalities in **Godot World Space** (`-Z` = Forward, `+Y` = Up, `+X` = Right):

| # | Assertion Name | Sample Frame(s) | Exact Mathematical Condition | Catches Which AI Bug? |
|:---|:---|:---|:---|:---|
| 1 | **Weapon Points Forward** | `F00`, `Apex` | `(world_tip - world_butt).normalized().z < -0.5` | Inverted spear (tip pointing backward) |
| 2 | **Shield Faces Forward** | `F00` | `shield_front_dir.z < -0.5` and `shield.x < 0` | Shield on wrong hand or facing inward |
| 3 | **Primary Limb Moves Along Forward Axis** | `F00` vs `Apex` | e.g., `L_Hand(F09).z - L_Hand(F00).z < -0.20` | Inverted arm sign (`+Y` instead of `-Y`) |
| 4 | **Leg Swings Forward, Not Sideways** | `MaxStride` | `abs(L_Foot.z - rest.z) > 0.20` AND `abs(L_Foot.x - rest.x) < 0.08` | Rotating thigh on `X` instead of `Y` |
| 5 | **Knee Bends Backward Only** | `SwingPhase` | `L_Foot.z > L_Knee.z` (foot behind knee when bent) | Hyperextending knee forward (`+Y` on calf) |
| 6 | **Pelvis Stays Above Ground** | All frames | `Pelvis.y > 0.35` AND `L_Foot.y >= -0.05` | Character sinking through volcanic floor |
| 7 | **No Root Drift (In-Place)** | `F00` vs `F_end` | `(Master(F_end) - Master(F00)).length() < 0.01` | Armor stretching/lagging behind player |

---

## 8. File Naming & Where to Save Filled Sheets

Save one filled Markdown sheet per character or animation set under `dev/docs/AnimationSheets/`:
- `dev/docs/AnimationSheets/AnimationTemplate.md` — **This canonical template (do not overwrite with clip data).**
- `dev/docs/AnimationSheets/Player_CrucibleKnight_Sheet.md` — Filled sheet for `crucible_knight.glb` (`idle`, `walk`, `run`, `roll`, `attack`).
- `dev/docs/AnimationSheets/Boss_Rykard_Sheet.md` — Filled sheet for `rykard.glb` (Phase 1 & Phase 2 procedural/skeletal moves).
