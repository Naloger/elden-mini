extends SceneTree
## Automated End-to-End Gameplay & Combat Test Suite for EldenMini
## Simulates real locomotion gears (WALK/RUN/SPRINT), TAE-accurate Roll i-frames & distance,
## Serpent-Hunter Attack beam damage on Rykard, Phase 2 transition, HUD updates, and arena clamps.
## Run: Godot_v4.7.2-stable_win64_console.exe --headless --path dev -s res://tools/test_gameplay_e2e.gd

var _passed: int = 0
var _failed: int = 0

func _assert(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", label, (" — " + detail) if detail != "" else "")
	else:
		_failed += 1
		printerr("  [FAIL] ", label, (" — " + detail) if detail != "" else "")

func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame

func _init() -> void:
	print("=== ELDENMINI END-TO-END GAMEPLAY & COMBAT E2E SUITE ===")
	var err := change_scene_to_file("res://scenes/main.tscn")
	_assert("Scene loads cleanly", err == OK)
	if err != OK:
		quit(1)
		return

	await process_frame
	await process_frame
	await _step_physics(2)
	var main := root.get_node("Main")
	var player := main.get_node("Player")
	var boss := main.get_node("Boss")
	var hud := main.get_node("HUD")
	var boss_name_lbl: Label = hud.get_node("BossContainer/BossName")

	# 0. Verify Start Game Menu gates combat cleanly until START GAME is pressed!
	_assert("Game boots on Start Menu with combat paused", hud.start_overlay != null and hud.start_overlay.visible and not player.combat_active and not boss.combat_active)
	hud.start_game(true)
	await _step_physics(2)
	_assert("start_game() dismisses Start Menu & activates Player + Boss combat", not hud.start_overlay.visible and player.combat_active and boss.combat_active)

	# Pause boss attacks while testing player locomotion & roll isolation
	boss.set_physics_process(false)

	# 1. Test WALK (light touch stick < 0.45 -> ~1.9 m/s, State.WALK)
	player.global_position = Vector3(0.0, 0.0, 12.0)
	player.touch_move_vec = Vector2(0.0, -0.30)
	await _step_physics(15) # 0.25s
	var spd_walk: float = Vector2(player.velocity.x, player.velocity.z).length()
	_assert("Light stick triggers State.WALK @ ~1.9 m/s", player.current_state == player.State.WALK and absf(spd_walk - 1.9) < 0.25, "state=%d spd=%.2f" % [player.current_state, spd_walk])

	# 2. Test RUN / Jog (medium stick 0.65 -> ~5.0 m/s, State.RUN)
	player.touch_move_vec = Vector2(0.0, -0.65)
	await _step_physics(15)
	var spd_run: float = Vector2(player.velocity.x, player.velocity.z).length()
	_assert("Normal input triggers State.RUN (Elden Ring Jog) @ ~5.0 m/s", player.current_state == player.State.RUN and absf(spd_run - 5.0) < 0.35, "state=%d spd=%.2f" % [player.current_state, spd_run])

	# 3. Test SPRINT (holding RUN button + stick -> ~7.6 m/s, State.SPRINT + stamina drain)
	var stam_before_sprint: float = player.stamina
	player.touch_move_vec = Vector2(0.0, -0.85)
	player.touch_sprint_held = true
	await _step_physics(20)
	var spd_sprint: float = Vector2(player.velocity.x, player.velocity.z).length()
	_assert("Holding RUN button triggers State.SPRINT @ ~7.6 m/s & drains stamina", player.current_state == player.State.SPRINT and absf(spd_sprint - 7.6) < 0.4 and player.stamina < stam_before_sprint - 1.0, "state=%d spd=%.2f stam=%.1f->%.1f" % [player.current_state, spd_sprint, stam_before_sprint, player.stamina])

	# Return to IDLE
	player.touch_sprint_held = false
	player.touch_move_vec = Vector2.ZERO
	await _step_physics(15)
	_assert("Releasing input returns cleanly to State.IDLE", player.current_state == player.State.IDLE)

	# 4. Test ROLL (TAE a000_027100: 0.4333s i-frames + ~4.34m travel!)
	player.hp = 100.0
	player.stamina = 100.0
	player.global_position = Vector3(0.0, 0.0, 14.0)
	var roll_start: Vector3 = player.global_position
	player.trigger_dodge()
	_assert("trigger_dodge() enters State.ROLL & spends 25 stamina", player.current_state == player.State.ROLL and absf(player.stamina - 75.0) < 0.1, "state=%d stam=%.1f" % [player.current_state, player.stamina])

	# At 0.20s (12 ticks @ 60Hz) — INSIDE real TAE i-frames (0.000 -> 0.4333s)
	await _step_physics(12)
	player.take_damage(35.0)
	_assert("Roll TAE i-frames (0.20s < 0.433s) block incoming damage", absf(player.hp - 100.0) < 0.01, "hp=%.1f" % player.hp)

	# Advance to 0.52s (19 more ticks -> total 31 ticks = 0.517s > 0.4333s) — AFTER i-frames expire
	await _step_physics(19)
	player.take_damage(15.0)
	_assert("After TAE i-frames expire (0.52s > 0.433s), player takes damage", absf(player.hp - 85.0) < 0.01, "hp=%.1f" % player.hp)

	# Finish roll (16 more ticks -> ~0.78s > 0.72s dodge_duration)
	await _step_physics(16)
	var roll_dist: float = roll_start.distance_to(player.global_position)
	_assert("Roll finishes back in IDLE & matches real Elden Ring ~4.34m distance", player.current_state == player.State.IDLE and roll_dist >= 3.6 and roll_dist <= 4.9, "state=%d dist=%.2fm" % [player.current_state, roll_dist])

	# 4b. Test JUMP (a000_026001 + a000_026020): lifts to ~1.47m apex, vaults ground shockwaves, lands cleanly!
	player.hp = 100.0
	player.stamina = 100.0
	player.global_position = Vector3(0.0, 0.0, 10.0)
	player.trigger_jump()
	_assert("trigger_jump() enters State.JUMP & spends 12 stamina", player.current_state == player.State.JUMP and absf(player.stamina - 88.0) < 0.1, "state=%d stam=%.1f" % [player.current_state, player.stamina])
	# Step 20 ticks (~0.33s) -> near real Elden Ring NewJump apex (~1.17m-1.25m!)
	await _step_physics(20)
	var apex_y: float = player.global_position.y
	_assert("Jump reaches real Elden Ring NewJump apex (~1.05m-1.35m)", apex_y >= 1.05 and apex_y <= 1.35, "apex_y=%.2fm" % apex_y)
	# Verify airborne jump vaults over a ground SHOCKWAVE with 0 damage!
	var wave := Area3D.new()
	wave.set_script(preload("res://scripts/boss_projectile.gd"))
	wave.kind = wave.Kind.SHOCKWAVE
	wave.damage = 25.0
	main.add_child(wave)
	wave._on_body_entered(player)
	wave.queue_free()
	_assert("Airborne Jump cleanly clears Rykard ground shockwave (0 dmg)", absf(player.hp - 100.0) < 0.01, "hp=%.1f" % player.hp)
	# Finish descent + soft landing (36 ticks = 0.60s)
	await _step_physics(36)
	_assert("Jump lands cleanly at y=0.0 back in State.IDLE", player.current_state == player.State.IDLE and absf(player.global_position.y) < 0.02, "state=%d y=%.2f" % [player.current_state, player.global_position.y])

	# 5a. Test Standard Close-Range Melee ATTACK (whiffs at far range, hits at close range!)
	player.stamina = 100.0
	player.global_position = Vector3(0.0, 0.0, 0.0) # 20m away from Rykard -> too far for melee!
	boss.global_position = Vector3(0.0, 0.0, -20.0)
	var boss_hp_far: float = boss.hp
	player.trigger_attack()
	_assert("trigger_attack() enters State.ATTACK & spends 16 stamina", player.current_state == player.State.ATTACK and absf(player.stamina - 84.0) < 0.1)
	await _step_physics(60) # 1.0s
	_assert("Standard melee attack whiffs from far range (20m > 8.5m)", absf(boss.hp - boss_hp_far) < 0.01, "boss_hp=%.1f" % boss.hp)

	# Close in to 6.5m and land standard melee thrust!
	player.stamina = 100.0
	player._attack_cooldown = 0.0
	player.global_position = Vector3(0.0, 0.0, -13.5) # 6.5m from Rykard
	var boss_hp_close: float = boss.hp
	player.trigger_attack()
	await _step_physics(60)
	_assert("Standard melee attack hits Rykard at close range (6.5m)", boss.hp < boss_hp_close - 50.0, "boss_hp=%.1f -> %.1f" % [boss_hp_close, boss.hp])

	# 5b. Test Special Great-Serpent Hunt (a789_040000): spear-attached colossal wind-lance (NOT flying projectile!)
	player.stamina = 100.0
	player._attack_cooldown = 0.0
	player.global_position = Vector3(0.0, 0.0, 2.0) # 22m from Rykard!
	var boss_hp_spec: float = boss.hp
	player.trigger_special_attack()
	_assert("trigger_special_attack() enters State.SPECIAL_ATTACK & spends 35 stamina", player.current_state == player.State.SPECIAL_ATTACK and absf(player.stamina - 65.0) < 0.1)

	# Step 0.50s (30 ticks): lance forms directly as a child of WeaponPivot (NOT a detached projectile in Main!)
	await _step_physics(30)
	var attached_lance: Node = player.weapon_pivot.get_node_or_null("GreatSerpentHuntLance")
	_assert("Great-Serpent Hunt wind-lance attaches to spear (WeaponPivot), not flying projectile", attached_lance != null and attached_lance.get_parent() == player.weapon_pivot)

	# Finish full Great-Serpent Hunt a788_040000 @ 1.15x (165 more ticks = ~2.75s -> total ~3.25s > 3.00s)
	await _step_physics(165)
	_assert("Great-Serpent Hunt lance hits Rykard from 22m & dissipates off spear", boss.hp <= boss_hp_spec - 200.0 and player.weapon_pivot.get_node_or_null("GreatSerpentHuntLance") == null and player.current_state == player.State.IDLE, "boss_hp=%.1f -> %.1f state=%d" % [boss_hp_spec, boss.hp, player.current_state])

	# 6. Test Boss Phase 2 In-Game Cinematic, Skip & Blasphemous Blade Reveal
	_assert("Phase 1 keeps Blasphemous Blade hidden before transition", not boss.is_blasphemous_blade_visible())
	boss.take_damage(boss.max_hp * 0.50)
	await _step_physics(2)
	_assert("Boss enters Phase 2 & triggers PHASE2_CINEMATIC below 55% HP", boss.phase == 2 and boss.state == boss.State.PHASE2_CINEMATIC, "phase=%d state=%d hp=%.1f" % [boss.phase, boss.state, boss.hp])
	_assert("Phase 2 cinematic shows letterbox overlay & pauses player safely", hud.cinematic_overlay != null and hud.cinematic_overlay.visible and not player.combat_active)
	hud.skip_cinematic()
	await _step_physics(2)
	_assert("Skipping cinematic reveals Blasphemous Blade, restores player combat & updates HUD to RYKARD", not hud.cinematic_overlay.visible and player.combat_active and boss.is_blasphemous_blade_visible() and boss.state == boss.State.IDLE and boss_name_lbl.text.to_upper().contains("RYKARD"), "blade=%s state=%d label=%s" % [str(boss.is_blasphemous_blade_visible()), boss.state, boss_name_lbl.text])

	# 7. Test Arena Clamping (Player <= 40.0m, Boss <= 34.0m)
	boss.set_physics_process(true)
	player.global_position = Vector3(60.0, 0.0, 0.0)
	boss.global_position = Vector3(-55.0, 0.0, 0.0)
	await _step_physics(2)
	var p_rad: float = Vector2(player.global_position.x, player.global_position.z).length()
	var b_rad: float = Vector2(boss.global_position.x, boss.global_position.z).length()
	_assert("Arena clamps keep Player (<=40.1m) & Boss (<=34.1m) out of lava", p_rad <= 40.1 and b_rad <= 34.1, "player_r=%.1f boss_r=%.1f" % [p_rad, b_rad])

	print("=== E2E SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
