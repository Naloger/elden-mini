extends SceneTree
## Automated Headless Regression & Rig/Animation QA Gate for EldenMini
## Run: Godot_v4.7.2-stable_win64_console.exe --headless --path dev -s res://tools/verify_rig_and_anims.gd
## Exits with code 0 if ALL invariants pass, code 1 if ANY check fails.

var _passed: int = 0
var _failed: int = 0

func _check(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", label, (" — " + detail) if detail != "" else "")
	else:
		_failed += 1
		printerr("  [FAIL] ", label, (" — " + detail) if detail != "" else "")

func _count_bad_quats(ap: AnimationPlayer) -> int:
	var bad := 0
	for aname in ap.get_animation_list():
		var anim := ap.get_animation(aname)
		for ti in anim.get_track_count():
			if anim.track_get_type(ti) != Animation.TYPE_ROTATION_3D:
				continue
			for ki in anim.track_get_key_count(ti):
				var q: Quaternion = anim.track_get_key_value(ti, ki)
				var l := q.length()
				if not is_finite(l) or l < 0.9 or l > 1.1:
					bad += 1
	return bad

func _init() -> void:
	print("=== ELDENMINI AUTOMATED RIG, ANIMATION & SCENE QA SUITE ===")
	var err := change_scene_to_file("res://scenes/main.tscn")
	_check("Main scene loads cleanly", err == OK, "err=%d" % err)
	if err != OK:
		quit(1)
		return

	await process_frame
	await process_frame
	await physics_frame

	var main := root.get_node_or_null("Main")
	_check("Main node exists", main != null)
	var player := main.get_node_or_null("Player")
	var boss := main.get_node_or_null("Boss")
	var hud := main.get_node_or_null("HUD")
	var world_env: WorldEnvironment = main.get_node_or_null("WorldEnvironment")
	_check("Core nodes present (Player, Boss, HUD, WorldEnvironment)", player != null and boss != null and hud != null and world_env != null)

	# 1. Skybox & Environment Check
	if world_env and world_env.environment:
		var env := world_env.environment
		_check("Volcanic Skybox active (background_mode=BG_SKY)", env.background_mode == Environment.BG_SKY and env.sky != null)

	# 2. Start Game Menu & HUD Non-Overlap Check
	var start_ov: Control = hud.get_node_or_null("StartOverlay")
	_check("Start Game Menu boots visible with combat paused", start_ov != null and start_ov.visible and not boss.combat_active and not player.combat_active)
	hud.start_game(true)
	await process_frame
	var player_bars: Control = hud.get_node_or_null("PlayerBars")
	var boss_box: Control = hud.get_node_or_null("BossContainer")
	var actions_box: Control = hud.get_node_or_null("TouchControls/Actions")
	if player_bars and boss_box:
		var r_p := player_bars.get_global_rect()
		var r_b := boss_box.get_global_rect()
		_check("HUD BossContainer does NOT overlap PlayerBars", not r_p.intersects(r_b), "player=%s boss=%s" % [str(r_p), str(r_b)])
		if actions_box:
			var r_a := actions_box.get_global_rect()
			_check("HUD Actions (RUN/JUMP/SERPENT HUNT/DODGE/ATTACK) do NOT overlap BossContainer", not r_a.intersects(r_b), "actions=%s boss=%s" % [str(r_a), str(r_b)])

	# 3. Player Skeleton, Real Elden Ring Animations & Equipment Check
	var visual: Node3D = player.get_node("Visual")
	visual.rotation.y = 0.0
	var sk: Skeleton3D = visual.find_child("Skeleton3D", true, false)
	var ap: AnimationPlayer = visual.find_child("AnimationPlayer", true, false)
	_check("Player Skeleton3D & AnimationPlayer found", sk != null and ap != null)

	if sk and ap:
		var required_clips := ["idle", "walk", "run", "sprint", "roll", "attack", "special_attack", "jump", "jump_run", "jump_land"]
		var missing := []
		for c in required_clips:
			if not ap.has_animation(c):
				missing.append(c)
		_check("All 10 real Elden Ring player clips baked (incl. Great-Serpent Hunt & NewJump)", missing.is_empty(), "missing=%s" % str(missing))
		var bad_q := _count_bad_quats(ap)
		_check("Player animations have 0 corrupted quaternions", bad_q == 0, "bad_q=%d" % bad_q)

		# Verify idle upright posture, forward toes (-Z), true anatomical hands (L=-X, R=+X)
		ap.play("idle", 0.0)
		ap.seek(0.0, true)
		await process_frame
		var pelvis := sk.get_bone_global_pose(sk.find_bone("Pelvis")).origin
		var l_foot := sk.get_bone_global_pose(sk.find_bone("L_Foot")).origin
		var l_toe := sk.get_bone_global_pose(sk.find_bone("L_Toe0")).origin
		var r_foot := sk.get_bone_global_pose(sk.find_bone("R_Foot")).origin
		var r_toe := sk.get_bone_global_pose(sk.find_bone("R_Toe0")).origin
		var l_weap := sk.get_bone_global_pose(sk.find_bone("L_Weapon")).origin
		var r_weap := sk.get_bone_global_pose(sk.find_bone("R_Weapon")).origin
		_check("Idle Pelvis upright (~0.935m)", pelvis.y > 0.85 and pelvis.y < 1.05, "pelvis=%s" % str(pelvis))
		_check("Left foot/toe anatomically -X & pointing forward (-Z)", l_foot.x < -0.10 and l_toe.z < l_foot.z - 0.08, "L_Foot=%s L_Toe=%s" % [str(l_foot), str(l_toe)])
		_check("Right foot/toe anatomically +X & pointing forward (-Z)", r_foot.x > 0.10 and r_toe.z < r_foot.z - 0.06, "R_Foot=%s R_Toe=%s" % [str(r_foot), str(r_toe)])
		_check("True anatomical hands (L_Weapon -X, R_Weapon +X)", l_weap.x < -0.20 and r_weap.x > 0.20, "L=%s R=%s" % [str(l_weap), str(r_weap)])

		# Verify Weapon & Shield world directions
		var ba_r: BoneAttachment3D = sk.get_node_or_null("RightWeaponAttachment")
		var ba_l: BoneAttachment3D = sk.get_node_or_null("LeftWeaponAttachment")
		_check("Equipment attached to true anatomical bones (R_Weapon & L_Weapon)", ba_r != null and ba_r.bone_name == "R_Weapon" and ba_l != null and ba_l.bone_name == "L_Weapon")
		if ba_r and ba_r.get_child_count() > 0:
			var wp: Node3D = ba_r.get_child(0)
			var tip_dir := (wp.global_transform.basis * Vector3(0, 0, 1)).normalized()
			_check("Serpent-Hunter tip (+Z) points forward & slightly up", tip_dir.z < -0.85 and tip_dir.y > 0.05, "tip_dir=%s" % str(tip_dir))
		if ba_l and ba_l.get_child_count() > 0:
			var sp: Node3D = ba_l.get_child(0)
			var sh_face := (sp.global_transform.basis * Vector3(0, 1, 0)).normalized()
			var sh_up := (sp.global_transform.basis * Vector3(0, 0, 1)).normalized()
			_check("Crucible Shield stands upright (+Z->Up) with horn facing forward (+Y->-Z)", sh_up.y > 0.90 and sh_face.z < -0.75, "face=%s up=%s" % [str(sh_face), str(sh_up)])

		# Verify Real Roll (360-deg somersault inversion)
		ap.play("roll", 0.0)
		ap.seek(0.40, true)
		await process_frame
		var r_pe := sk.get_bone_global_pose(sk.find_bone("Pelvis")).origin
		var r_hd := sk.get_bone_global_pose(sk.find_bone("Head")).origin
		_check("Real Elden Ring 360-deg Roll inverts Head below Pelvis @ 0.40s", r_hd.y < r_pe.y, "Pelvis.y=%.2f Head.y=%.2f" % [r_pe.y, r_hd.y])

		# Verify Real Great Spear Attack Lunge
		ap.play("attack", 0.0)
		ap.seek(0.30, true)
		await process_frame
		var rh_wind := sk.get_bone_global_pose(sk.find_bone("R_Hand")).origin.z
		ap.seek(0.78, true)
		await process_frame
		var rh_apex := sk.get_bone_global_pose(sk.find_bone("R_Hand")).origin.z
		_check("Real Great Spear R1 thrusts forward >= 0.75m", (rh_wind - rh_apex) >= 0.75 and rh_apex < -0.45, "windZ=%.2f apexZ=%.2f" % [rh_wind, rh_apex])

	# 4. Boss (Rykard) Animation, Phase 1/2 Sword Mask & Ground Clearance Check
	var boss_ap: AnimationPlayer = boss.find_child("BossAnimPlayer", true, false)
	var boss_sk: Skeleton3D = boss.find_child("Skeleton3D", true, false)
	var cin_ov: Control = hud.get_node_or_null("CinematicOverlay")
	_check("Rykard BossAnimPlayer & HUD CinematicOverlay present", boss_ap != null and cin_ov != null and not cin_ov.visible)
	_check("Phase 1 God-Devouring Serpent hides Blasphemous Blade meshes", not boss.is_blasphemous_blade_visible())
	if boss_ap:
		var boss_bad_q := _count_bad_quats(boss_ap)
		var req_boss_clips := ["idle", "atk_0", "atk_1", "atk_2", "atk_3", "p2_idle", "p2_atk_0", "p2_atk_1", "p2_atk_2", "p2_atk_3"]
		var missing_boss := []
		for bc in req_boss_clips:
			if not boss_ap.has_animation(bc):
				missing_boss.append(bc)
		_check("All 10 real Rykard Phase 1 + Phase 2 Havok clips loaded with 0 corrupted quaternions", boss_bad_q == 0 and missing_boss.is_empty(), "clips=%d missing=%s bad_q=%d" % [boss_ap.get_animation_list().size(), str(missing_boss), boss_bad_q])
		var bt_in := boss_ap.get_blend_time("idle", "atk_1")
		var bt_out := boss_ap.get_blend_time("atk_1", "idle")
		_check("Rykard smooth crossfade blend times configured (no snap pops)", bt_in >= 0.45 and bt_out >= 0.65, "in=%.2fs out=%.2fs" % [bt_in, bt_out])
		if boss_sk and boss_ap.has_animation("idle") and boss_ap.has_animation("atk_1"):
			boss_ap.play("idle", 0.0)
			boss_ap.seek(0.0, true)
			await process_frame
			var idle_h21_pos := boss_sk.global_transform * boss_sk.get_bone_global_pose(boss_sk.find_bone("Head21")).origin
			var idle_nose_pos := boss_sk.global_transform * boss_sk.get_bone_global_pose(boss_sk.find_bone("Nose21")).origin
			var idle_tail_pos := boss_sk.global_transform * boss_sk.get_bone_global_pose(boss_sk.find_bone("Tail03")).origin
			var idle_h21 := idle_h21_pos.y
			boss_ap.play("atk_1", 0.0)
			boss_ap.seek(0.0, true)
			await process_frame
			var atk1_h21 := (boss_sk.global_transform * boss_sk.get_bone_global_pose(boss_sk.find_bone("Head21")).origin).y
			_check("Rykard stands above arena floor (not sunk underground)", idle_h21 > 4.0 and atk1_h21 > 0.5, "idle_H21.y=%.2f atk1_H21.y=%.2f" % [idle_h21, atk1_h21])
			_check("Rykard faces Player (+Z): Head & Nose in front, Tail behind", idle_h21_pos.z > boss.global_position.z + 4.0 and idle_nose_pos.z > idle_h21_pos.z + 1.5 and idle_tail_pos.z < boss.global_position.z - 10.0, "bossZ=%.1f headZ=%.1f noseZ=%.1f tailZ=%.1f" % [boss.global_position.z, idle_h21_pos.z, idle_nose_pos.z, idle_tail_pos.z])

			# Phase 2 reveal & Blasphemous Blade grip check
			boss.set_phase_visuals(2)
			boss_ap.play("p2_idle", 0.0)
			boss_ap.seek(0.0, true)
			await process_frame
			var pts: Dictionary = boss.get_cinematic_focus_points()
			var grip_dist: float = (pts["hand_r"] as Vector3).distance_to(pts["sword"] as Vector3)
			var p2_h11_y: float = (pts["head11"] as Vector3).y
			_check("Phase 2 reveals Blasphemous Blade gripped in Right Hand & raises Head11", boss.is_blasphemous_blade_visible() and grip_dist <= 1.05 and p2_h11_y > 8.5, "visible=%s grip_dist=%.2fm head11.y=%.2fm" % [str(boss.is_blasphemous_blade_visible()), grip_dist, p2_h11_y])

	print("=== SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
