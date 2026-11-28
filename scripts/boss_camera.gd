extends Camera3D

@export var player_path: NodePath
@export var boss_path: NodePath
@export var follow_distance: float = 8.5
@export var follow_height: float = 4.2
@export var smooth_speed: float = 7.0

var _player: Node3D = null
var _boss: Node3D = null
var _shake: float = 0.0
var menu_mode: bool = true
var cinematic_mode: bool = false
var _cinematic_time: float = 0.0
var _menu_angle: float = 0.0
var touch_yaw_offset: float = 0.0

func _ready() -> void:
	add_to_group("boss_camera")
	if player_path != NodePath():
		_player = get_node_or_null(player_path)
	if boss_path != NodePath():
		_boss = get_node_or_null(boss_path)

func add_shake(amount: float) -> void:
	_shake = minf(1.2, _shake + amount)

func add_touch_yaw(delta_rad: float) -> void:
	touch_yaw_offset = clampf(touch_yaw_offset + delta_rad, -0.75, 0.75)

func start_phase2_cinematic() -> void:
	cinematic_mode = true
	_cinematic_time = 0.0

func end_cinematic() -> void:
	cinematic_mode = false
	_cinematic_time = 0.0

func _apply_cinematic_pose(t: float, delta: float, instant: bool = false) -> void:
	if not _boss or not is_instance_valid(_boss):
		return
	var pts: Dictionary = _boss.get_cinematic_focus_points() if _boss.has_method("get_cinematic_focus_points") else {
		"head11": _boss.global_position + Vector3(0.0, 10.5, 2.0),
		"head21": _boss.global_position + Vector3(0.0, 12.0, 1.0),
		"sword": _boss.global_position + Vector3(8.5, 5.2, 2.0),
		"root": _boss.global_position
	}
	var fwd := _boss.global_transform.basis.z.normalized()
	var right := _boss.global_transform.basis.x.normalized()
	var bpos: Vector3 = pts["root"]
	var h11: Vector3 = pts["head11"]
	var sw: Vector3 = pts["sword"]

	var desired_pos := global_position
	var look_pt := h11
	if t < 2.2:
		# Beat 1: Low-angle push-in toward Rykard's rising human torso & serpent head ("Mmm... Very well.")
		var k := smoothstep(0.0, 2.2, t)
		var p_start := bpos + fwd * 21.0 + right * -5.5 + Vector3(0.0, 4.2, 0.0)
		var p_end := bpos + fwd * 14.5 + right * -2.2 + Vector3(0.0, 8.8, 0.0)
		desired_pos = p_start.lerp(p_end, k)
		look_pt = h11.lerp(pts["head21"], 0.25)
	elif t < 4.4:
		# Beat 2: Sweeping dramatic pan across awakened face & igniting Blasphemous Blade ("You... join the Serpent King, as family...")
		var k := smoothstep(2.2, 4.4, t)
		var p_start := sw + fwd * 11.5 + right * 4.5 + Vector3(0.0, 2.2, 0.0)
		var p_end := bpos + fwd * 19.5 + right * 7.5 + Vector3(0.0, 7.2, 0.0)
		desired_pos = p_start.lerp(p_end, k)
		look_pt = sw.lerp(h11, k * 0.48) + Vector3(0.0, 2.4, 0.0)
	else:
		# Beat 3: Heroic wide pullback revealing Rykard towering with blazing Blasphemous Blade ("Together, we will devour the very gods!")
		var k := smoothstep(4.4, 6.6, t)
		var p_start := bpos + fwd * 21.5 + right * 6.5 + Vector3(0.0, 6.6, 0.0)
		var p_end := bpos + fwd * 27.5 + right * 3.5 + Vector3(0.0, 6.2, 0.0)
		desired_pos = p_start.lerp(p_end, k)
		look_pt = h11.lerp(sw, 0.50) + Vector3(0.0, 1.2, 0.0)

	if instant:
		global_position = desired_pos
	else:
		global_position = global_position.lerp(desired_pos, clampf(4.2 * delta, 0.0, 1.0))
	if _shake > 0.005:
		global_position += Vector3(randf_range(-_shake, _shake), randf_range(-_shake, _shake), randf_range(-_shake, _shake)) * 0.45
		_shake = lerpf(_shake, 0.0, 7.0 * delta)
	look_at(look_pt, Vector3.UP)

func _physics_process(delta: float) -> void:
	if not _player or not is_instance_valid(_player):
		return

	if cinematic_mode:
		_cinematic_time += delta
		_apply_cinematic_pose(_cinematic_time, delta, _cinematic_time <= delta * 1.5)
		return

	if menu_mode:
		_menu_angle += delta * 0.14
		var p_pos := _player.global_position
		var b_pos := _boss.global_position if (_boss and is_instance_valid(_boss)) else Vector3(0.0, 0.0, -24.0)
		var sway_x := sin(_menu_angle) * 4.5
		var desired_menu := p_pos + Vector3(sway_x, 4.8, 9.2)
		global_position = global_position.lerp(desired_menu, clampf(3.0 * delta, 0.0, 1.0))
		look_at(p_pos.lerp(b_pos, 0.52) + Vector3(0.0, 3.0, 0.0), Vector3.UP)
		return

	var target_dir := Vector3.FORWARD
	var look_target := _player.global_position + Vector3(0.0, 1.5, 0.0)

	if _boss and is_instance_valid(_boss) and _boss.visible:
		var to_boss := _boss.global_position - _player.global_position
		to_boss.y = 0.0
		if to_boss.length() > 0.2:
			target_dir = to_boss.normalized()
		look_target = _player.global_position.lerp(_boss.global_position, 0.45) + Vector3(0.0, 2.5, 0.0)

	# Allow subtle mobile right-side camera drag while gently recentering on Rykard
	var orbit_dir := target_dir.rotated(Vector3.UP, touch_yaw_offset)
	touch_yaw_offset = lerpf(touch_yaw_offset, 0.0, clampf(1.4 * delta, 0.0, 1.0))

	var desired_pos := _player.global_position - orbit_dir * follow_distance + Vector3(0.0, follow_height, 0.0)
	global_position = global_position.lerp(desired_pos, clampf(smooth_speed * delta, 0.0, 1.0))
	if _shake > 0.005:
		global_position += Vector3(randf_range(-_shake, _shake), randf_range(-_shake, _shake), randf_range(-_shake, _shake)) * 0.45
		_shake = lerpf(_shake, 0.0, 9.0 * delta)
	look_at(look_target, Vector3.UP)
