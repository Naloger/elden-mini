extends CanvasLayer

@export var player_path: NodePath
@export var boss_path: NodePath

var _player: Node = null
var _boss: Node = null
var _cam: Node = null
var _joy_touch_idx: int = -1
var _cam_touch_idx: int = -1
var _joy_default_pos: Vector2 = Vector2(48.0, 520.0)
var _joy_center: Vector2 = Vector2(128.0, 600.0)
var _joy_radius: float = 75.0
var _game_started: bool = false

var _player_hp_trail: ProgressBar = null
var _boss_hp_trail: ProgressBar = null
var _great_rune_crest: TextureRect = null
var start_overlay: ColorRect = null
var start_btn: Button = null
var menu_btn: Button = null
var cinematic_overlay: Control = null
var cinematic_subtitle_label: Label = null
var cinematic_title_label: Label = null
var cinematic_skip_btn: Button = null
var _cinematic_active: bool = false
var _cinematic_elapsed: float = 0.0

@onready var player_bars: VBoxContainer = $PlayerBars
@onready var player_hp_bar: ProgressBar = $PlayerBars/HPBar
@onready var player_stam_bar: ProgressBar = $PlayerBars/StaminaBar
@onready var boss_container: VBoxContainer = $BossContainer
@onready var boss_hp_bar: ProgressBar = $BossContainer/BossHPBar
@onready var boss_name_label: Label = $BossContainer/BossName
@onready var touch_controls: Control = $TouchControls
@onready var end_overlay: ColorRect = $EndOverlay
@onready var end_label: Label = $EndOverlay/VBox/EndLabel
@onready var retry_btn: Button = $EndOverlay/VBox/RetryButton
@onready var joy_base: Control = $TouchControls/JoystickBase
@onready var joy_knob: Control = $TouchControls/JoystickBase/Knob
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
	_style_circular_joystick()
	_style_end_banner()
	_setup_pause_menu_button()
	_build_cinematic_overlay()
	_build_start_menu()
	_apply_mobile_safe_area()

	if player_path != NodePath():
		_player = get_node_or_null(player_path)
	if boss_path != NodePath():
		_boss = get_node_or_null(boss_path)
	_cam = get_tree().get_first_node_in_group("boss_camera")

	if _player:
		_player.hp_changed.connect(_on_player_hp)
		_player.stamina_changed.connect(_on_player_stam)
		_player.died.connect(_on_player_died)
		if run_btn:
			run_btn.button_down.connect(func(): _player.touch_sprint_held = true)
			run_btn.button_up.connect(func(): _player.touch_sprint_held = false)
			run_btn.mouse_exited.connect(func(): _player.touch_sprint_held = false)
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
		if _boss.has_signal("phase2_cinematic_started"):
			_boss.phase2_cinematic_started.connect(_on_phase2_cinematic_started)
		if _boss.has_signal("phase2_cinematic_finished"):
			_boss.phase2_cinematic_finished.connect(_on_phase2_cinematic_finished)
		_boss.staggered.connect(_on_boss_staggered)
		_boss.died.connect(_on_boss_died)

	if joy_base:
		_joy_default_pos = joy_base.position
		_joy_center = joy_base.global_position + joy_base.size * 0.5

	# Boot onto atmospheric Start Game Title Menu over the live 3D volcanic arena
	show_start_menu()

func _set_combat_hud_visible(show_hud: bool) -> void:
	if player_bars:
		player_bars.visible = show_hud
	if _great_rune_crest:
		_great_rune_crest.visible = show_hud
	if boss_container:
		boss_container.visible = show_hud
	if touch_controls:
		touch_controls.visible = show_hud
	if menu_btn:
		menu_btn.visible = show_hud

func show_start_menu() -> void:
	_game_started = false
	if _player:
		_player.combat_active = false
		_player.touch_move_vec = Vector2.ZERO
		_player.touch_sprint_held = false
	if _boss:
		_boss.combat_active = false
	if not _cam:
		_cam = get_tree().get_first_node_in_group("boss_camera")
	if _cam and "menu_mode" in _cam:
		_cam.menu_mode = true
	_set_combat_hud_visible(false)
	if start_overlay:
		start_overlay.visible = true
		start_overlay.modulate = Color.WHITE

func start_game(instant: bool = false) -> void:
	if _game_started:
		return
	_game_started = true
	if _player:
		_player.combat_active = true
	if _boss:
		_boss.combat_active = true
	if not _cam:
		_cam = get_tree().get_first_node_in_group("boss_camera")
	if _cam and "menu_mode" in _cam:
		_cam.menu_mode = false
	_set_combat_hud_visible(true)
	if start_overlay:
		if instant:
			start_overlay.visible = false
		else:
			var tw := create_tween()
			tw.tween_property(start_overlay, "modulate:a", 0.0, 0.35)
			tw.tween_callback(func(): start_overlay.visible = false)

