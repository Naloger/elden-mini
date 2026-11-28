extends CharacterBody3D

signal hp_changed(current: float, max_hp: float)
signal stamina_changed(current: float, max_stamina: float)
signal died

enum State {
	IDLE,
	WALK,
	RUN,
	SPRINT,
	ROLL,
	ATTACK,
	SPECIAL_ATTACK,
	JUMP
}

# Tuned 1:1 from real Elden Ring c0000 Havok root motion (measured from a000_020000 / 020100 / 020210 / 027100):
@export var walk_speed: float = 1.9         # a000_020000 native = 1.88 m/s (Alt+WASD or light stick < 0.45)
@export var move_speed: float = 5.0         # a000_020100 native = 5.01 m/s (default Elden Ring jog/run)
@export var sprint_speed: float = 7.6       # a000_020210 native = 7.56 m/s (Shift+WASD or holding RUN button)
@export var dodge_duration: float = 0.72    # a000_027100 native 1.0x cancel window (0.43s i-frames, 4.34m total distance)
@export var dodge_stamina_cost: float = 25.0
@export var jump_velocity: float = 7.2      # Measured 1:1 from Elden Ring a000_202000/202020 Master.z (+1.17m apex, 0.66s air time!)
@export var jump_gravity: float = 21.8
@export var jump_stamina_cost: float = 12.0
@export var sprint_stamina_per_sec: float = 12.0
@export var attack_stamina_cost: float = 16.0
@export var special_stamina_cost: float = 35.0
@export var melee_attack_range: float = 8.5  # Close-range Great Spear R1 reach (requires getting right up to Rykard!)
@export var melee_attack_damage: float = 75.0
@export var special_lance_range: float = 34.0 # Colossal spear-attached Great-Serpent Hunt wind-lance reach!
@export var special_hit1_damage: float = 70.0
@export var special_hit2_damage: float = 160.0
@export var max_hp: float = 100.0
@export var max_stamina: float = 100.0
@export var arena_radius: float = 20.5
@export var boss_path: NodePath

var current_state: State = State.IDLE
var hp: float = 100.0
var stamina: float = 100.0
var touch_move_vec: Vector2 = Vector2.ZERO
var touch_sprint_held: bool = false
var combat_active: bool = false # Paused while Start Game title menu is open!

var _state_timer: float = 0.0
var _roll_elapsed: float = 0.0
var _attack_elapsed: float = 0.0
var _jump_elapsed: float = 0.0
var _jump_land_timer: float = 0.0
var _jump_horiz_vel: Vector3 = Vector3.ZERO
var _attack_cooldown: float = 0.0
var _stamina_regen_delay: float = 0.0
var _dodge_dir: Vector3 = Vector3.FORWARD
var _invulnerable: bool = false
var _dead: bool = false
var _boss: Node3D = null
var _anim_players: Array[AnimationPlayer] = []
var _current_anim: String = ""

var _melee_hit_done: bool = false
var _special_lance_spawned: bool = false
var _special_hit1_done: bool = false
var _special_hit2_done: bool = false
var _active_spear_lance: Node3D = null

@onready var visual: Node3D = $Visual
@onready var weapon_pivot: Node3D = $Visual/WeaponPivot
@onready var shield_pivot: Node3D = $Visual/ShieldPivot

const LANCE_SCRIPT := preload("res://scripts/serpent_beam.gd")
# Empirically aligned on true anatomical R_Weapon (+X Right Hand) in real Elden Ring c0000 idle (a000_000000)
# serpent_hunter.glb local +Z is blade tip (+1.76m), aimed forward & gently upward (+0.06, +0.28, -0.96)
const WEAPON_REST_BASIS := Basis(
	Vector3(0.144317, -0.953806, -0.263490),
	Vector3(0.868875, 0.249569, -0.427519),
	Vector3(0.473529, -0.167242, 0.864755)
)
# Empirically aligned on true anatomical L_Weapon (-X Left Hand) in real Elden Ring c0000 idle (a000_000000)
# crucible_shield.glb local +Y is front face/horn, local +Z is tall vertical axis (1.02m) -> upright facing forward-left (-0.48, +0.04, -0.88)
const SHIELD_REST_BASIS := Basis(
	Vector3(0.089599, -0.514702, -0.852674),
	Vector3(-0.194558, 0.830579, -0.521810),
	Vector3(0.976790, 0.212648, -0.025720)
)

