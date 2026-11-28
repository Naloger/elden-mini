extends SceneTree
## Data-Driven Multi-Frame Vulkan Visual QA Harness for EldenMini
## Reads scenarios from res://docs/VisualQA/scenarios.json, renders single views AND stitched
## 2x2 / 3x2 animation filmstrips (contact sheets), and emits visual_qa_report.md.
##
## Run ALL scenarios:
##   Godot_v4.7.2-stable_win64_console.exe --path dev -s res://tools/capture_visual_qa.gd
## Run ONE scenario:
##   Godot_v4.7.2-stable_win64_console.exe --path dev -s res://tools/capture_visual_qa.gd -- --scenario=05_roll_progression

const SCENARIOS_PATH := "res://docs/VisualQA/scenarios.json"

var _main: Node3D
var _player: CharacterBody3D
var _boss: CharacterBody3D
var _hud: CanvasLayer
var _cam: Camera3D
var _player_ap: AnimationPlayer
var _boss_ap: AnimationPlayer
var _default_player_pos: Vector3
var _default_boss_pos: Vector3

func _vec3(arr: Array, fallback: Vector3 = Vector3.ZERO) -> Vector3:
	if arr.size() >= 3:
		return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
	return fallback

func _clear_temp_vfx() -> void:
	if _player and _player.has_method("_clear_spear_lance"):
		_player._clear_spear_lance()
	for c in _main.get_children():
		if c is Area3D:
			c.queue_free()

func _reset_scene_state() -> void:
	_clear_temp_vfx()
	_player.global_position = _default_player_pos
	var visual: Node3D = _player.get_node("Visual")
	visual.rotation = Vector3.ZERO
	_boss.global_position = _default_boss_pos
	_boss.rotation = Vector3.ZERO
	_boss.scale = Vector3.ONE
	_boss.visible = true
	if _boss.has_method("set_phase_visuals"):
		_boss.set_phase_visuals(1)

	# Reset HUD to clean full-bar combat defaults (dismiss Start Menu unless hud_preset == "start_menu")
	if _hud:
		if _hud.has_method("hide_cinematic_preview"):
			_hud.hide_cinematic_preview()
		_hud.start_game(true)
		_hud.end_overlay.visible = false
		_hud.player_hp_bar.max_value = 100.0
		_hud.player_hp_bar.value = 100.0
		_hud.player_stam_bar.max_value = 100.0
		_hud.player_stam_bar.value = 100.0
		_hud.boss_hp_bar.max_value = 1800.0
		_hud.boss_hp_bar.value = 1800.0
		_hud.boss_name_label.text = "GOD-DEVOURING SERPENT"
		if _hud._player_hp_trail:
			_hud._player_hp_trail.max_value = 100.0
			_hud._player_hp_trail.value = 100.0
		if _hud._boss_hp_trail:
			_hud._boss_hp_trail.max_value = 1800.0
			_hud._boss_hp_trail.value = 1800.0

func _spawn_frozen_spear_lance(elapsed: float) -> void:
	var lance: Node3D = _player.spawn_spear_lance()
	if lance:
		lance.set_physics_process(false)
		lance.set_lance_progress(elapsed)
		# Freeze shader UV scroll for 100% deterministic pixel diffing
		if lance._lance_mat:
			lance._lance_mat.set_shader_parameter("scroll_speed", 0.0)
		if lance._cone_mat:
			lance._cone_mat.set_shader_parameter("scroll_speed", 0.0)

