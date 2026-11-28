extends Node3D
## Spear-Attached Great-Serpent Hunt Spectral Wind-Lance (Elden Ring a788_040000, SwordArt 1188)
## Attached directly to Player's WeaponPivot (+Z = blade tip) so a single unified colossal wind-beam
## forms AROUND the Serpent-Hunter spear (0.33s), surges to ~30m length reaching Rykard during the
## heavy forward lunge/thrust (1.83s -> 2.75s), and cleanly dissipates off the spear (2.75s -> 3.15s).
## NEVER detached or fired as a projectile!

@export var total_duration: float = 2.55 # Matches a788_040000 @ 1.15x (0.29s -> 2.84s)
@export var max_length_scale: float = 2.45 # 2.45 * 12.18m (s88830) ~= 29.8m colossal wind-lance!

var _age: float = 0.0
var _lance_mat: ShaderMaterial = null
var _cone_mat: ShaderMaterial = null
var _lance_pivot: Node3D = null
var _cone_base: Node3D = null
var _cone_mid: Node3D = null
var _glow_hilt: OmniLight3D = null
var _glow_mid: OmniLight3D = null

const VFX_SERPENT_LANCE: PackedScene = preload("res://assets/vfx/serpent_hunter_lance.glb")
const VFX_SERPENT_CONE: PackedScene = preload("res://assets/vfx/serpent_hunter_cone.glb")
const SHADER_SERPENT_WIND: Shader = preload("res://shaders/serpent_wind_blade.gdshader")
const TEX_WIND_SWIRL: Texture2D = preload("res://assets/vfx/s34060_a.png")
const TEX_WIND_STREAK: Texture2D = preload("res://assets/vfx/s34041_a.png")

func _ready() -> void:
	_build_vfx_meshes()
	set_lance_progress(0.0)

func _apply_shader_recursive(n: Node, mat: Material) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).material_override = mat
	for c in n.get_children():
		_apply_shader_recursive(c, mat)

func _build_vfx_meshes() -> void:
	# 1. Real Elden Ring Serpent-Hunter Spectral Wind-Lance (s88830.flver extends -12.18m along local -Y)
	# Inside WeaponPivot, +Z is the physical spear blade tip -> LanceAxisAlign rotates -90 deg X so -Y maps straight onto +Z!
	# All cross-fins rotate ONLY around local Y inside LanceAxisAlign so they stay 100% collinear (ZERO V-split!).
	_lance_mat = ShaderMaterial.new()
	_lance_mat.shader = SHADER_SERPENT_WIND
	_lance_mat.set_shader_parameter("wind_tex", TEX_WIND_SWIRL)
	_lance_mat.set_shader_parameter("core_color", Color(1.0, 0.99, 0.88))
	_lance_mat.set_shader_parameter("wind_color", Color(0.95, 0.86, 0.48))
	_lance_mat.set_shader_parameter("scroll_speed", 4.6)
	_lance_mat.set_shader_parameter("intensity", 3.2)
	_lance_mat.set_shader_parameter("alpha_boost", 0.90)

	_lance_pivot = Node3D.new()
	_lance_pivot.name = "SpectralLance"
	_lance_pivot.position = Vector3(0.0, 0.0, 0.25) # Starts right around the physical spear crossguard & wraps the blade!

	var axis_align := Node3D.new()
	axis_align.name = "LanceAxisAlign"
	axis_align.rotation_degrees = Vector3(-90.0, 0.0, 0.0) # Local -Y -> +Z (exact spear tip direction!)
	_lance_pivot.add_child(axis_align)

	# 3 collinear crossed s88830 fins (0°, 60°, 120° around local Y) for a unified volumetric wind-lance from every angle!
	for deg in [0.0, 60.0, 120.0]:
		var fin := VFX_SERPENT_LANCE.instantiate()
		_apply_shader_recursive(fin, _lance_mat)
		fin.rotation_degrees = Vector3(0.0, deg, 0.0)
		fin.scale = Vector3(5.6, 1.0, 5.6)
		axis_align.add_child(fin)

	# Tapered luminous wind-beam core column strictly collinear along -Y (0 -> -12.18m)
	var core_mi := MeshInstance3D.new()
	var core_cyl := CylinderMesh.new()
	core_cyl.top_radius = 0.26
	core_cyl.bottom_radius = 0.04
	core_cyl.height = 12.18
	core_cyl.radial_segments = 16
	core_mi.mesh = core_cyl
	core_mi.position = Vector3(0.0, -6.09, 0.0)
	core_mi.material_override = _lance_mat
	axis_align.add_child(core_mi)

	add_child(_lance_pivot)

	# 2. Real Elden Ring Spiraling Wind Vortex Cones (s83063.flver + s34041_a storm streaks)
	_cone_mat = ShaderMaterial.new()
	_cone_mat.shader = SHADER_SERPENT_WIND
	_cone_mat.set_shader_parameter("wind_tex", TEX_WIND_STREAK)
	_cone_mat.set_shader_parameter("core_color", Color(1.0, 0.97, 0.82))
	_cone_mat.set_shader_parameter("wind_color", Color(0.92, 0.84, 0.54))
	_cone_mat.set_shader_parameter("scroll_speed", 6.0)
	_cone_mat.set_shader_parameter("intensity", 2.6)
	_cone_mat.set_shader_parameter("alpha_boost", 0.76)

	_cone_base = _make_wind_cone("WindConeBase", Vector3(0.0, 0.0, 1.2), Vector3(1.10, 1.45, 1.10))
	add_child(_cone_base)

	_cone_mid = _make_wind_cone("WindConeMid", Vector3(0.0, 0.0, 7.5), Vector3(1.50, 2.0, 1.50))
	add_child(_cone_mid)

	# 3. Warm golden-white wind-lightning illumination along the spear & beam
	_glow_hilt = OmniLight3D.new()
	_glow_hilt.light_color = Color(1.0, 0.92, 0.62)
	_glow_hilt.light_energy = 5.0
	_glow_hilt.omni_range = 10.0
	_glow_hilt.position = Vector3(0.0, 0.0, 1.6)
	add_child(_glow_hilt)

	_glow_mid = OmniLight3D.new()
	_glow_mid.light_color = Color(1.0, 0.90, 0.56)
	_glow_mid.light_energy = 6.5
	_glow_mid.omni_range = 16.0
	_glow_mid.position = Vector3(0.0, 0.0, 11.0)
	add_child(_glow_mid)