func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	stamina = max_stamina
	if boss_path != NodePath():
		_boss = get_node_or_null(boss_path)
	_setup_player_real_anims()
	_attach_equipment_to_hands()
	emit_signal("hp_changed", hp, max_hp)
	emit_signal("stamina_changed", stamina, max_stamina)
	change_state(State.IDLE, true)

func _setup_player_real_anims() -> void:
	var ap := _find_ap(visual)
	if not ap:
		return
	for cname in ["idle", "walk", "run", "sprint", "roll", "attack", "special_attack", "jump", "jump_run", "jump_land"]:
		if ap.has_animation(cname):
			var anim := ap.get_animation(cname)
			anim.loop_mode = Animation.LOOP_LINEAR if cname in ["idle", "walk", "run", "sprint"] else Animation.LOOP_NONE
	_anim_players = [ap]

func _attach_equipment_to_hands() -> void:
	var sk := _find_skeleton(visual)
	if not sk:
		return
	# X-reflected right-handed c0000 skeleton: true anatomical R_Weapon (+X Right Hand) & L_Weapon (-X Left Hand)
	var right_hand_bone := "R_Weapon" if sk.find_bone("R_Weapon") != -1 else "R_Hand"
	if sk.find_bone(right_hand_bone) != -1 and weapon_pivot:
		var ba_r := BoneAttachment3D.new()
		ba_r.name = "RightWeaponAttachment"
		ba_r.bone_name = right_hand_bone
		sk.add_child(ba_r)
		weapon_pivot.reparent(ba_r, false)
		weapon_pivot.transform = Transform3D(WEAPON_REST_BASIS.orthonormalized(), Vector3.ZERO)

	var left_hand_bone := "L_Weapon" if sk.find_bone("L_Weapon") != -1 else "L_Hand"
	if sk.find_bone(left_hand_bone) != -1 and shield_pivot:
		var ba_l := BoneAttachment3D.new()
		ba_l.name = "LeftWeaponAttachment"
		ba_l.bone_name = left_hand_bone
		sk.add_child(ba_l)
		shield_pivot.reparent(ba_l, false)
		shield_pivot.transform = Transform3D(SHIELD_REST_BASIS.orthonormalized(), Vector3.ZERO)

func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var res := _find_skeleton(c)
		if res:
			return res
	return null

func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c in n.get_children():
		var res := _find_ap(c)
		if res:
			return res
	return null

func _clear_spear_lance() -> void:
	if _active_spear_lance and is_instance_valid(_active_spear_lance):
		_active_spear_lance.queue_free()
	_active_spear_lance = null

