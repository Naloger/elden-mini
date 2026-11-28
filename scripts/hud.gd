extends CanvasLayer

@export var player_path: NodePath
@export var boss_path: NodePath

var _player: Node = null
var _boss: Node = null
var _joy_touch_idx: int = -1
var _joy_center: Vector2 = Vector2(140.0, 560.0)
var _joy_radius: float = 75.0

var _player_hp_trail: ProgressBar = null
var _boss_hp_trail: ProgressBar = null

@onready var player_bars: VBoxContainer = $PlayerBars
@onready var player_hp_bar: ProgressBar = $PlayerBars/HPBar
@onready var player_stam_bar: ProgressBar = $PlayerBars/StaminaBar
@onready var boss_hp_bar: ProgressBar = $BossContainer/BossHPBar
@onready var boss_name_label: Label = $BossContainer/BossName
@onready var end_overlay: ColorRect = $EndOverlay
@onready var end_label: Label = $EndOverlay/VBox/EndLabel
@onready var retry_btn: Button = $EndOverlay/VBox/RetryButton
@onready var joy_base: Control = $TouchControls/JoystickBase
@onready var joy_knob: ColorRect = $TouchControls/JoystickBase/Knob
@onready var run_btn: Button = $TouchControls/Actions/RunBtn
@onready var jump_btn: Button = $TouchControls/Actions/JumpBtn
@onready var special_btn: Button = $TouchControls/Actions/SpecialBtn
@onready var dodge_btn: Button = $TouchControls/Actions/DodgeBtn
@onready var attack_btn: Button = $TouchControls/Actions/AttackBtn

const TEX_HP_FILL: Texture2D = preload("res://assets/ui/er_hp_fill.png")
const TEX_STAM_FILL: Texture2D = preload("res://assets/ui/er_stamina_fill.png")
const TEX_DMG_TRAIL: Texture2D = preload("res://assets/ui/er_dmg_trail.png")
const TEX_BAR_FRAME: Texture2D = preload("res://assets/ui/er_player_bar_frame.png")
const TEX_GREAT_RUNE: Texture2D = preload("res://assets/ui/er_great_rune.png")
const TEX_SLOT_FRAME: Texture2D = preload("res://assets/ui/er_slot_frame.png")
const TEX_BANNER_BG: Texture2D = preload("res://assets/ui/er_banner_bg.png")

func _ready() -> void:
	end_overlay.visible = false
	retry_btn.pressed.connect(_on_retry_pressed)

	# Build authentic Elden Ring HUD using extracted SB_FE / SB_FE_01 textures
	_setup_great_rune_crest()
	_player_hp_trail = _apply_elden_bar_style(player_hp_bar, TEX_HP_FILL, true)
	_apply_elden_bar_style(player_stam_bar, TEX_STAM_FILL, false)
	_boss_hp_trail = _apply_elden_bar_style(boss_hp_bar, TEX_HP_FILL, true)
	_style_boss_label()
	_style_action_slot_button(run_btn)
	_style_action_slot_button(jump_btn)
	_style_action_slot_button(special_btn)
	_style_action_slot_button(dodge_btn)
	_style_action_slot_button(attack_btn)
	_style_end_banner()

	if player_path != NodePath():
		_player = get_node_or_null(player_path)
	if boss_path != NodePath():
		_boss = get_node_or_null(boss_path)

	if _player:
		_player.hp_changed.connect(_on_player_hp)
		_player.stamina_changed.connect(_on_player_stam)
		_player.died.connect(_on_player_died)
		if run_btn:
			run_btn.button_down.connect(func(): _player.touch_sprint_held = true)
			run_btn.button_up.connect(func(): _player.touch_sprint_held = false)
		if jump_btn:
			jump_btn.pressed.connect(_player.trigger_jump)
		if special_btn:
			special_btn.pressed.connect(_player.trigger_special_attack)
		dodge_btn.pressed.connect(_player.trigger_dodge)
		attack_btn.pressed.connect(_player.trigger_attack)

	if boss_name_label:
		boss_name_label.text = "GOD-DEVOURING SERPENT"
	if _boss:
		_boss.hp_changed.connect(_on_boss_hp)
		_boss.phase_changed.connect(_on_boss_phase)
		_boss.staggered.connect(_on_boss_staggered)
		_boss.died.connect(_on_boss_died)

	if joy_base:
		_joy_center = joy_base.global_position + joy_base.size * 0.5