func _make_wind_cone(node_name: String, pos: Vector3, scl: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = pos
	var orient := Node3D.new()
	orient.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	orient.scale = scl
	var cone_inst := VFX_SERPENT_CONE.instantiate()
	_apply_shader_recursive(cone_inst, _cone_mat)
	cone_inst.position = Vector3(1.88, 1.91, 0.0) # Center s83063 offset AABB
	orient.add_child(cone_inst)
	pivot.add_child(orient)
	return pivot

func set_lance_progress(elapsed: float) -> void:
	_age = clampf(elapsed, 0.0, total_duration)
	# Phase envelope synced 1:1 to Elden Ring a788_040000 @ 1.15x (Great-Serpent Hunt):
	#   0.00s -> 1.25s (raw 0.33->1.78s): Gathering golden storm tight around the raised spear blade
	#   1.25s -> 2.18s (raw 1.78->2.85s): COLOSSAL ~30m spectral wind-lance erupts & thrusts straight into Rykard!
	#   2.18s -> 2.55s (raw 2.85->3.25s): Smooth collapse & fade off the spear
	var len_k: float = 0.22
	var rad_k: float = 0.45
	var alpha_k: float = 0.0

	if _age < 1.25:
		var u := smoothstep(0.0, 1.25, _age)
		len_k = lerpf(0.16, 0.50, u) # Tight glowing wind-blade hugging the spear during crouched charge
		rad_k = lerpf(0.32, 0.82, u)
		alpha_k = lerpf(0.22, 0.84, u)
	elif _age < 2.18:
		var u := smoothstep(1.25, 1.85, _age)
		var thrust_peak := 1.0 + 0.24 * sin(clampf((_age - 1.25) / 0.93, 0.0, 1.0) * PI)
		len_k = lerpf(0.50, max_length_scale, u)
		rad_k = lerpf(0.82, 1.12, u) * thrust_peak
		alpha_k = 0.95
	else:
		var u := smoothstep(2.18, total_duration, _age)
		len_k = lerpf(max_length_scale, max_length_scale * 0.35, u)
		rad_k = lerpf(1.12, 0.05, u)
		alpha_k = lerpf(0.95, 0.0, u)

	if _lance_pivot:
		_lance_pivot.scale = Vector3(rad_k, rad_k, len_k)
		_lance_pivot.rotation.z = -_age * 5.2
	if _cone_base:
		_cone_base.scale = Vector3(rad_k, rad_k, clampf(len_k * 0.55, 0.22, 1.5))
		_cone_base.rotation.z = _age * 11.5
	if _cone_mid:
		_cone_mid.visible = len_k > 0.75
		_cone_mid.scale = Vector3(rad_k * 1.05, rad_k * 1.05, clampf(len_k * 0.65, 0.35, 1.9))
		_cone_mid.rotation.z = -_age * 9.0
	if _lance_mat:
		_lance_mat.set_shader_parameter("alpha_boost", alpha_k)
	if _cone_mat:
		_cone_mat.set_shader_parameter("alpha_boost", alpha_k * 0.80)
	if _glow_hilt:
		_glow_hilt.light_energy = 5.0 * alpha_k
	if _glow_mid:
		_glow_mid.light_energy = 6.5 * alpha_k * (1.0 if len_k > 0.75 else 0.2)

func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= total_duration:
		queue_free()
		return
	set_lance_progress(_age)