func change_state(new_state: State, force: bool = false) -> void:
	if not force and current_state == new_state:
		return

	# State Exit Logic
	match current_state:
		State.ROLL:
			_invulnerable = false
			visual.rotation.x = 0.0
			visual.position.y = 0.0
		State.SPECIAL_ATTACK:
			_clear_spear_lance()
		State.JUMP:
			velocity.y = 0.0
			global_position.y = 0.0

	current_state = new_state

	# State Enter Logic (all real Elden Ring c0000 animations!)
	match current_state:
		State.IDLE:
			_play_player_anim("idle", false, 1.0)
		State.WALK:
			_play_player_anim("walk", false, 1.0)
		State.RUN:
			_play_player_anim("run", false, 1.0)
		State.SPRINT:
			_play_player_anim("sprint", false, 1.0)
		State.ROLL:
			_invulnerable = true
			_roll_elapsed = 0.0
			_state_timer = dodge_duration
			_play_player_anim("roll", true, 1.0)
		State.ATTACK:
			_attack_elapsed = 0.0
			_melee_hit_done = false
			_state_timer = 0.92
			_attack_cooldown = 0.95
			_play_player_anim("attack", true, 1.20)
		State.SPECIAL_ATTACK:
			_attack_elapsed = 0.0
			_special_lance_spawned = false
			_special_hit1_done = false
			_special_hit2_done = false
			_state_timer = 3.00 # Real a788_040000 Great-Serpent Hunt cancel window (3.43s / 1.15x)
			_attack_cooldown = 3.05
			var clip_name := "special_attack"
			if _anim_players.is_empty() or not _anim_players[0].has_animation(clip_name):
				clip_name = "attack"
			_play_player_anim(clip_name, true, 1.15)
		State.JUMP:
			_jump_elapsed = 0.0
			_jump_land_timer = 0.0
			velocity.y = jump_velocity
			var j_clip := "jump_run" if _jump_horiz_vel.length() > 1.0 else "jump"
			if _anim_players.is_empty() or not _anim_players[0].has_animation(j_clip):
				j_clip = "jump"
			_play_player_anim(j_clip, true, 1.0)

func _play_player_anim(cname: String, force_restart: bool = false, speed_scale: float = 1.0) -> void:
	if not force_restart and _current_anim == cname:
		return
	if _anim_players.is_empty():
		return
	_current_anim = cname
	for ap in _anim_players:
		if ap.has_animation(cname):
			if force_restart:
				ap.stop()
			ap.play(cname, 0.10, speed_scale)

func _unhandled_input(event: InputEvent) -> void:
	if _dead or not combat_active:
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		trigger_dodge()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_F or event.keycode == KEY_E):
		trigger_jump()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		trigger_attack()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_K:
		trigger_special_attack()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		trigger_attack()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		trigger_special_attack()

