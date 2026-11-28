#!/usr/bin/env python3
"""
Elden Ring TAE3 (v0x1000D) Binary Parser & JSON Exporter for EldenMini.
Reads unpacked FromSoftware .tae files (c0000 a00.tae, a37.tae, c4710.tae)
and extracts exact i-frame, hitbox (InvokeAttackBehavior), projectile (InvokeBulletBehavior),
and cancel windows (JumpTable) into docs/AnimationSheets/elden_ring_tae_data.json.

Pure Python stdlib (zero external dependencies).
"""
import json
import os
import struct
import sys

# Well-known Elden Ring TAE3 Event Type IDs (verified via DSAnimStudio ER TAE template)
EVENT_TYPE_NAMES = {
    0: "JumpTable",
    1: "InvokeAttackBehavior",
    2: "InvokeBulletBehavior",
    5: "InvokeCommonBehavior",
    16: "Blend",
    24: "QueueTransitionAnimation",
    64: "PlaySound_CenterBody",
    66: "PlaySound_ByStateInfo",
    67: "PlaySound_Weapon",
    96: "SpawnOneShotFFX",
    108: "SpawnFFX_108",
    128: "PlaySound_128",
    129: "PlaySound_129",
    130: "PlaySound_130",
    144: "SetOpacityKeyframe",
    193: "SetAdditiveAnim",
    224: "SetTurnSpeed",
    225: "SetSPRegenRatePercent",
    226: "SetKnockbackPercent",
    228: "RagdollReviveTime",
    231: "SendEzStateRequest",
    232: "AllowVerticalTurning",
    236: "RootMotionReduction",
    300: "ActivateJumpTableEarly",
    301: "Event301",
    302: "AddSpEffect_Multiplayer",
    303: "PlayAnimation",
    304: "ThrowAttackBehavior",
    307: "InvokePCBehavior",
    308: "InvokeDirection",
    310: "ChrAsmStyle",
    312: "BehaviorMask",
    320: "PlayerInputCheck",
    401: "AddSpEffect",
    600: "EnableBehaviorFlag",
    601: "AdditiveAnimPlayback",
    603: "DebugAnimSpeed",
    605: "BlendToIdle",
    608: "AnimSpeedGradient",
    700: "EnableTwistModifier",
    703: "FixedRotationDirection",
    704: "ChrTurnSpeedEX",
    705: "FacingAngleCorrection",
    706: "ChrTurnSpeedForLock",
    711: "HideModelMask",
    712: "OverrideWeaponModel",
    713: "ShowModelMask",
    720: "CultCeremony",
    730: "OnlyForNonRP",
    760: "BoostRootMotion",
    770: "BoneFixOn",
    771: "FixBone",
    780: "HeightCheck",
    785: "SetLockOnPoint",
    795: "DS3Poise",
}

# Well-known Elden Ring Type 0 JumpTable IDs
JUMPTABLE_NAMES = {
    0: "DoNothing",
    1: "Cancel_Guard",
    4: "Cancel_DodgeRoll_OR_iFrameCheck",
    5: "DisableGravity",
    7: "TurnDisabled",
    8: "Invincible_iFrames",
    9: "Uninterruptible_HyperArmor",
    11: "Cancel_Move",
    12: "Cancel_Death",
    16: "Cancel_Attack",
    24: "Cancel_Jump",
    25: "Cancel_DodgeRoll",
    26: "Cancel_Backstep",
    28: "Cancel_Item",
    31: "DisableLockOn",
    35: "Cancel_RH_Attack",
    36: "Cancel_LH_Attack",
    41: "Ghost_NoChrCollision",
    44: "SuperArmor",
    55: "Cancel_Estus",
    60: "Cancel_Rolling",
    67: "Invincible_Full",
    72: "Invincible_Roll_iFrames",
    87: "Cancel_Action",
}

