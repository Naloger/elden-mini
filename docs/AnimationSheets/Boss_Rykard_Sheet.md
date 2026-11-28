# Boss Animation Sheet — Rykard / God-Devouring Serpent (`rykard.glb`)

> **STATUS:** Verified & Active (`dev` branch, `scripts/rykard_boss.gd` + `assets/rykard.glb` + `assets/anims/rykard/*.glb`)
> **FOR AI AGENTS:** Read Section 1 & Section 2 in full before modifying `rykard.glb`, `assets/anims/rykard/*.glb`, or `scripts/rykard_boss.gd`. Note especially that **Rykard uses a dual-layer system** (5 real Havok glTF clips as primary driver + full procedural 14-state bone fallback) AND **faces `+Z` toward the player** (opposite of the player's `-Z` facing formula!).

---

## 1. Metadata & Engine Integration Card

| Field | Value |
|:---|:---|
| **Boss Asset** | `res://assets/rykard.glb` (FromSoftware `c4710` God-Devouring Serpent / Rykard mesh + `Skeleton3D`) |
| **Controller Script** | `res://scripts/rykard_boss.gd` (`CharacterBody3D`, 14-state two-phase FSM) |
| **Projectile Script** | `res://scripts/boss_projectile.gd` (`HOMING_SKULL`, `SHOCKWAVE`, `LAVA_BLOB`, `LAVA_POOL`, `FLAME_PILLAR`, `SKY_SKULL`) |
| **Max HP / Phase 2 Threshold** | `1800.0 HP` / Phase 2 triggers at `<= 55% HP` (`<= 990.0 HP`) with immediate shockwave |
| **Poise Stagger Threshold** | `POISE_THRESHOLD = 360.0` (~4 Serpent-Hunter beams at `95 dmg` each) → `State.STAGGERED` (`1.80s`), interrupts `RAIN_OF_SKULLS` & telegraphs |
| **Root Motion Mode** | **In-Place + Script Lunge** (`:Master` `TYPE_POSITION_3D` track is stripped at runtime in `_extract_anim()`; lunges move `CharacterBody3D.global_position` along `_lunge_dir`) |
| **Animation Crossfade** | `0.25s` (`_anim_player.play(target_clip, 0.25)`) |
| **Facing Math (`rykard_boss.gd`)** | Raw `rykard.glb` faces `-Z` (`Head21/Nose21` at `-Z`, `Tail03` at `+Z`); `Boss/ModelPivot` is rotated **`180°` Y** (`y = 3.15`) so `Boss` forward is `+Z` (`rotation.y = lerp_angle(rotation.y, atan2(to_p.x, to_p.z), turn_speed * delta)`) — Head & Nose face Player (`+Z`), Tail stays behind (`-Z`)! |

---

## 2. World & Rig Coordinate Contract (`c4710`)

### 2.1 Arena Orientation Map (DO NOT INVERT!)

```text
TOP-DOWN ARENA VIEW (Godot World Space)

                 -Z (Far Arena Wall)
                        |
                   [RYKARD]  (Home Pos ~ Z = 0; Faces +Z using atan2(+dx, +dz)!)
                        |
                        |  _lunge_dir / _flame_dir (+Z toward Player)
                        v
                   [PLAYER]  (Spawn ~ Z = +16; Faces -Z using atan2(-dx, -dz)!)
                        |
                 +Z (BossCamera behind Player)
```

> **CRITICAL WARNING:**
> - **Player** uses `atan2(-dir.x, -dir.z)` (model front = `-Z`).
> - **Rykard** uses `atan2(+to_p.x, +to_p.z)` (model front = `+Z`).
> Never copy the player's negative `atan2` formula into `rykard_boss.gd` or Rykard will fight with his back turned!

### 2.2 Key `c4710` Skeleton Bone Chains (Cached in `_cache_bones()`)

| Bone Group | Exact Bone Names in `rykard.glb` | Hierarchy / Role | Procedural Offset Formula (Fallback) |
|:---|:---|:---|:---|
| **Serpent Spine & Neck** | `Body1_*`, `Body2_*`, `Body4_*`, `Body6_*` (`_spine_bones`) | Chained spine + root slither segments | `Euler(spine_pitch*0.45 + wave*0.6, spine_yaw*0.35 + wave, wave*0.4)` + root slither offset |
| **Serpent Head** | `Head21` (`_head_bone`) | Serpent head tracking & counter-pitch | `Euler(-spine_pitch*0.55, sin(t*2.2)*0.35, 0)` |
| **Serpent Jaw** | `Jaw21` (`_jaw_bone`) | Bite snap & roar opening (`0.1 → 0.92 rad`) | `Euler(jaw_open*1.4, 0, 0)` (`+X` opens jaw) |
| **Rykard Human Head** | `Head11` (`_head11_bone`) | Phase 2 Rykard torso face | `Euler(spine_pitch*0.6, sin(t*1.8)*0.25, 0)` |
| **Right Arm & Blasphemous Blade** | `R UpperArmSub`, `R ForearmSub`, `R Hand`, `R_Sword1` | Sword raise (`-X` pitch), slam (`+X` pitch), sweep (`±Z` roll) | `Euler(sword_pitch*k, 0, sword_roll*k)` (`k = 1.35 / 1.0 / 0.8 / 1.2`) |
| **Left Arm** | `L UpperArmSub` (`_arm_l_bone`) | Counter-balance & skyward cast raise | `Euler(sword_pitch*1.0, 0, -sword_roll*0.9)` |
| **Root Pivot** | `ModelPivot` (`Node3D`) | Vertical body-slam lift (`+2.1m`), stagger slump (`-0.55m`), hit squash tween | `pos.y = 0.85 + pivot_y_offset`, `rot.x = pivot_pitch`, `rot.y = pivot_yaw` |

---

## 3. Real Havok glTF Clip Mapping (Primary Animation Driver)

Loaded dynamically in `_setup_real_animations()` from `res://assets/anims/rykard/*.glb` (all authored at `30 FPS`; `:Master` position track stripped so boss stays anchored to `CharacterBody3D`):

| Runtime Clip Name | Source `.glb` File | Duration (`30 FPS`) | Channels | Loop | Driven Boss States |
|:---|:---|:---|:---|:---|:---|
| `"idle"` | `assets/anims/rykard/a000_000020.glb` | `6.000s` | `770` | `LOOP_LINEAR` | `IDLE`, `TELEGRAPH`, `RECOVER`, `STAGGERED` |
| `"atk_0"` | `assets/anims/rykard/a000_003000.glb` | `4.667s` | `771` | `LOOP_NONE` | `P1_BITE_LUNGE`, `P1_MULTI_BITE` |
| `"atk_1"` | `assets/anims/rykard/a000_003001.glb` | `4.633s` | `771` | `LOOP_NONE` | `P1_SERPENT_SWEEP`, `P2_SWORD_COMBO` |
| `"atk_2"` | `assets/anims/rykard/a000_003002.glb` | `5.467s` | `771` | `LOOP_NONE` | `P1_BODY_SLAM`, `P2_TAKERS_FLAMES` |
| `"atk_3"` | `assets/anims/rykard/a000_003003.glb` | `6.667s` | `771` | `LOOP_NONE` | `P1_MAGMA_SPIT`, `P2_RYKARDS_RANCOR`, `P2_RAIN_OF_SKULLS` |

> **Architecture Note:** In `_animate_skeleton()`, if `_anim_player` successfully loaded `"idle"`, lines `205–218` return early and let the real Havok clips drive the skeleton. Lines `220–328` serve as the complete procedural bone-offset fallback if clips are missing or removed.

---

## 4. Two-Phase State Machine & Exposure Sheet (Combat Frame Data)

### Phase Flow Diagram (Mermaid)

```mermaid
flowchart LR
    Idle["IDLE<br/>(P1: 0.95s / P2: 0.55s)<br/>Return to home_pos"] --> Tele["TELEGRAPH<br/>(P1: 0.82s / P2: 0.62s or 0.92s)<br/>Red pulsing ring"]
    Tele --> P1["Phase 1 Rotation (HP > 55%)<br/>Bite -> Magma -> MultiBite -> Slam -> Sweep"]
    Tele --> P2["Phase 2 Rotation (HP <= 55%)<br/>SwordCombo -> TakersFlames -> Rancor -> RainOfSkulls"]
    P1 --> Rec["RECOVER<br/>(0.85s - 1.35s)"]
    P2 --> Rec
    Rec --> Idle
    P1 -. "Poise >= 360" .-> Stag["STAGGERED (1.80s)"]
    P2 -. "Poise >= 360" .-> Stag
    Stag --> Idle
```

### 4.1 Phase 1 — God-Devouring Serpent (`HP > 55%`)

Rotation sequence (`p1_seq`): `P1_BITE_LUNGE` → `P1_MAGMA_SPIT` → `P1_MULTI_BITE` → `P1_BODY_SLAM` → `P1_SERPENT_SWEEP`

| State | Duration | Real Clip | Lunge / Movement | Active Hit / Projectile Timing | Damage | Procedural Pose Summary (Radians) |
|:---|:---|:---|:---|:---|:---|:---|
| `TELEGRAPH` | `0.82s` | `idle` | Face player (`5.5 rad/s`) | Pulsing `TelegraphRing` visible | `0` | Rear back (`spine_pitch 0→-0.34`, `jaw 0.15→0.78`, `pivot_y +0.8m`) |
| `P1_BITE_LUNGE` | `0.52s` | `atk_0` | Forward `18.0 m/s` along `_lunge_dir` | Continuous melee check (`dist < 5.8m`, 1 hit max) | `26` | Snap forward (`spine_pitch +0.42`, `jaw 0.92`→`0.10` at `t=0.6`) |
| `P1_MAGMA_SPIT` | `0.65s` | `atk_3` | Stationary | Spawns `4` arcing `LAVA_BLOB`s at `t=0.0` (spread `0.38 rad`) → turn into `4.2s` `LAVA_POOL` (`10 dmg/0.55s`) | `18` / `10` | Head tilted up (`spine_pitch -0.25`, jaw trembling `0.78±0.14`) |
| `P1_MULTI_BITE` | `1.25s` | `atk_0` | Forward `10.5 m/s` | Resets melee hit every `0.42s` (3 bites total, `dist < 6.0m`) | `18 × 3` | 3-wave snap (`sin(3πt)`, `spine_yaw ±0.65`, `jaw 0.85/0.15`) |
| `P1_BODY_SLAM` | `1.00s` | `atk_2` | Stationary | **Impact at `t = 0.55s`**: camera shake `0.65`, spawns `SHOCKWAVE` (`24 dmg`), AoE slam (`dist < 7.2m`) | `30` + `24` | Smoothstep lift `+2.1m` (`-0.55` pitch) → crash `-0.3m` (`+0.55` pitch) |
| `P1_SERPENT_SWEEP` | `0.65s` | `atk_1` | Stationary | Spawns expanding `SHOCKWAVE` torus at `t = 0.0` (`lifetime 1.9s`) | `24` | Wide horizontal sweep (`spine_yaw -0.85 → +0.95`, `pivot_yaw -0.5 → +0.5`) |

### 4.2 Phase 2 — Rykard, Lord of Blasphemy (`HP <= 55%`)

Rotation sequence (`p2_seq`): `P2_SWORD_COMBO` → `P2_TAKERS_FLAMES` → `P2_RYKARDS_RANCOR` → `P2_RAIN_OF_SKULLS`

| State | Duration | Real Clip | Lunge / Movement | Active Hit / Projectile Timing | Damage | Procedural Pose Summary (Radians) |
|:---|:---|:---|:---|:---|:---|:---|
| `TELEGRAPH` | `0.62s` (`0.92s` for Rain) | `idle` | Face player (`5.5 rad/s`) | Pulsing `TelegraphRing` visible | `0` | Raise sword (`sword_pitch -0.15→-0.95`, `jaw 0.15→0.78`) |
| `P2_SWORD_COMBO` | `1.05s` | `atk_1` | Forward `11.0 m/s` | `SHOCKWAVE` (`32 dmg`) at `t=0.0`; melee hit (`dist < 6.8m`) resets every `0.52s` + camera shake `0.45` + `FLAME_PILLAR` | `26 × 2` + `30` | Double horizontal swing (`sin(2πt)`, `sword_roll ±1.15`, `spine_yaw ±0.85`) |
| `P2_TAKERS_FLAMES` | `1.00s` | `atk_2` | Stationary (locked `_flame_dir`) | Shake `0.55` at `t=0.0`; spawns `7` sequential `FLAME_PILLAR`s every `0.12s` spaced `3.4m` along `_flame_dir` | `30` each | Overhead slam (`smoothstep(0, 0.45, t)`, `sword_pitch -1.05 → +0.95`) |
| `P2_RYKARDS_RANCOR` | `0.75s` | `atk_3` | Stationary | Spawns `6` homing `HOMING_SKULL`s at `t=0.0` (spread `0.45 rad`, speed `11.5 m/s`, `homing 1.6`) | `20` each | Skyward sword raise (`sword_pitch -0.85`, `pivot_y +0.65m`, open roar) |
| `P2_RAIN_OF_SKULLS` | `3.10s` | `atk_3` | Stationary | Shake `0.40`; spawns `SKY_SKULL` every `0.22s` (~14 skulls) at `y = 18.0m` within `±6m` of player falling at `-16 m/s` | `22` each | Sustained skyward cast (interruptible by `POISE_THRESHOLD = 360`!) |
| `STAGGERED` | `1.80s` | `idle` | Frozen | Interrupts active cast/telegraph; resets `poise = 0` | `0` | Slump forward (`spine_pitch +0.42`, `sword_pitch +0.55`, `pivot_y -0.55m`) |
| `DEAD` | `1.20s` | — | Frozen | Emits `died`, tweens `scale.y` to `0.05` over `1.2s`, then hides | `0` | Collapse tween |

---

## 5. Timing & Impact Curves (Key Signature Moves)

```text
P1_BODY_SLAM (1.00s) — ModelPivot Vertical Height (pivot_y_offset)
+2.1m | ****
+1.5m |     \
+0.5m |      \
 0.0m |       \
-0.3m |        *--------------*  <-- t=0.55s IMPACT: Shake(0.65) + Shockwave + 30 dmg AoE
      +----+----+----+----+----+
      0.0s 0.2s 0.4s 0.55s 0.8s 1.0s

P2_TAKERS_FLAMES (1.00s) — Sequential Flame Pillar Cascade along _flame_dir (+Z)
t=0.12s: [P1 @ 3.4m]
t=0.24s: [P1] -> [P2 @ 6.8m]
t=0.36s:         [P2] -> [P3 @ 10.2m]
  ...    (7 pillars total up to 23.8m; each lasts 0.65s with sin(πt)*2.6 height eruption)
```

---

## 6. Automated Kinematic & Combat Verification Gate (Run After Any Edit)

1. **Boss Facing Check:** With Boss at `(0, 0, 0)` and Player at `(0, 0, +16)`, Boss `global_transform.basis.z` (front) points toward Player (`dot(boss_front, to_player) > 0.9`).
2. **Master Root-Motion Strip Check:** Extracted clips `"idle"`, `"atk_0"`..`"atk_3"` have **zero** `:Master` `TYPE_POSITION_3D` tracks (boss never teleports off its `CharacterBody3D` capsule).
3. **Phase 2 Transition Check:** Reducing `hp` to `<= 990.0` sets `phase == 2`, resets `_attack_idx = 0`, emits `phase_changed(2)`, and spawns shockwave.
4. **Poise Interrupt Check:** Dealing `>= 360.0` damage during `P2_RAIN_OF_SKULLS` immediately switches `state` to `State.STAGGERED` (`1.80s`) and halts skull spawning.
5. **Headless Smoke Test:** `Godot --headless --path dev --quit-after 120` runs with `0` errors and `rykard_boss.gd` binds all 5 clips cleanly.