func _physics_process(delta: float) -> void:
	if _dead or not combat_active:
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_stamina_regen_delay = maxf(0.0, _stamina_regen_delay - delta)

	if _stamina_regen_delay <= 0.0 and stamina < max_stamina:
		stamina = minf(max_stamina, stamina + 34.0 * delta)
		emit_signal("stamina_changed", stamina, max_stamina)

	# State Machine Update
	match current_state:
		State.ROLL:
			_roll_elapsed += delta
			_state_timer -= delta
			# Real Elden Ring Medium Roll (a000_027100 TAE JumpTable #8): 0.000s -> 0.4333s (13 i-frames @ 30fps) + 4.34m root curve
			_invulnerable = _roll_elapsed < 0.4333
			var roll_spd := _get_real_roll_speed(_roll_elapsed)
			velocity.x = _dodge_dir.x * roll_spd
			velocity.z = _dodge_dir.z * roll_spd
			if _state_timer <= 0.0:
				_transition_after_action()

		State.ATTACK:
			# Close-range Great Spear 1H R1 thrust (a037_030000 @ 1.20x): TAE InvokeAttackBehavior 0.60s / 1.20 = 0.50s
			_attack_elapsed += delta
			_state_timer -= delta
			if not _melee_hit_done and _attack_elapsed >= 0.48:
				_melee_hit_done = true
				_check_melee_spear_hit()
			velocity.x = move_toward(velocity.x, 0.0, 35.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 35.0 * delta)
			if _state_timer <= 0.0:
				_transition_after_action()

		State.SPECIAL_ATTACK:
			# Real Elden Ring Great-Serpent Hunt (a788_040000 @ 1.15x, SwordArt 1188):
			#   FFX 450651/450650: spear-attached wind-lance forms at 0.29s (raw 0.33s), erupts at 1.59s (raw 1.83s), fades by 2.84s!
			#   TAE Hitbox 5900/5950: colossal forward plunge at 2.20s (raw 2.53s -> 2.77s) — ZERO flying projectiles!
			_attack_elapsed += delta
			_state_timer -= delta
			if not _special_lance_spawned and _attack_elapsed >= 0.29:
				_special_lance_spawned = true
				spawn_spear_lance()
			if not _special_hit1_done and _attack_elapsed >= 2.20:
				_special_hit1_done = true
				_check_special_lance_hit(special_hit1_damage + special_hit2_damage, 0.42)
			velocity.x = move_toward(velocity.x, 0.0, 35.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 35.0 * delta)
			if _state_timer <= 0.0:
				_transition_after_action()

		State.JUMP:
			_jump_elapsed += delta
			if _jump_land_timer > 0.0:
				_jump_land_timer -= delta
				velocity.x = move_toward(velocity.x, 0.0, 28.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 28.0 * delta)
				velocity.y = 0.0
				global_position.y = 0.0
				if _jump_land_timer <= 0.0:
					_transition_after_action()
			else:
				velocity.x = _jump_horiz_vel.x
				velocity.z = _jump_horiz_vel.z
				velocity.y -= jump_gravity * delta
				if _jump_elapsed > 0.06 and global_position.y + velocity.y * delta <= 0.0 and velocity.y <= 0.0:
					global_position.y = 0.0
					velocity.y = 0.0
					_jump_land_timer = 0.22
					if not _anim_players.is_empty() and _anim_players[0].has_animation("jump_land"):
						_play_player_anim("jump_land", true, 1.6)

		State.IDLE, State.WALK, State.RUN, State.SPRINT:
			var input_dir := _get_move_input()
			var input_mag := input_dir.length()
			var cam := get_viewport().get_camera_3d()
			var move_dir := Vector3.ZERO

			if input_mag > 0.05:
				if cam:
					var forward := -cam.global_transform.basis.z
					forward.y = 0.0
					forward = forward.normalized()
					var right := cam.global_transform.basis.x
					right.y = 0.0
					right = right.normalized()
					move_dir = (right * input_dir.x + forward * (-input_dir.y)).normalized()
				else:
					move_dir = Vector3(input_dir.x, 0.0, input_dir.y).normalized()

			if move_dir.length() > 0.05:
				var want_sprint := _is_sprint_requested() and stamina > 2.0
				var want_walk := _is_slow_walk_requested(input_mag)
				var cur_speed := move_speed
				var next_state := State.RUN

				if want_sprint:
					cur_speed = sprint_speed
					next_state = State.SPRINT
					stamina = maxf(0.0, stamina - sprint_stamina_per_sec * delta)
					_stamina_regen_delay = 0.45
					emit_signal("stamina_changed", stamina, max_stamina)
				elif want_walk:
					cur_speed = walk_speed
					next_state = State.WALK

				velocity.x = move_dir.x * cur_speed
				velocity.z = move_dir.z * cur_speed

				var target_rot := atan2(-move_dir.x, -move_dir.z)
				visual.rotation.y = lerp_angle(visual.rotation.y, target_rot, 14.0 * delta)
				change_state(next_state)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 30.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 30.0 * delta)

				if _boss and is_instance_valid(_boss):
					var to_boss := (_boss.global_position - global_position)
					to_boss.y = 0.0
					if to_boss.length() > 0.1:
						var lock_rot := atan2(-to_boss.x, -to_boss.z)
						visual.rotation.y = lerp_angle(visual.rotation.y, lock_rot, 5.0 * delta)

				change_state(State.IDLE)

	if current_state != State.JUMP:
		velocity.y = 0.0
		global_position.y = 0.0
	move_and_slide()
	if current_state != State.JUMP and global_position.y < 0.0:
		global_position.y = 0.0

	# Keep inside volcanic arena
	var flat_pos := Vector2(global_position.x, global_position.z)
	if flat_pos.length() > arena_radius:
		flat_pos = flat_pos.normalized() * arena_radius
		global_position.x = flat_pos.x
		global_position.z = flat_pos.y

