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
	ATTACK
}

# Tuned 1:1 from real Elden Ring c0000 Havok root motion (measured from a000_020000 / 020100 / 020210 / 027100):
@export var walk_speed: float = 1.9         # a000_020000 native = 1.88 m/s (Alt+WASD or light stick < 0.45)
@export var move_speed: float = 5.0         # a000_020100 native = 5.01 m/s (default Elden Ring jog/run)
@export var sprint_speed: float = 7.6       # a000_020210 native = 7.56 m/s (Shift+WASD or full stick > 0.85)
@export var dodge_duration: float = 0.72    # a000_027100 native 1.0x cancel window (0.43s i-frames, 4.34m total distance)
@export var dodge_stamina_cost: float = 25.0
@export var sprint_stamina_per_sec: float = 12.0
@export var attack_stamina_cost: float = 20.0
@export var max_hp: float = 100.0
@export var max_stamina: float = 100.0
@export var arena_radius: float = 20.5
@export var boss_path: NodePath

var current_state: State = State.IDLE
var hp: float = 100.0
var stamina: float = 100.0
var touch_move_vec: Vector2 = Vector2.ZERO

var _state_timer: float = 0.0
var _roll_elapsed: float = 0.0
var _attack_cooldown: float = 0.0
var _stamina_regen_delay: float = 0.0
var _dodge_dir: Vector3 = Vector3.FORWARD
var _invulnerable: bool = false
var _dead: bool = false
var _boss: Node3D = null
var _anim_players: Array[AnimationPlayer] = []
var _current_anim: String = ""
var _beam_pending: bool = false
var _beam_timer: float = 0.0
var _pending_aim_dir: Vector3 = Vector3.FORWARD

@onready var visual: Node3D = $Visual
@onready var weapon_pivot: Node3D = $Visual/WeaponPivot
@onready var shield_pivot: Node3D = $Visual/ShieldPivot

const BEAM_SCRIPT := preload("res://scripts/serpent_beam.gd")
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
	for cname in ["idle", "walk", "run", "sprint", "roll", "attack"]:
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

func change_state(new_state: State, force: bool = false) -> void:
	if not force and current_state == new_state:
		return

	# State Exit Logic
	match current_state:
		State.ROLL:
			_invulnerable = false
			visual.rotation.x = 0.0
			visual.position.y = 0.0
		State.ATTACK:
			_beam_pending = false

	current_state = new_state

	# State Enter Logic (all real Elden Ring c0000 animations at native 1.0x speed!)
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
			_state_timer = 1.15
			_attack_cooldown = 1.20
			_play_player_anim("attack", true, 1.15)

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
	if _dead:
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		trigger_dodge()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		trigger_attack()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		trigger_attack()

func _physics_process(delta: float) -> void:
	if _dead:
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
			_state_timer -= delta
			if _beam_pending:
				_beam_timer -= delta
				if _beam_timer <= 0.0:
					_beam_pending = false
					_spawn_serpent_beam(_pending_aim_dir)
			velocity.x = move_toward(velocity.x, 0.0, 35.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 35.0 * delta)
			if _state_timer <= 0.0:
				_transition_after_action()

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

	velocity.y = 0.0
	move_and_slide()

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
	return Input.is_key_pressed(KEY_SHIFT) or touch_move_vec.length() > 0.85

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

func trigger_dodge() -> void:
	if _dead or current_state == State.ROLL or stamina < dodge_stamina_cost:
		return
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

func trigger_attack() -> void:
	if _dead or current_state == State.ROLL or current_state == State.ATTACK or _attack_cooldown > 0.0 or stamina < attack_stamina_cost:
		return
	stamina -= attack_stamina_cost
	_stamina_regen_delay = 0.65
	emit_signal("stamina_changed", stamina, max_stamina)

	# Face boss on Serpent-Hunter strike
	var aim_dir := -visual.global_transform.basis.z.normalized()
	if _boss and is_instance_valid(_boss):
		var to_boss := (_boss.global_position + Vector3(0.0, 2.2, 0.0) - (global_position + Vector3(0.0, 1.4, 0.0)))
		if to_boss.length() > 0.1:
			aim_dir = to_boss.normalized()
			var flat_dir := Vector3(aim_dir.x, 0.0, aim_dir.z).normalized()
			if flat_dir.length() > 0.05:
				visual.rotation.y = atan2(-flat_dir.x, -flat_dir.z)

	_pending_aim_dir = aim_dir
	_beam_pending = true
	_beam_timer = 0.52 # Sync beam release to exact a037_030000 TAE InvokeAttackBehavior start (0.600s / 1.15x)
	change_state(State.ATTACK, true)

func _spawn_serpent_beam(aim_dir: Vector3) -> void:
	var beam := Area3D.new()
	beam.set_script(BEAM_SCRIPT)
	beam.direction = aim_dir

	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.4, 0.25, 4.0)
	mesh_inst.mesh = box

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.92, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.35)
	mat.emission_energy_multiplier = 3.5
	mesh_inst.material_override = mat
	beam.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.4
	col.shape = sphere
	beam.add_child(col)

	get_tree().current_scene.add_child(beam)
	beam.global_position = global_position + Vector3(0.0, 1.4, 0.0) + aim_dir * 1.4
	beam.look_at(beam.global_position + aim_dir, Vector3.UP)

func take_damage(amount: float) -> void:
	if _dead or _invulnerable:
		return
	hp = maxf(0.0, hp - amount)
	emit_signal("hp_changed", hp, max_hp)
	if hp <= 0.0:
		_dead = true
		_beam_pending = false
		visible = false
		emit_signal("died")
