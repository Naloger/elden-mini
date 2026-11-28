extends SceneTree
## Standardized Vulkan Visual QA Screenshot Harness for EldenMini (AI & Human Review)
## Run (NON-headless so Vulkan renders!):
##   Godot_v4.7.2-stable_win64_console.exe --path dev -s res://tools/capture_visual_qa.gd
## Saves PNGs to dev/.agents/artifacts/visual_qa/ (gitignored!).

func _init() -> void:
	seed(42)
	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	await process_frame
	await process_frame

	var out_dir := ProjectSettings.globalize_path("res://.agents/artifacts/visual_qa")
	DirAccess.make_dir_recursive_absolute(out_dir)

	var main := root.get_node("Main")
	var player := main.get_node("Player")
	var boss := main.get_node("Boss")
	var visual: Node3D = player.get_node("Visual")
	var ap: AnimationPlayer = visual.find_child("AnimationPlayer", true, false)
	var cam: Camera3D = main.get_node("BossCamera")
	var ppos: Vector3 = player.global_position

	# Make visual QA capture 100% deterministic across runs (freeze non-deterministic time/particles/camera lerp)
	cam.set_physics_process(false)
	boss.set_physics_process(false)
	var boss_ap: AnimationPlayer = boss.find_child("BossAnimPlayer", true, false)
	if boss_ap and boss_ap.has_animation("idle"):
		boss_ap.play("idle", 0.0)
		boss_ap.seek(0.0, true)
		boss_ap.pause()
	var embers: GPUParticles3D = main.get_node_or_null("Arena/Embers")
	if embers:
		embers.emitting = false
		embers.visible = false
	var lava_ring: MeshInstance3D = main.get_node_or_null("Arena/LavaRing")
	if lava_ring and lava_ring.get_surface_override_material(0) is ShaderMaterial:
		(lava_ring.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("speed", 0.0)
	var world_env: WorldEnvironment = main.get_node_or_null("WorldEnvironment")
	if world_env and world_env.environment and world_env.environment.sky and world_env.environment.sky.sky_material is ShaderMaterial:
		(world_env.environment.sky.sky_material as ShaderMaterial).set_shader_parameter("cloud_speed", 0.0)

	# 1. Deterministic gameplay view (skybox, cavern dome, Rykard, Crucible Knight, HUD)
	ap.play("idle", 0.0)
	ap.seek(0.0, true)
	ap.pause()
	cam.global_position = ppos + Vector3(0.0, 4.4, 7.6)
	cam.look_at(Vector3(0.0, 2.0, -14.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/01_gameplay.png")

	# 2. Wide skybox & cavern ceiling check (looking slightly up toward Rykard & caldera sky)
	cam.global_position = ppos + Vector3(0.0, 3.2, 8.0)
	cam.look_at(Vector3(0.0, 12.0, -24.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/02_sky_cavern.png")

	# 3. Close-up behind-right 3/4 view (Idle)
	ap.play("idle", 0.0)
	ap.seek(0.0, true)
	ap.pause()
	cam.global_position = ppos + Vector3(1.6, 1.5, 2.3)
	cam.look_at(ppos + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/03_idle_back.png")

	# 4. Close-up front-left 3/4 view (Idle — shield upright, toes forward, armor textures)
	cam.global_position = ppos + Vector3(-1.7, 1.4, -2.5)
	cam.look_at(ppos + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/04_idle_front.png")

	# 5. Real Elden Ring Jog/Run (a000_020100)
	ap.play("run", 0.0)
	ap.seek(0.25, true)
	ap.pause()
	cam.global_position = ppos + Vector3(2.3, 1.3, 0.5)
	cam.look_at(ppos + Vector3(0.0, 0.9, 0.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/05_run_jog.png")

	# 6. Real Elden Ring Sprint (a000_020210)
	ap.play("sprint", 0.0)
	ap.seek(0.20, true)
	ap.pause()
	cam.global_position = ppos + Vector3(2.3, 1.3, 0.5)
	cam.look_at(ppos + Vector3(0.0, 0.9, 0.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/06_sprint.png")

	# 7. Real Elden Ring 360-deg Medium Roll (a000_027100 @ 0.40s)
	ap.play("roll", 0.0)
	ap.seek(0.40, true)
	ap.pause()
	cam.global_position = ppos + Vector3(2.4, 1.3, 0.4)
	cam.look_at(ppos + Vector3(0.0, 0.8, 0.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/07_roll.png")

	# 8. Real Elden Ring Great Spear R1 Thrust + Real Serpent-Hunter Spectral Wind-Lance VFX!
	ap.play("attack", 0.0)
	ap.seek(0.78, true)
	ap.pause()
	player._spawn_serpent_beam(Vector3(0.0, 0.04, -1.0).normalized())
	cam.global_position = ppos + Vector3(3.8, 2.0, 1.4)
	cam.look_at(ppos + Vector3(0.0, 1.2, -4.5), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/08_attack.png")

	# Clean up Shot 8 Serpent-Hunter beam before Shot 9
	for c in main.get_children():
		if c is Area3D:
			c.queue_free()
	await process_frame

	# 9. Real Elden Ring Rykard Lava Chunks, Magma Crown & Flaming Rancor Skulls VFX showcase!
	boss.global_position = Vector3(0.0, 0.0, -14.0)
	boss._lunge_dir = Vector3(0.0, 0.0, 1.0)
	boss._spawn_flame_pillar(Vector3(-3.8, 0.0, -7.5))
	boss._spawn_flame_pillar(Vector3(3.8, 0.0, -7.5))
	boss._spawn_rancor_skulls(3)
	boss._spawn_magma_spit(3)
	# Position spawned skulls & chunks cleanly in frame so every real Elden Ring mesh is visible
	var skull_i := 0
	var lava_i := 0
	for c in main.get_children():
		if c is Area3D and c.get_node_or_null("RancorSkull"):
			c.set_physics_process(false)
			c.global_position = Vector3(-1.8 + float(skull_i) * 1.8, 2.6, -4.5)
			c.look_at(Vector3(0.0, 2.4, 3.0), Vector3.UP)
			skull_i += 1
		elif c is Area3D and c.get_node_or_null("LavaChunk"):
			c.set_physics_process(false)
			c.global_position = Vector3(-1.6 + float(lava_i) * 1.6, 1.05, -2.8)
			lava_i += 1
	cam.global_position = Vector3(0.0, 3.0, 2.8)
	cam.look_at(Vector3(0.0, 2.0, -8.0), Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir + "/09_rykard_vfx.png")

	print("Saved 9 Visual QA screenshots to: ", out_dir)
	quit()