def parse_tae3(path: str, target_ids: set[int] | None = None) -> dict:
    with open(path, "rb") as f:
        data = f.read()

    if data[:4] != b"TAE ":
        raise ValueError(f"Not a TAE file: {path}")

    ver = struct.unpack_from("<I", data, 0x08)[0]
    anim_count = struct.unpack_from("<I", data, 0x54)[0]
    anims_offset = struct.unpack_from("<Q", data, 0x58)[0]

    result = {
        "file": os.path.basename(path),
        "version": hex(ver),
        "total_animations": anim_count,
        "animations": {},
    }

    for i in range(anim_count):
        entry_off = anims_offset + i * 16
        anim_id, anim_struct_off = struct.unpack_from("<QQ", data, entry_off)
        if target_ids is not None and anim_id not in target_ids:
            continue

        ev_headers_off, ev_groups_off, times_off, anim_file_off = struct.unpack_from("<QQQQ", data, anim_struct_off)
        ev_count, ev_group_count, time_count = struct.unpack_from("<III", data, anim_struct_off + 0x20)

        events = []
        for e in range(ev_count):
            eh_off = ev_headers_off + e * 24
            start_off, end_off, ev_data_off = struct.unpack_from("<QQQ", data, eh_off)
            if start_off + 4 > len(data) or end_off + 4 > len(data) or ev_data_off + 16 > len(data):
                continue
            t_start = round(struct.unpack_from("<f", data, start_off)[0], 4)
            t_end = round(struct.unpack_from("<f", data, end_off)[0], 4)
            ev_type, _pad, params_off = struct.unpack_from("<IIQ", data, ev_data_off)

            ev_entry = {
                "type": ev_type,
                "name": EVENT_TYPE_NAMES.get(ev_type, f"Event_{ev_type}"),
                "start_s": t_start,
                "end_s": t_end,
                "start_f30": round(t_start * 30.0, 1),
                "end_f30": round(t_end * 30.0, 1),
            }

            if params_off + 16 <= len(data):
                p0, p1, p2, p3 = struct.unpack_from("<iiii", data, params_off)
                if ev_type == 0:
                    ev_entry["jump_table_id"] = p0
                    if p0 in JUMPTABLE_NAMES:
                        ev_entry["jump_table_name"] = JUMPTABLE_NAMES[p0]
                elif ev_type in (1, 2, 5, 307):
                    ev_entry["attack_type"] = p0
                    ev_entry["attack_index"] = p1
                    ev_entry["behavior_judge_id"] = p2
                elif ev_type == 608:
                    f0, f1 = struct.unpack_from("<ff", data, params_off)
                    ev_entry["speed_start"] = round(f0, 3)
                    ev_entry["speed_end"] = round(f1, 3)
                else:
                    ev_entry["p0"] = p0

            events.append(ev_entry)

        events.sort(key=lambda x: (x["start_s"], x["type"]))
        result["animations"][str(anim_id)] = {
            "event_count": len(events),
            "events": events,
        }

    return result


def summarize_anim(anim_data: dict) -> dict:
    evs = anim_data["events"]
    hitboxes = [e for e in evs if e["type"] in (1, 307)]
    bullets = [e for e in evs if e["type"] == 2]
    jumps = [e for e in evs if e["type"] == 0]
    speed_mods = [e for e in evs if e["type"] == 608]
    return {
        "hitboxes": hitboxes,
        "bullets": bullets,
        "jump_tables": jumps,
        "speed_modifiers": speed_mods,
    }


def main():
    base = r"C:\CalismaAlani\SoulsTools\extracted_rykard\anims"
    c0000_a00 = os.path.join(base, r"c0000-anibnd-dcx-wanibnd\INTERROOT_win64\chr\c0000\tae\a00.tae")
    c0000_a37 = os.path.join(base, r"c0000-anibnd-dcx-wanibnd\INTERROOT_win64\chr\c0000\tae\a37.tae")
    c0000_a788 = os.path.join(base, r"c0000-anibnd-dcx-wanibnd\INTERROOT_win64\chr\c0000\tae\a788.tae")
    c4710_tae = os.path.join(base, r"c4710-anibnd-dcx-wanibnd\INTERROOT_win64\chr\c4710\tae\c4710.tae")

    out = {
        "source": "Unpacked Elden Ring PC TAE3 (v0x1000D)",
        "player_c0000_a00": parse_tae3(c0000_a00, {0, 20000, 20100, 20210, 27100, 27110, 202000, 202020, 202100}),
        "player_c0000_a37_greatspear": parse_tae3(c0000_a37, {30000, 30010}),
        "player_c0000_a788_great_serpent_hunt": parse_tae3(c0000_a788, {40000, 40010}),
        "boss_c4710_rykard": parse_tae3(c4710_tae, {20, 3000, 3001, 3002, 3003, 3004, 3005, 3010}),
    }

    # Add compact human/AI-readable summary section
    summary = {}
    for group_key in ("player_c0000_a00", "player_c0000_a37_greatspear", "player_c0000_a788_great_serpent_hunt", "boss_c4710_rykard"):
        summary[group_key] = {}
        for aid, adata in out[group_key]["animations"].items():
            summary[group_key][aid] = summarize_anim(adata)
    out["summary"] = summary

    out_path = r"C:\CalismaAlani\CodingC++\EldenMini\dev\docs\AnimationSheets\elden_ring_tae_data.json"
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(out, f, indent=2)

    print(f"Wrote TAE JSON -> {out_path}")
    for gk, anims in summary.items():
        print(f"\n=== {gk} ===")
        for aid, s in anims.items():
            hb = [(e["start_s"], e["end_s"], e.get("behavior_judge_id")) for e in s["hitboxes"]]
            bl = [(e["start_s"], e["end_s"], e.get("behavior_judge_id")) for e in s["bullets"]]
            jt = [(e["jump_table_id"], e["start_s"], e["end_s"]) for e in s["jump_tables"]]
            sm = [(e["start_s"], e["end_s"], e.get("speed_start"), e.get("speed_end")) for e in s["speed_modifiers"]]
            print(f"  anim {aid}: hitboxes={hb} bullets={bl} speedMods={sm}")
            print(f"             jumpTables(id,s,e)={jt[:12]}")


if __name__ == "__main__":
    main()