func _get_real_roll_speed(t: float) -> float:
	# Piecewise root-motion velocity measured directly from Elden Ring a000_027100.hkx (~4.34m total)
	if t < 0.13:
		return 9.2
	elif t < 0.27:
		return 11.2
	elif t < 0.40:
		return 7.0
	elif t < 0.67:
		return 1.9
	return 0.0

func _is_sprint_requested() -> bool:
	return Input.is_key_pressed(KEY_SHIFT) or touch_sprint_held

func _is_slow_walk_requested(input_mag: float) -> bool:
	return Input.is_key_pressed(KEY_ALT) or (touch_move_vec.length() > 0.05 and input_mag < 0.45)

func _transition_after_action() -> void:
	var input_dir := _get_move_input()
	var mag := input_dir.length()
	if mag > 0.05:
		if _is_sprint_requested() and stamina > 2.0:
			change_state(State.SPRINT, true)
		elif _is_slow_walk_requested(mag):
			change_state(State.WALK, true)
		else:
			change_state(State.RUN, true)
	else:
		change_state(State.IDLE, true)

func _get_move_input() -> Vector2:
	var kb := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	if Input.is_key_pressed(KEY_D):
		kb.x += 1.0
	if Input.is_key_pressed(KEY_A):
		kb.x -= 1.0
	if Input.is_key_pressed(KEY_S):
		kb.y += 1.0
	if Input.is_key_pressed(KEY_W):
		kb.y -= 1.0

	var combined := kb + touch_move_vec
	if combined.length() > 1.0:
		combined = combined.normalized()
	return combined

func _face_boss_snap() -> void:
	if _boss and is_instance_valid(_boss):
		var flat := _boss.global_position - global_position
		flat.y = 0.0
		if flat.length() > 0.05:
			var fdir := flat.normalized()
			visual.rotation.y = atan2(-fdir.x, -fdir.z)

func _vibrate_mobile(ms: int) -> void:
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios"):
		Input.vibrate_handheld(ms)

func trigger_dodge() -> void:
	if _dead or not combat_active or current_state in [State.ROLL, State.JUMP] or stamina < dodge_stamina_cost:
		return
	_vibrate_mobile(20)
	stamina -= dodge_stamina_cost
	_stamina_regen_delay = 0.55
	emit_signal("stamina_changed", stamina, max_stamina)

	var input_dir := _get_move_input()
	var cam := get_viewport().get_camera_3d()
	if input_dir.length() > 0.1 and cam:
		var forward := -cam.global_transform.basis.z
		forward.y = 0.0
		var right := cam.global_transform.basis.x
		right.y = 0.0
		_dodge_dir = (right.normalized() * input_dir.x + forward.normalized() * (-input_dir.y)).normalized()
	elif input_dir.length() > 0.1:
		_dodge_dir = Vector3(input_dir.x, 0.0, input_dir.y).normalized()
	else:
		_dodge_dir = -visual.global_transform.basis.z.normalized()

	# Face the roll direction so the knight always rolls forward cleanly
	visual.rotation.y = atan2(-_dodge_dir.x, -_dodge_dir.z)
	change_state(State.ROLL, true)