func _process(delta: float) -> void:
	# Smooth golden delayed damage trail drain (authentic Elden Ring feedback)
	if _player_hp_trail and player_hp_bar:
		_player_hp_trail.max_value = player_hp_bar.max_value
		if _player_hp_trail.value > player_hp_bar.value:
			_player_hp_trail.value = move_toward(_player_hp_trail.value, player_hp_bar.value, 32.0 * delta)
		else:
			_player_hp_trail.value = player_hp_bar.value
	if _boss_hp_trail and boss_hp_bar:
		_boss_hp_trail.max_value = boss_hp_bar.max_value
		if _boss_hp_trail.value > boss_hp_bar.value:
			_boss_hp_trail.value = move_toward(_boss_hp_trail.value, boss_hp_bar.value, 380.0 * delta)
		else:
			_boss_hp_trail.value = boss_hp_bar.value

func _setup_great_rune_crest() -> void:
	if not player_bars:
		return
	# Shift PlayerBars slightly right to frame the real golden Elden Ring Great Rune emblem at top-left
	player_bars.offset_left = 74.0
	player_bars.offset_right = 360.0
	var crest := TextureRect.new()
	crest.name = "GreatRuneCrest"
	crest.texture = TEX_GREAT_RUNE
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.position = Vector2(18.0, 14.0)
	crest.size = Vector2(52.0, 58.0)
	crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crest)

func _apply_elden_bar_style(bar: ProgressBar, fill_tex: Texture2D, with_dmg_trail: bool) -> ProgressBar:
	if not bar:
		return null
	bar.modulate = Color.WHITE

	# Dark smoky backing
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.04, 0.04, 0.90)
	bg.content_margin_left = 4.0
	bg.content_margin_right = 4.0
	bg.content_margin_top = 3.0
	bg.content_margin_bottom = 3.0
	bar.add_theme_stylebox_override("background", bg)

	# Real Elden Ring bar fill texture (SB_FE_01)
	var fill := StyleBoxTexture.new()
	fill.texture = fill_tex
	fill.texture_margin_left = 2.0
	fill.texture_margin_right = 2.0
	fill.texture_margin_top = 2.0
	fill.texture_margin_bottom = 2.0
	bar.add_theme_stylebox_override("fill", fill)

	# Optional delayed golden damage trail bar underneath fill
	var trail: ProgressBar = null
	if with_dmg_trail:
		trail = ProgressBar.new()
		trail.name = "DamageTrail"
		trail.show_percentage = false
		trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		trail.set_anchors_preset(Control.PRESET_FULL_RECT)
		trail.offset_left = 3.0
		trail.offset_right = -3.0
		trail.offset_top = 3.0
		trail.offset_bottom = -3.0
		trail.max_value = bar.max_value
		trail.value = bar.value
		trail.show_behind_parent = true
		var t_bg := StyleBoxEmpty.new()
		var t_fill := StyleBoxTexture.new()
		t_fill.texture = TEX_DMG_TRAIL
		trail.add_theme_stylebox_override("background", t_bg)
		trail.add_theme_stylebox_override("fill", t_fill)
		bar.add_child(trail)

	# Real Elden Ring ornate bronze-gold bar frame (SB_FE NinePatchRect overlay!)
	var frame := NinePatchRect.new()
	frame.name = "EldenBarFrame"
	frame.texture = TEX_BAR_FRAME
	frame.patch_margin_left = 14
	frame.patch_margin_right = 14
	frame.patch_margin_top = 6
	frame.patch_margin_bottom = 6
	frame.draw_center = false
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -3.0
	frame.offset_right = 3.0
	frame.offset_top = -3.0
	frame.offset_bottom = 3.0
	bar.add_child(frame)
	return trail

func _style_boss_label() -> void:
	if not boss_name_label:
		return
	boss_name_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78, 1.0))
	boss_name_label.add_theme_color_override("font_shadow_color", Color(0.05, 0.02, 0.01, 0.95))
	boss_name_label.add_theme_constant_override("shadow_offset_x", 2)
	boss_name_label.add_theme_constant_override("shadow_offset_y", 2)
	boss_name_label.add_theme_font_size_override("font_size", 19)