func _apply_vfx_preset(preset: String) -> void:
	match preset:
		"serpent_lance_charge":
			_spawn_frozen_spear_lance(0.90)
		"serpent_lance_surge":
			_spawn_frozen_spear_lance(1.55)
		"serpent_lance_peak", "serpent_lance":
			_spawn_frozen_spear_lance(1.98)
		"serpent_lance_fade":
			_spawn_frozen_spear_lance(2.40)
		"rykard_shockwave":
			_boss._lunge_dir = Vector3(0.0, 0.0, 1.0)
			_boss._spawn_shockwave()
			for c in _main.get_children():
				if c is Area3D:
					c.set_physics_process(false)
					c.scale = Vector3(3.2, 1.0, 3.2)
		"rykard_flames":
			_boss._lunge_dir = Vector3(0.0, 0.0, 1.0)
			_boss._spawn_flame_pillar(Vector3(-3.6, 0.0, -7.5))
			_boss._spawn_flame_pillar(Vector3(0.0, 0.0, -5.0))
			_boss._spawn_flame_pillar(Vector3(3.6, 0.0, -7.5))
			for c in _main.get_children():
				if c is Area3D:
					c.set_physics_process(false)
		"rykard_skulls_lava":
			_boss._lunge_dir = Vector3(0.0, 0.0, 1.0)
			_boss._spawn_rancor_skulls(3)
			_boss._spawn_magma_spit(3)
			var skull_i := 0
			var lava_i := 0
			for c in _main.get_children():
				if c is Area3D and c.get_node_or_null("RancorSkull"):
					c.set_physics_process(false)
					c.global_position = Vector3(-2.0 + float(skull_i) * 2.0, 2.6, -4.5)
					c.look_at(Vector3(0.0, 2.4, 3.0), Vector3.UP)
					skull_i += 1
				elif c is Area3D and c.get_node_or_null("LavaChunk"):
					c.set_physics_process(false)
					c.global_position = Vector3(-1.8 + float(lava_i) * 1.8, 1.05, -2.8)
					lava_i += 1

func _apply_hud_preset(preset: String) -> void:
	if not _hud:
		return
	match preset:
		"low_hp":
			_hud.player_hp_bar.value = 32.0
			if _hud._player_hp_trail:
				_hud._player_hp_trail.value = 68.0 # Show golden delayed damage trail!
			_hud.player_stam_bar.value = 42.0
			_hud.boss_hp_bar.value = 1280.0
			if _hud._boss_hp_trail:
				_hud._boss_hp_trail.value = 1520.0
		"phase2":
			_hud.boss_hp_bar.value = 820.0
			if _hud._boss_hp_trail:
				_hud._boss_hp_trail.value = 1040.0
			_hud.boss_name_label.text = "RYKARD, LORD OF BLASPHEMY"
		"you_died":
			_hud.player_hp_bar.value = 0.0
			_hud.end_label.text = "YOU DIED"
			_hud.end_label.modulate = Color(0.85, 0.12, 0.12)
			_hud.end_overlay.visible = true
		"demigod_felled":
			_hud.boss_hp_bar.value = 0.0
			_hud.end_label.text = "DEMIGOD FELLED"
			_hud.end_label.modulate = Color(0.95, 0.82, 0.35)
			_hud.end_overlay.visible = true
		"start_menu":
			_hud.show_start_menu()
		"phase2_cinematic":
			_hud.show_cinematic_preview("\"Together, we will devour the very gods!\"", true)

func _stitch_contact_sheet(images: Array[Image], cols: int, rows: int) -> Image:
	if images.size() == 1 and cols == 1 and rows == 1:
		return images[0]
	var tile_w: int = 640
	var tile_h: int = 360
	var border: int = 4
	var sheet_w: int = cols * tile_w + (cols - 1) * border
	var sheet_h: int = rows * tile_h + (rows - 1) * border
	var sheet := Image.create(sheet_w, sheet_h, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.08, 0.06, 0.05, 1.0))

	for idx in range(min(images.size(), cols * rows)):
		var tile := images[idx].duplicate() as Image
		tile.convert(Image.FORMAT_RGBA8)
		tile.resize(tile_w, tile_h, Image.INTERPOLATE_BILINEAR)
		var cx: int = idx % cols
		var cy: int = idx / cols
		var dst := Vector2i(cx * (tile_w + border), cy * (tile_h + border))
		sheet.blit_rect(tile, Rect2i(0, 0, tile_w, tile_h), dst)
	return sheet