func _build_start_menu() -> void:
	start_overlay = ColorRect.new()
	start_overlay.name = "StartOverlay"
	start_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	start_overlay.color = Color(0.03, 0.015, 0.01, 0.54)
	add_child(start_overlay)

	# Authentic Elden Ring horizontal crimson/dark banner behind title
	var banner := TextureRect.new()
	banner.name = "TitleBanner"
	banner.texture = TEX_BANNER_BG
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	banner.anchor_top = 0.5
	banner.anchor_bottom = 0.5
	banner.offset_top = -150.0
	banner.offset_bottom = 120.0
	start_overlay.add_child(banner)

	var vbox := VBoxContainer.new()
	vbox.name = "MenuVBox"
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left = -360.0
	vbox.offset_right = 360.0
	vbox.offset_top = -205.0
	vbox.offset_bottom = 205.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	start_overlay.add_child(vbox)

	var crest := TextureRect.new()
	crest.texture = TEX_GREAT_RUNE
	crest.custom_minimum_size = Vector2(76.0, 84.0)
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(crest)

	var title := Label.new()
	title.name = "TitleLabel"
	title.text = "ELDEN MINI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(0.95, 0.84, 0.52, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.01, 0.96))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.name = "SubtitleLabel"
	subtitle.text = "RYKARD, LORD OF BLASPHEMY"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.90, 0.78, 0.62, 0.95))
	subtitle.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.01, 0.95))
	subtitle.add_theme_constant_override("shadow_offset_x", 2)
	subtitle.add_theme_constant_override("shadow_offset_y", 2)
	vbox.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 14.0)
	vbox.add_child(spacer)

	start_btn = Button.new()
	start_btn.name = "StartGameBtn"
	start_btn.text = "START GAME"
	start_btn.custom_minimum_size = Vector2(270.0, 66.0)
	start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_btn.add_theme_font_size_override("font_size", 24)
	_style_action_slot_button(start_btn)
	start_btn.pressed.connect(func(): start_game(false))
	vbox.add_child(start_btn)

	var hint := Label.new()
	hint.name = "ControlsHint"
	hint.text = "WASD / Joystick: Move   •   Shift / RUN: Sprint   •   Space / DODGE: Roll\nF / JUMP: Jump   •   LMB / ATTACK: Spear Thrust   •   RMB / SERPENT HUNT: Ash of War"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.84, 0.76, 0.64, 0.85))
	hint.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	hint.add_theme_constant_override("shadow_offset_x", 1)
	hint.add_theme_constant_override("shadow_offset_y", 1)
	vbox.add_child(hint)

func _build_cinematic_overlay() -> void:
	cinematic_overlay = Control.new()
	cinematic_overlay.name = "CinematicOverlay"
	cinematic_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	cinematic_overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	cinematic_overlay.visible = false
	add_child(cinematic_overlay)

	# Classic 2.39:1 widescreen black letterbox bars
	var top_bar := ColorRect.new()
	top_bar.name = "TopLetterbox"
	top_bar.color = Color(0.0, 0.0, 0.0, 0.96)
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 86.0
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cinematic_overlay.add_child(top_bar)

	cinematic_title_label = Label.new()
	cinematic_title_label.name = "CinematicTitle"
	cinematic_title_label.text = "RYKARD, LORD OF BLASPHEMY"
	cinematic_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cinematic_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cinematic_title_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	cinematic_title_label.add_theme_font_size_override("font_size", 22)
	cinematic_title_label.add_theme_color_override("font_color", Color(0.92, 0.78, 0.46, 0.95))
	cinematic_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	cinematic_title_label.add_theme_constant_override("shadow_offset_x", 2)
	cinematic_title_label.add_theme_constant_override("shadow_offset_y", 2)
	cinematic_title_label.visible = false
	top_bar.add_child(cinematic_title_label)

	var bot_bar := ColorRect.new()
	bot_bar.name = "BottomLetterbox"
	bot_bar.color = Color(0.0, 0.0, 0.0, 0.96)
	bot_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_bar.offset_top = -96.0
	bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cinematic_overlay.add_child(bot_bar)

	cinematic_subtitle_label = Label.new()
	cinematic_subtitle_label.name = "SubtitleLabel"
	cinematic_subtitle_label.text = "\"Mmm... Very well.\""
	cinematic_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cinematic_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cinematic_subtitle_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	cinematic_subtitle_label.offset_left = 140.0
	cinematic_subtitle_label.offset_right = -140.0
	cinematic_subtitle_label.add_theme_font_size_override("font_size", 23)
	cinematic_subtitle_label.add_theme_color_override("font_color", Color(0.95, 0.89, 0.74, 1.0))
	cinematic_subtitle_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.01, 0.98))
	cinematic_subtitle_label.add_theme_constant_override("shadow_offset_x", 2)
	cinematic_subtitle_label.add_theme_constant_override("shadow_offset_y", 2)
	bot_bar.add_child(cinematic_subtitle_label)

	cinematic_skip_btn = Button.new()
	cinematic_skip_btn.name = "SkipCinematicBtn"
	cinematic_skip_btn.text = "SKIP"
	cinematic_skip_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	cinematic_skip_btn.offset_left = -124.0
	cinematic_skip_btn.offset_top = -70.0
	cinematic_skip_btn.offset_right = -24.0
	cinematic_skip_btn.offset_bottom = -24.0
	cinematic_skip_btn.add_theme_font_size_override("font_size", 16)
	_style_action_slot_button(cinematic_skip_btn)
	cinematic_skip_btn.pressed.connect(skip_cinematic)
	cinematic_overlay.add_child(cinematic_skip_btn)