func _style_action_slot_button(btn: Button) -> void:
	if not btn:
		return
	var normal := StyleBoxTexture.new()
	normal.texture = TEX_SLOT_FRAME
	normal.modulate_color = Color(0.92, 0.88, 0.82, 0.92)
	var pressed := StyleBoxTexture.new()
	pressed.texture = TEX_SLOT_FRAME
	pressed.modulate_color = Color(1.0, 0.82, 0.45, 1.0)
	var hover := StyleBoxTexture.new()
	hover.texture = TEX_SLOT_FRAME
	hover.modulate_color = Color(1.0, 0.95, 0.85, 0.98)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_color_override("font_color", Color(0.94, 0.88, 0.74, 1.0))
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	btn.add_theme_constant_override("shadow_offset_x", 1)
	btn.add_theme_constant_override("shadow_offset_y", 2)

func _style_end_banner() -> void:
	if not end_overlay:
		return
	var banner := TextureRect.new()
	banner.name = "EldenEndBanner"
	banner.texture = TEX_BANNER_BG
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	banner.anchor_top = 0.5
	banner.anchor_bottom = 0.5
	banner.offset_top = -90.0
	banner.offset_bottom = 90.0
	end_overlay.add_child(banner)
	end_overlay.move_child(banner, 0)

func _input(event: InputEvent) -> void:
	if not joy_base or not _player:
		return
	_joy_center = joy_base.global_position + joy_base.size * 0.5

	if event is InputEventScreenTouch:
		if event.pressed and _joy_touch_idx == -1:
			if event.position.distance_to(_joy_center) <= _joy_radius * 1.8:
				_joy_touch_idx = event.index
				_update_joystick(event.position)
		elif not event.pressed and event.index == _joy_touch_idx:
			_joy_touch_idx = -1
			_reset_joystick()
	elif event is InputEventScreenDrag and event.index == _joy_touch_idx:
		_update_joystick(event.position)

func _update_joystick(pos: Vector2) -> void:
	var offset := pos - _joy_center
	if offset.length() > _joy_radius:
		offset = offset.normalized() * _joy_radius
	var norm := offset / _joy_radius
	if _player:
		_player.touch_move_vec = norm
	if joy_knob:
		joy_knob.position = (joy_base.size * 0.5) + offset - (joy_knob.size * 0.5)

func _reset_joystick() -> void:
	if _player:
		_player.touch_move_vec = Vector2.ZERO
	if joy_knob and joy_base:
		joy_knob.position = (joy_base.size * 0.5) - (joy_knob.size * 0.5)

func _on_player_hp(cur: float, mx: float) -> void:
	player_hp_bar.max_value = mx
	player_hp_bar.value = cur

func _on_player_stam(cur: float, mx: float) -> void:
	player_stam_bar.max_value = mx
	player_stam_bar.value = cur

func _on_boss_hp(cur: float, mx: float) -> void:
	boss_hp_bar.max_value = mx
	boss_hp_bar.value = cur

func _on_boss_phase(phase: int) -> void:
	if phase == 2:
		boss_name_label.text = "RYKARD, LORD OF BLASPHEMY  —  TOGETHER WE SHALL DEVOUR THE VERY GODS!"
		var tw := create_tween()
		tw.tween_interval(3.0)
		tw.tween_callback(func(): boss_name_label.text = "RYKARD, LORD OF BLASPHEMY")

func _on_boss_staggered() -> void:
	var prev := boss_name_label.text
	boss_name_label.text = prev + "   [STAGGERED!]"
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func(): boss_name_label.text = "GOD-DEVOURING SERPENT" if prev.begins_with("GOD") else "RYKARD, LORD OF BLASPHEMY")

func _on_player_died() -> void:
	end_label.text = "YOU DIED"
	end_label.modulate = Color(0.85, 0.12, 0.12)
	end_overlay.visible = true

func _on_boss_died() -> void:
	end_label.text = "DEMIGOD FELLED"
	end_label.modulate = Color(0.95, 0.82, 0.35)
	end_overlay.visible = true

func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()