func trigger_jump() -> void:
	# Authentic Elden Ring Jump (a000_202000/202020/202100): preserves horizontal run/sprint momentum & vaults shockwaves!
	if _dead or not combat_active or current_state in [State.ROLL, State.ATTACK, State.SPECIAL_ATTACK, State.JUMP] or stamina < jump_stamina_cost:
		return
	_vibrate_mobile(18)
	stamina -= jump_stamina_cost
	_stamina_regen_delay = 0.45
	emit_signal("stamina_changed", stamina, max_stamina)

	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	if horiz.length() < 0.2:
		var input_dir := _get_move_input()
		if input_dir.length() > 0.1:
			var cam := get_viewport().get_camera_3d()
			if cam:
				var fwd := -cam.global_transform.basis.z
				fwd.y = 0.0
				var right := cam.global_transform.basis.x
				right.y = 0.0
				horiz = (right.normalized() * input_dir.x + fwd.normalized() * (-input_dir.y)).normalized() * move_speed
			else:
				horiz = Vector3(input_dir.x, 0.0, input_dir.y).normalized() * move_speed
	_jump_horiz_vel = horiz
	if _jump_horiz_vel.length() > 0.2:
		visual.rotation.y = atan2(-_jump_horiz_vel.x, -_jump_horiz_vel.z)
	change_state(State.JUMP, true)

func trigger_attack() -> void:
	# Standard Close-Range Great Spear R1 Thrust (requires getting close to Rykard!)
	if _dead or not combat_active or current_state in [State.ROLL, State.ATTACK, State.SPECIAL_ATTACK, State.JUMP] or _attack_cooldown > 0.0 or stamina < attack_stamina_cost:
		return
	_vibrate_mobile(22)
	stamina -= attack_stamina_cost
	_stamina_regen_delay = 0.55
	emit_signal("stamina_changed", stamina, max_stamina)
	_face_boss_snap()
	change_state(State.ATTACK, true)

func trigger_special_attack() -> void:
	# Great-Serpent Hunt Ash of War (a788_040000): colossal wind-lance attached to the spear!
	if _dead or not combat_active or current_state in [State.ROLL, State.ATTACK, State.SPECIAL_ATTACK, State.JUMP] or _attack_cooldown > 0.0 or stamina < special_stamina_cost:
		return
	_vibrate_mobile(40)
	stamina -= special_stamina_cost
	_stamina_regen_delay = 0.85
	emit_signal("stamina_changed", stamina, max_stamina)
	_face_boss_snap()
	change_state(State.SPECIAL_ATTACK, true)

func spawn_spear_lance() -> Node3D:
	_clear_spear_lance()
	if not weapon_pivot:
		return null
	var lance := Node3D.new()
	lance.name = "GreatSerpentHuntLance"
	lance.set_script(LANCE_SCRIPT)
	weapon_pivot.add_child(lance)
	_active_spear_lance = lance
	return lance

func _check_melee_spear_hit() -> void:
	if not _boss or not is_instance_valid(_boss):
		return
	var to_boss := _boss.global_position - global_position
	to_boss.y = 0.0
	var dist := to_boss.length()
	if dist > melee_attack_range:
		return
	var fwd := -visual.global_transform.basis.z
	fwd.y = 0.0
	if dist > 0.1 and fwd.normalized().dot(to_boss.normalized()) < 0.20:
		return
	if _boss.has_method("take_damage"):
		_boss.take_damage(melee_attack_damage)
	_add_camera_shake(0.14)

func _check_special_lance_hit(dmg: float, shake: float) -> void:
	if not _boss or not is_instance_valid(_boss):
		return
	var to_boss := _boss.global_position - global_position
	to_boss.y = 0.0
	var dist := to_boss.length()
	if dist > special_lance_range:
		return
	var fwd := -visual.global_transform.basis.z
	fwd.y = 0.0
	if dist > 0.1 and fwd.normalized().dot(to_boss.normalized()) < 0.55:
		return
	if _boss.has_method("take_damage"):
		_boss.take_damage(dmg)
	_add_camera_shake(shake)

func _add_camera_shake(amount: float) -> void:
	var cam := get_tree().get_first_node_in_group("boss_camera")
	if cam and cam.has_method("add_shake"):
		cam.add_shake(amount)

func take_damage(amount: float) -> void:
	if _dead or _invulnerable:
		return
	hp = maxf(0.0, hp - amount)
	emit_signal("hp_changed", hp, max_hp)
	if hp <= 0.0:
		_dead = true
		_clear_spear_lance()
		visible = false
		emit_signal("died")