func _on_phase2_cinematic_started() -> void:
	_cinematic_active = true
	_cinematic_elapsed = 0.0
	if _player:
		_player.combat_active = false
		_player.touch_move_vec = Vector2.ZERO
		_player.touch_sprint_held = false
	_set_combat_hud_visible(false)
	if cinematic_overlay:
		cinematic_overlay.visible = true
	if cinematic_title_label:
		cinematic_title_label.visible = false
	if cinematic_subtitle_label:
		cinematic_subtitle_label.text = "\"Mmm... Very well.\""
	if not _cam:
		_cam = get_tree().get_first_node_in_group("boss_camera")
	if _cam and _cam.has_method("start_phase2_cinematic"):
		_cam.start_phase2_cinematic()

func _on_phase2_cinematic_finished() -> void:
	_cinematic_active = false
	if cinematic_overlay:
		cinematic_overlay.visible = false
	if not _cam:
		_cam = get_tree().get_first_node_in_group("boss_camera")
	if _cam and _cam.has_method("end_cinematic"):
		_cam.end_cinematic()
	if _game_started:
		if _player:
			_player.combat_active = true
		_set_combat_hud_visible(true)
	if boss_name_label:
		boss_name_label.text = "RYKARD, LORD OF BLASPHEMY"

func skip_cinematic() -> void:
	if _boss and _boss.has_method("skip_phase2_cinematic"):
		_boss.skip_phase2_cinematic()

func show_cinematic_preview(subtitle_text: String, show_title: bool = true) -> void:
	_set_combat_hud_visible(false)
	if start_overlay:
		start_overlay.visible = false
	if cinematic_overlay:
		cinematic_overlay.visible = true
	if cinematic_subtitle_label:
		cinematic_subtitle_label.text = subtitle_text
	if cinematic_title_label:
		cinematic_title_label.visible = show_title

func hide_cinematic_preview() -> void:
	if cinematic_overlay:
		cinematic_overlay.visible = false
	if _game_started:
		_set_combat_hud_visible(true)

func _setup_pause_menu_button() -> void:
	menu_btn = Button.new()
	menu_btn.name = "MenuBtn"
	menu_btn.text = "MENU"
	menu_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_btn.offset_left = -92.0
	menu_btn.offset_top = 18.0
	menu_btn.offset_right = -18.0
	menu_btn.offset_bottom = 56.0
	menu_btn.add_theme_font_size_override("font_size", 14)
	_style_action_slot_button(menu_btn)
	menu_btn.pressed.connect(func(): show_start_menu())
	add_child(menu_btn)

func _style_circular_joystick() -> void:
	if not joy_base or not joy_knob:
		return
	# Replace raw square ColorRect look with sleek circular Elden Ring bronze-gold mobile thumbstick!
	if joy_base is ColorRect:
		(joy_base as ColorRect).color = Color(0, 0, 0, 0)
	if joy_knob is ColorRect:
		(joy_knob as ColorRect).color = Color(0, 0, 0, 0)

	var ring := Panel.new()
	ring.name = "JoystickRing"
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring_sb := StyleBoxFlat.new()
	ring_sb.bg_color = Color(0.08, 0.06, 0.05, 0.36)
	ring_sb.border_color = Color(0.78, 0.66, 0.42, 0.72)
	ring_sb.set_border_width_all(2)
	ring_sb.set_corner_radius_all(80)
	ring.add_theme_stylebox_override("panel", ring_sb)
	joy_base.add_child(ring)
	joy_base.move_child(ring, 0)

	var thumb := Panel.new()
	thumb.name = "KnobDisc"
	thumb.set_anchors_preset(Control.PRESET_FULL_RECT)
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_sb := StyleBoxFlat.new()
	knob_sb.bg_color = Color(0.86, 0.72, 0.44, 0.68)
	knob_sb.border_color = Color(1.0, 0.90, 0.64, 0.92)
	knob_sb.set_border_width_all(2)
	knob_sb.set_corner_radius_all(28)
	thumb.add_theme_stylebox_override("panel", knob_sb)
	joy_knob.add_child(thumb)