func _init() -> void:
	seed(42)

	# Parse optional --scenario=<id> filter
	var filter_id := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scenario="):
			filter_id = a.substr("--scenario=".length())

	var json_text := FileAccess.get_file_as_string(SCENARIOS_PATH)
	var parsed = JSON.parse_string(json_text)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("scenarios"):
		printerr("[FAIL] Could not parse ", SCENARIOS_PATH)
		quit(1)
		return

	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	await process_frame
	await process_frame

	_main = root.get_node("Main")
	_player = _main.get_node("Player")
	_boss = _main.get_node("Boss")
	_hud = _main.get_node("HUD")
	_cam = _main.get_node("BossCamera")
	_player_ap = _player.get_node("Visual").find_child("AnimationPlayer", true, false)
	_boss_ap = _boss.find_child("BossAnimPlayer", true, false)
	_default_player_pos = _player.global_position
	_default_boss_pos = _boss.global_position

	# Freeze non-deterministic runtime processes so captures are 100% deterministic
	_cam.set_physics_process(false)
	_boss.set_physics_process(false)
	_player.set_physics_process(false)
	_hud.set_process(false)
	var embers: GPUParticles3D = _main.get_node_or_null("Arena/Embers")
	if embers:
		embers.emitting = false
		embers.visible = false
	var lava_ring: MeshInstance3D = _main.get_node_or_null("Arena/LavaRing")
	if lava_ring and lava_ring.get_surface_override_material(0) is ShaderMaterial:
		(lava_ring.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("speed", 0.0)
	var world_env: WorldEnvironment = _main.get_node_or_null("WorldEnvironment")
	if world_env and world_env.environment and world_env.environment.sky and world_env.environment.sky.sky_material is ShaderMaterial:
		(world_env.environment.sky.sky_material as ShaderMaterial).set_shader_parameter("cloud_speed", 0.0)

	var out_dir := ProjectSettings.globalize_path(str(parsed.get("output_dir", "res://.agents/artifacts/visual_qa")))
	DirAccess.make_dir_recursive_absolute(out_dir)

	# When running full suite (no filter), purge stale PNGs so visual_diff_gate sees exact current scenario set
	if filter_id == "":
		var da := DirAccess.open(out_dir)
		if da:
			da.list_dir_begin()
			var fn := da.get_next()
			while fn != "":
				if not da.current_is_dir() and fn.ends_with(".png"):
					DirAccess.remove_absolute(out_dir + "/" + fn)
				fn = da.get_next()
			da.list_dir_end()

	var report_lines: PackedStringArray = [
		"# EldenMini Automated Visual QA Report",
		"",
		"Generated from `docs/VisualQA/scenarios.json` via `tools/capture_visual_qa.gd`.",
		""
	]

	var scenarios: Array = parsed["scenarios"]
	var captured_count := 0
	var total_frames := 0

	for sc in scenarios:
		var sid: String = str(sc["id"])
		if filter_id != "" and sid != filter_id:
			continue

		var title: String = str(sc.get("title", sid))
		var grid: Array = sc.get("grid", [1, 1])
		var cols: int = int(grid[0])
		var rows: int = int(grid[1])
		var frames: Array = sc.get("frames", [])
		var frame_imgs: Array[Image] = []

		for f in frames:
			_reset_scene_state()
			await process_frame

			if f.has("player_pos"):
				_player.global_position = _vec3(f["player_pos"], _default_player_pos)
			if f.has("boss_pos"):
				_boss.global_position = _vec3(f["boss_pos"], _default_boss_pos)

			var p_anim: String = str(f.get("player_anim", "idle"))
			var p_time: float = float(f.get("player_time", 0.0))
			if _player_ap and _player_ap.has_animation(p_anim):
				_player_ap.play(p_anim, 0.0)
				_player_ap.seek(p_time, true)
				_player_ap.pause()

			var b_phase: int = int(f.get("boss_phase", 1))
			if _boss.has_method("set_phase_visuals"):
				_boss.set_phase_visuals(b_phase)

			var b_anim: String = str(f.get("boss_anim", "idle"))
			var b_time: float = float(f.get("boss_time", 0.0))
			if _boss_ap and _boss_ap.has_animation(b_anim):
				_boss_ap.play(b_anim, 0.0)
				_boss_ap.seek(b_time, true)
				_boss_ap.pause()

			if f.has("vfx_preset"):
				_apply_vfx_preset(str(f["vfx_preset"]))
			if f.has("hud_preset"):
				_apply_hud_preset(str(f["hud_preset"]))

			await process_frame

			var cam_mode: String = str(f.get("cam_mode", "player_rel"))
			var ppos: Vector3 = _player.global_position
			var cpos := _vec3(f.get("cam_pos", [0.0, 4.4, 7.6]))
			if cam_mode == "boss_cinematic_t" and _cam.has_method("_apply_cinematic_pose"):
				_cam._apply_cinematic_pose(float(f.get("cinematic_t", 4.8)), 0.016, true)
			elif cam_mode == "boss_sword_closeup" and _boss.has_method("get_cinematic_focus_points"):
				var pts: Dictionary = _boss.get_cinematic_focus_points()
				var hand_p: Vector3 = pts["hand_r"]
				var sw_p: Vector3 = pts["sword"]
				var mid: Vector3 = hand_p.lerp(sw_p, 0.5)
				_cam.global_position = mid + cpos
				_cam.look_at(mid + Vector3(0.0, 0.8, 0.0), Vector3.UP)
			elif cam_mode == "player_rel":
				_cam.global_position = ppos + cpos
				if f.has("cam_look_world"):
					_cam.look_at(_vec3(f["cam_look_world"]), Vector3.UP)
				elif f.has("cam_look_rel"):
					_cam.look_at(ppos + _vec3(f["cam_look_rel"]), Vector3.UP)
				else:
					_cam.look_at(ppos + Vector3(0.0, 1.0, 0.0), Vector3.UP)
			else:
				_cam.global_position = cpos
				if f.has("cam_look_world"):
					_cam.look_at(_vec3(f["cam_look_world"]), Vector3.UP)
				elif f.has("cam_look_rel"):
					_cam.look_at(ppos + _vec3(f["cam_look_rel"]), Vector3.UP)
				else:
					_cam.look_at(ppos + Vector3(0.0, 1.0, 0.0), Vector3.UP)

			await process_frame
			await RenderingServer.frame_post_draw
			frame_imgs.append(root.get_viewport().get_texture().get_image())
			total_frames += 1

		if not frame_imgs.is_empty():
			var final_img := _stitch_contact_sheet(frame_imgs, cols, rows)
			var out_png := out_dir + "/" + sid + ".png"
			final_img.save_png(out_png)
			captured_count += 1
			print("  [SHOT %dx%d] %s.png (%dx%d, %d frames)" % [cols, rows, sid, final_img.get_width(), final_img.get_height(), frame_imgs.size()])

			report_lines.append("## %s — %s" % [sid, title])
			report_lines.append("- **Image:** `%s.png` (`%dx%d` grid, %d frames)" % [sid, cols, rows, frame_imgs.size()])
			var frame_labels: PackedStringArray = []
			for fi in range(frames.size()):
				frame_labels.append("%d: %s" % [fi + 1, str(frames[fi].get("label", "Frame"))])
			report_lines.append("- **Panels:** " + " | ".join(frame_labels))
			for chk in sc.get("checklist", []):
				report_lines.append("- [ ] " + str(chk))
			report_lines.append("")

	var rep := FileAccess.open(out_dir + "/visual_qa_report.md", FileAccess.WRITE)
	if rep:
		rep.store_string("\n".join(report_lines))
		rep.close()

	print("Captured %d scenarios (%d total frames) -> %s" % [captured_count, total_frames, out_dir])
	quit(0)