func _apply_mobile_safe_area() -> void:
	if not (OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")):
		return
	var safe := DisplayServer.get_display_safe_area()
	var win_size := DisplayServer.window_get_size()
	if win_size.x <= 0 or win_size.y <= 0:
		return
	var left_pad := clampf(float(safe.position.x) * 0.5, 0.0, 48.0)
	var right_pad := clampf(float(win_size.x - (safe.position.x + safe.size.x)) * 0.5, 0.0, 48.0)
	if left_pad > 0.0:
		if _great_rune_crest:
			_great_rune_crest.position.x += left_pad
		if player_bars:
			player_bars.offset_left += left_pad
			player_bars.offset_right += left_pad
		if joy_base:
			joy_base.offset_left += left_pad
			joy_base.offset_right += left_pad
	if right_pad > 0.0:
		var actions := get_node_or_null("TouchControls/Actions") as Control
		if actions:
			actions.offset_left -= right_pad
			actions.offset_right -= right_pad
		if menu_btn:
			menu_btn.offset_left -= right_pad
			menu_btn.offset_right -= right_pad

func _process(delta: float) -> void:
	if _cinematic_active:
		_cinematic_elapsed += delta
		if cinematic_subtitle_label:
			if _cinematic_elapsed < 2.2:
				cinematic_subtitle_label.text = "\"Mmm... Very well.\""
			elif _cinematic_elapsed < 4.4:
				cinematic_subtitle_label.text = "\"You... join the Serpent King, as family...\""
			else:
				cinematic_subtitle_label.text = "\"Together, we will devour the very gods!\""
		if cinematic_title_label:
			cinematic_title_label.visible = (_cinematic_elapsed >= 3.6)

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
	_great_rune_crest = TextureRect.new()
	_great_rune_crest.name = "GreatRuneCrest"
	_great_rune_crest.texture = TEX_GREAT_RUNE
	_great_rune_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_great_rune_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_great_rune_crest.position = Vector2(18.0, 14.0)
	_great_rune_crest.size = Vector2(52.0, 58.0)
	_great_rune_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_great_rune_crest)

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
	# Keyboard shortcuts for Start Menu, Cinematic Skip & Pause
	if event is InputEventKey and event.pressed and not event.echo:
		if _cinematic_active and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_ESCAPE):
			skip_cinematic()
			return
		if not _game_started and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
			start_game(false)
			return
		elif _game_started and event.keycode == KEY_ESCAPE and not end_overlay.visible:
			show_start_menu()
			return

	if _cinematic_active or not _game_started or not joy_base or not _player:
		return

	var vp_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			# Left 42% of screen dynamically activates mobile virtual joystick (never miss the thumbstick!)
			if _joy_touch_idx == -1 and event.position.x < vp_size.x * 0.42 and event.position.y > vp_size.y * 0.25:
				_joy_touch_idx = event.index
				_joy_center = event.position
				joy_base.global_position = _joy_center - joy_base.size * 0.5
				_update_joystick(event.position)
			# Upper-right open area allows gentle mobile camera swivel around Rykard
			elif _cam_touch_idx == -1 and event.position.x >= vp_size.x * 0.42 and event.position.y < vp_size.y * 0.65:
				_cam_touch_idx = event.index
		else:
			if event.index == _joy_touch_idx:
				_joy_touch_idx = -1
				_reset_joystick()
			elif event.index == _cam_touch_idx:
				_cam_touch_idx = -1
	elif event is InputEventScreenDrag:
		if event.index == _joy_touch_idx:
			_update_joystick(event.position)
		elif event.index == _cam_touch_idx and _cam and _cam.has_method("add_touch_yaw"):
			_cam.add_touch_yaw(-event.relative.x * 0.0045)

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
	if joy_base:
		joy_base.position = _joy_default_pos
		_joy_center = joy_base.global_position + joy_base.size * 0.5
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
