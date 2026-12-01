class_name CombatHUD
extends Control

# Coordinates the Combat HUD elements:
# - Clean, responsive single directional movement pad with inner floating thumbstick ring
# - Ergonomic action buttons (Dodge, Skill, Potion) with cooldown overlays
# - Reactive Top Bar (Smooth XP bar with Tween, Level badge, HP bar, Game speed 1x/2x, Pause, Currencies)
# - Right-Side Objective Column (Stage timer, Wave progress, Revive counter)
# - In-run Valkyrie Skill Draft Modal integration
# - Full-screen Combat Feedback toast announcements (Level Up, Skill Acquired, Boss Spawn, Boss Cleared)
# - Hardware Safe Area insets handling

signal pause_requested()

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

@export var move_joystick: MobileVirtualJoystick
@export var skill_draft_modal: SkillDraftModal = null
@export var feedback_banner: PanelContainer = null
@export var feedback_label: Label = null

@export var player_hp_bar: ProgressBar
@export var player_hp_label: Label
@export var floor_level_label: Label
@export var floor_theme_label: Label
@export var gold_label: Label
@export var shades_label: Label

@export var boss_bar: ProgressBar
@export var boss_label: Label

@export var btn_dodge: Button
@export var btn_skill: Button
@export var btn_potion: Button
@export var potion_count_label: Label
@export var btn_pause: Button
@export var btn_speed: Button = null
@export var xp_bar: ProgressBar = null
@export var xp_label: Label = null
@export var timer_label: Label = null
@export var wave_objective_label: Label = null
@export var revive_objective_label: Label = null

var player_ref: PlayerController
var battle_seconds: float = 0.0
var _last_displayed_second: int = -1
var current_speed_scale: float = 1.0
var feedback_tween: Tween = null
var _hp_tween: Tween = null
var _xp_tween: Tween = null
var _pending_drafts: int = 0
var _last_boss_status_visible: bool = false

func _process(delta: float) -> void:
	var boss_status_visible := (boss_label != null and boss_label.visible) or (boss_bar != null and boss_bar.visible)
	if boss_status_visible != _last_boss_status_visible:
		_last_boss_status_visible = boss_status_visible
		_apply_safe_area()
	battle_seconds += delta
	var total_secs := int(battle_seconds)
	if timer_label and total_secs != _last_displayed_second:
		_last_displayed_second = total_secs
		@warning_ignore("integer_division")
		var mins := total_secs / 60
		var secs := total_secs % 60
		timer_label.text = "%02d:%02d" % [mins, secs]

func _ready() -> void:
	_apply_safe_area()
	if not get_tree().root.size_changed.is_connected(_apply_safe_area):
		get_tree().root.size_changed.connect(_apply_safe_area)
	if skill_draft_modal and not skill_draft_modal.skill_chosen.is_connected(_on_skill_draft_chosen):
		skill_draft_modal.skill_chosen.connect(_on_skill_draft_chosen)
		
	if btn_dodge:
		btn_dodge.icon = TextureLoader.get_texture("res://assets/art/ui/btn_dash.png")
		btn_dodge.expand_icon = true
	if btn_skill:
		btn_skill.icon = TextureLoader.get_texture("res://assets/art/ui/btn_skill.png")
		btn_skill.expand_icon = true
	if btn_potion:
		btn_potion.icon = TextureLoader.get_texture("res://assets/art/ui/btn_potion.png")
		btn_potion.expand_icon = true
	_apply_action_button_styles()
	_create_action_button_overlays()
	_apply_hud_panels()
		
	_connect_signals()
	_apply_hud_readability()
	_apply_safe_area()
	_update_displays()

func setup(player: PlayerController) -> void:
	player_ref = player
	if is_instance_valid(player_ref):
		player_ref.move_joystick = move_joystick
		if not player_ref.dodge_cooldown_updated.is_connected(_on_dodge_cooldown):
			player_ref.dodge_cooldown_updated.connect(_on_dodge_cooldown)
		if not player_ref.skill_cooldown_updated.is_connected(_on_skill_cooldown):
			player_ref.skill_cooldown_updated.connect(_on_skill_cooldown)
		if not player_ref.active_skill_used.is_connected(_on_active_skill_used):
			player_ref.active_skill_used.connect(_on_active_skill_used)
		if not player_ref.passive_triggered.is_connected(_on_passive_triggered):
			player_ref.passive_triggered.connect(_on_passive_triggered)
		_configure_hero_skill_button()
		_on_dodge_cooldown(player_ref.dodge_timer, player_ref.dodge_cooldown)
		_on_skill_cooldown(player_ref.skill_timer, player_ref.skill_cooldown)

func _connect_signals() -> void:
	if btn_dodge:
		btn_dodge.pressed.connect(_on_dodge_pressed)
	if btn_skill:
		btn_skill.pressed.connect(_on_skill_pressed)
	if btn_potion:
		btn_potion.pressed.connect(_on_potion_pressed)
	if btn_pause:
		btn_pause.pressed.connect(func():
			hide_announcement()
			pause_requested.emit()
		)
	if btn_speed:
		btn_speed.pressed.connect(_on_speed_toggle)
		
	GameManager.player_hp_changed.connect(_on_hp_changed)
	GameManager.gold_changed.connect(func(g: int): if gold_label: gold_label.text = str(g))
	GameManager.run_shades_changed.connect(func(s: int): if shades_label: shades_label.text = str(s))
	GameManager.potion_count_changed.connect(_on_potion_count_changed)
	
	# XP and Level Progression signals
	GameManager.run_xp_changed.connect(_on_xp_changed)
	GameManager.run_level_up.connect(_on_level_up)
	GameManager.run_skill_applied.connect(_on_skill_applied)
	GameManager.run_skill_evolved.connect(_on_skill_evolved)

func _update_displays() -> void:
	if floor_level_label:
		var lvl_str := "BOSS" if GameManager.level_number == 5 else ("Level %d" % GameManager.level_number)
		floor_level_label.text = "FLOOR %d — %s" % [GameManager.floor_number, lvl_str]
	if gold_label:
		gold_label.text = str(GameManager.run_gold)
	if shades_label:
		shades_label.text = str(GameManager.run_shades)
	if potion_count_label:
		potion_count_label.text = "x%d" % GameManager.potions
	_on_potion_count_changed(GameManager.potions)
	_on_hp_changed(GameManager.player_hp, GameManager.player_max_hp)
	_on_xp_changed(GameManager.run_xp, GameManager.run_xp_to_next)
	update_revives_display()


func set_floor_theme_name(theme_name: String) -> void:
	if floor_theme_label:
		floor_theme_label.text = theme_name.to_upper()


func _on_speed_toggle() -> void:
	current_speed_scale = 2.0 if current_speed_scale == 1.0 else 1.0
	Engine.time_scale = current_speed_scale
	if btn_speed:
		btn_speed.text = "x%d" % int(current_speed_scale)
	if AudioManager:
		AudioManager.play_sfx("ui_click")

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _on_hp_changed(curr: float, max_v: float) -> void:
	if player_hp_bar:
		player_hp_bar.max_value = max_v
		var ratio: float = clampf(curr / max_v, 0.0, 1.0) if max_v > 0.0 else 0.0
		var fill_color := Color(0.82, 0.20, 0.24, 1.0)
		if ratio > 0.55:
			fill_color = Color(0.18, 0.72, 0.43, 1.0)
		elif ratio > 0.25:
			fill_color = Color(0.96, 0.58, 0.20, 1.0)
		player_hp_bar.add_theme_stylebox_override("fill", _make_hp_fill_style(fill_color))
		player_hp_bar.add_theme_stylebox_override("background", _make_hp_track_style())
		if _hp_tween and _hp_tween.is_valid():
			_hp_tween.kill()
		_hp_tween = create_tween()
		_hp_tween.tween_property(player_hp_bar, "value", curr, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if player_hp_label:
		player_hp_label.text = "%d / %d" % [int(curr), int(max_v)]
		player_hp_label.modulate = Color(1.0, 0.72, 0.72, 1.0) if max_v > 0.0 and curr / max_v <= 0.25 else Color.WHITE
	_refresh_potion_button_state(curr, max_v)

func _make_hp_fill_style(fill_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = fill_color.lightened(0.22)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	return style

func _make_hp_track_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.065, 0.09, 0.98)
	style.border_color = Color(0.30, 0.34, 0.43, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	return style

func _on_xp_changed(curr_xp: float, max_xp: float) -> void:
	if xp_bar:
		xp_bar.max_value = max_xp
		if _xp_tween and _xp_tween.is_valid():
			_xp_tween.kill()
		_xp_tween = create_tween()
		_xp_tween.tween_property(xp_bar, "value", curr_xp, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if xp_label:
		xp_label.text = "XP %d / %d (Lv.%d)" % [int(curr_xp), int(max_xp), GameManager.run_player_level]

func _on_level_up(new_lvl: int) -> void:
	show_announcement("✦ LEVEL UP! (Lv.%d) Choose a Blessing ✦" % new_lvl, 2.2, Color(1.0, 0.88, 0.3))
	if not skill_draft_modal:
		return
	if skill_draft_modal.visible or _pending_drafts > 0:
		_pending_drafts += 1
		return
	_pending_drafts = 1
	# Brief delay to allow level-up chime, then present draft modal
	get_tree().create_timer(0.35, true, false, true).timeout.connect(func():
		if is_instance_valid(skill_draft_modal) and not skill_draft_modal.visible:
			_pending_drafts = maxi(0, _pending_drafts - 1)
			skill_draft_modal.show_draft()
	)


func _on_skill_draft_chosen(_offer: Dictionary) -> void:
	if _pending_drafts <= 0 or not is_instance_valid(skill_draft_modal):
		return
	_pending_drafts -= 1
	call_deferred("_present_queued_draft")


func _present_queued_draft() -> void:
	if is_instance_valid(skill_draft_modal) and not skill_draft_modal.visible:
		skill_draft_modal.show_draft()

func _on_skill_applied(skill_id: String, new_lvl: int) -> void:
	var skill_data := RunSkillDatabase.get_skill(skill_id)
	var s_name := skill_data.name if skill_data else skill_id.capitalize()
	show_announcement("✦ Blessing Acquired: %s (Rank %d) ✦" % [s_name, new_lvl], 2.4, Color(0.4, 1.0, 0.6))
	update_revives_display()


func _on_skill_evolved(_evolution_id: String, evolution_name: String) -> void:
	show_announcement("✦ SKILL EVOLVED: %s ✦" % evolution_name, 3.0, Color(1.0, 0.72, 0.25))

func update_wave_progress(current_w: int, total_w: int, enemies_left: int = -1) -> void:
	if wave_objective_label:
		if enemies_left >= 0:
			wave_objective_label.text = "ENEMIES LEFT\n%d" % enemies_left
		else:
			wave_objective_label.text = "WAVE %d / %d" % [current_w, total_w]

func update_revives_display() -> void:
	if revive_objective_label:
		var revs: int = GameManager.get_available_revives()
		revive_objective_label.text = "REVIVES\n%d" % revs
		revive_objective_label.modulate = Color(0.48, 0.95, 0.68) if revs > 0 else Color(0.76, 0.78, 0.86)

func show_announcement(msg: String, duration: float = 2.0, col: Color = Color.WHITE) -> void:
	if not feedback_banner or not feedback_label:
		return
	if get_tree().paused:
		return
		
	feedback_label.text = msg
	feedback_label.modulate = col
	feedback_banner.visible = true
	feedback_banner.pivot_offset = feedback_banner.size * 0.5
	feedback_banner.scale = Vector2(0.9, 0.9)
	feedback_banner.modulate.a = 0.0
	
	if feedback_tween and feedback_tween.is_valid():
		feedback_tween.kill()
		
	feedback_tween = create_tween()
	# Pop in
	feedback_tween.tween_property(feedback_banner, "scale", Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	feedback_tween.parallel().tween_property(feedback_banner, "modulate:a", 1.0, 0.15)
	# Linger
	feedback_tween.tween_interval(duration)
	# Fade out
	feedback_tween.tween_property(feedback_banner, "modulate:a", 0.0, 0.3)
	feedback_tween.tween_callback(func(): feedback_banner.visible = false)

func hide_announcement() -> void:
	if feedback_tween and feedback_tween.is_valid():
		feedback_tween.kill()
	if feedback_banner:
		feedback_banner.visible = false
		feedback_banner.modulate.a = 0.0

func _on_dodge_pressed() -> void:
	if is_instance_valid(player_ref):
		player_ref.trigger_dodge()

func _on_skill_pressed() -> void:
	if is_instance_valid(player_ref):
		player_ref.trigger_active_skill()

func _configure_hero_skill_button() -> void:
	if not btn_skill:
		return
	var character: CharacterData = GameManager.current_character
	if not character:
		return
	var action_label := btn_skill.get_node_or_null("ActionLabel") as Label
	if action_label:
		var short_names := {
			"Grimoire Nova": "NOVA",
			"Shadow Flurry": "FLURRY",
			"Chain Lightning": "CHAIN",
			"Soul Swarm": "SWARM"
		}
		action_label.text = str(short_names.get(character.active_skill_name, "SKILL"))
	btn_skill.tooltip_text = "%s\n%s\nCooldown: %.1fs" % [character.active_skill_name, character.active_desc, character.active_skill_cooldown]

func _on_active_skill_used(skill_name: String, skill_color: Color) -> void:
	show_announcement("✦ %s! ✦" % skill_name.to_upper(), 1.35, skill_color)

func _on_passive_triggered(passive_name: String, passive_color: Color) -> void:
	show_announcement("⚡ %s! ⚡" % passive_name, 1.1, passive_color)

func _on_potion_pressed() -> void:
	if GameManager.use_potion():
		_refresh_potion_button_state()

func _on_dodge_cooldown(current: float, max_v: float) -> void:
	_update_action_cooldown(btn_dodge, current, max_v)

func _on_skill_cooldown(current: float, max_v: float) -> void:
	_update_action_cooldown(btn_skill, current, max_v)

func _update_action_cooldown(button: Button, current: float, max_v: float) -> void:
	if not button:
		return
	var cooldown_label := button.get_node_or_null("CooldownLabel") as Label
	var cooldown_bar := button.get_node_or_null("CooldownBar") as ProgressBar
	var is_cooling := current > 0.0
	button.disabled = is_cooling
	button.text = ""
	if cooldown_label:
		cooldown_label.text = "%.1f" % current if is_cooling else ""
		cooldown_label.visible = is_cooling
	if cooldown_bar:
		cooldown_bar.max_value = maxf(max_v, 0.01)
		cooldown_bar.value = clampf(max_v - current, 0.0, max_v)
		cooldown_bar.visible = is_cooling

func _create_action_button_overlays() -> void:
	_add_action_button_overlay(btn_dodge, "DODGE")
	_add_action_button_overlay(btn_skill, "SKILL")
	_add_action_button_overlay(btn_potion, "POTION")

func _add_action_button_overlay(button: Button, action_name: String) -> void:
	if not button:
		return
	button.text = ""
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var action_label := Label.new()
	action_label.name = "ActionLabel"
	action_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	action_label.offset_top = -24.0
	action_label.offset_bottom = -5.0
	action_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	action_label.text = action_name
	action_label.add_theme_font_size_override("font_size", 11)
	action_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0, 0.98))
	action_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 1.0))
	action_label.add_theme_constant_override("shadow_offset_x", 1)
	action_label.add_theme_constant_override("shadow_offset_y", 1)
	button.add_child(action_label)

	var cooldown_label := Label.new()
	cooldown_label.name = "CooldownLabel"
	cooldown_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cooldown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cooldown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cooldown_label.add_theme_font_size_override("font_size", 19)
	cooldown_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	cooldown_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 1.0))
	cooldown_label.add_theme_constant_override("outline_size", 3)
	cooldown_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 1.0))
	cooldown_label.visible = false
	button.add_child(cooldown_label)

	var cooldown_bar := ProgressBar.new()
	cooldown_bar.name = "CooldownBar"
	cooldown_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cooldown_bar.offset_left = 18.0
	cooldown_bar.offset_top = -4.0
	cooldown_bar.offset_right = -18.0
	cooldown_bar.offset_bottom = -1.0
	cooldown_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cooldown_bar.show_percentage = false
	cooldown_bar.visible = false
	cooldown_bar.add_theme_stylebox_override("background", _make_bar_style(Color(0.025, 0.03, 0.05, 0.9), Color(0.3, 0.34, 0.43, 0.8), 2))
	cooldown_bar.add_theme_stylebox_override("fill", _make_bar_style(Color(0.9, 0.78, 0.38, 1.0), Color(1.0, 0.9, 0.55, 1.0), 0))
	button.add_child(cooldown_bar)

func _apply_hud_panels() -> void:
	var top_plate := get_node_or_null("TopPlate") as Panel
	if top_plate:
		top_plate.add_theme_stylebox_override("panel", _make_panel_style(Color(0.025, 0.035, 0.065, 0.90), Color(0.52, 0.42, 0.23, 0.82), 1, 18))
	for path in ["RightObjectiveColumn/TimerBadge", "RightObjectiveColumn/WaveBadge", "RightObjectiveColumn/ReviveBadge"]:
		var panel := get_node_or_null(path) as Panel
		if panel:
			panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.035, 0.045, 0.075, 0.91), Color(0.36, 0.42, 0.56, 0.78), 1, 12))
	if boss_bar:
		boss_bar.add_theme_stylebox_override("background", _make_bar_style(Color(0.07, 0.025, 0.045, 0.98), Color(0.58, 0.18, 0.24, 0.95), 1))
		boss_bar.add_theme_stylebox_override("fill", _make_bar_style(Color(0.78, 0.12, 0.22, 1.0), Color(1.0, 0.48, 0.48, 1.0), 1))
	if btn_pause:
		_style_utility_button(btn_pause, Color(0.075, 0.09, 0.14, 0.98), Color(0.88, 0.76, 0.42, 1.0))
	if btn_speed:
		_style_utility_button(btn_speed, Color(0.055, 0.12, 0.18, 0.98), Color(0.38, 0.78, 0.94, 1.0))
	if xp_bar:
		xp_bar.add_theme_stylebox_override("background", _make_bar_style(Color(0.025, 0.04, 0.075, 0.98), Color(0.28, 0.42, 0.62, 0.85), 1))
	if player_hp_bar:
		player_hp_bar.add_theme_stylebox_override("background", _make_bar_style(Color(0.035, 0.04, 0.06, 0.98), Color(0.48, 0.5, 0.58, 0.9), 1))

func _style_utility_button(button: Button, fill: Color, accent: Color) -> void:
	if not button:
		return
	button.add_theme_stylebox_override("normal", _make_action_style(fill, accent, 1))
	button.add_theme_stylebox_override("hover", _make_action_style(fill.lightened(0.16), accent.lightened(0.12), 2))
	button.add_theme_stylebox_override("pressed", _make_action_style(fill.darkened(0.18), accent, 2))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", accent)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.focus_mode = Control.FOCUS_NONE

func _make_panel_style(fill: Color, outline: Color, outline_width: int, corner_radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(outline_width)
	style.set_corner_radius_all(corner_radius)
	style.set_content_margin_all(8.0)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
	style.shadow_size = 5
	return style

func _make_bar_style(fill: Color, outline: Color, outline_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(outline_width)
	style.set_corner_radius_all(6)
	return style

func _refresh_potion_button_state(current_hp: float = -1.0, max_hp: float = -1.0) -> void:
	if not btn_potion:
		return
	var hp := GameManager.player_hp if current_hp < 0.0 else current_hp
	var hp_max := GameManager.player_max_hp if max_hp < 0.0 else max_hp
	var has_potions := GameManager.potions > 0
	var can_heal := hp > 0.0 and hp < hp_max - 0.5
	btn_potion.disabled = not has_potions or not can_heal

func _on_potion_count_changed(count: int) -> void:
	if potion_count_label:
		potion_count_label.text = "x%d" % count
	_refresh_potion_button_state()

func _apply_safe_area() -> void:
	var viewport_size := size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = Vector2(720.0, 1280.0)
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(viewport_size)
	var top_inset: float = float(safe.get("top", 44.0))
	var bot_inset: float = float(safe.get("bottom", 24.0))
	var right_inset: float = float(safe.get("right", 12.0))
	var left_inset: float = float(safe.get("left", 12.0))
	var ui_scale := clampf(minf(viewport_size.x / 720.0, viewport_size.y / 1280.0), 0.78, 1.08)
	var top_height := (212.0 if _last_boss_status_visible else 168.0) * ui_scale

	var top_container := get_node_or_null("TopContainer") as Control
	var top_plate := get_node_or_null("TopPlate") as Control
	var min_top_h := top_container.get_combined_minimum_size().y + 14.0 if top_container else top_height
	var effective_top_h := maxf(top_height, min_top_h)
	if top_plate:
		top_plate.offset_top = top_inset + 2.0
		top_plate.offset_bottom = top_inset + effective_top_h + 6.0
		top_plate.offset_left = left_inset + 4.0
		top_plate.offset_right = -(right_inset + 4.0)
	if top_container:
		top_container.offset_top = top_inset + 6.0
		top_container.offset_bottom = top_inset + effective_top_h
		top_container.offset_left = left_inset + 8.0
		top_container.offset_right = -(right_inset + 8.0)

	var right_col := get_node_or_null("RightObjectiveColumn") as Control
	if right_col:
		right_col.offset_top = top_inset + effective_top_h + 12.0
		right_col.offset_right = -(right_inset + 8.0)
		right_col.offset_left = -(right_inset + 108.0 * ui_scale)
		right_col.offset_bottom = -(bot_inset + 304.0 * ui_scale)

	if feedback_banner:
		var max_banner_w := maxf(240.0, viewport_size.x - left_inset - right_inset - 128.0 * ui_scale)
		var banner_half := clampf(max_banner_w * 0.5, 120.0, 260.0)
		var banner_center_offset := -56.0 * ui_scale
		feedback_banner.anchor_left = 0.5
		feedback_banner.anchor_right = 0.5
		feedback_banner.offset_left = banner_center_offset - banner_half
		feedback_banner.offset_right = banner_center_offset + banner_half
		feedback_banner.offset_top = top_inset + effective_top_h + 12.0
		feedback_banner.offset_bottom = feedback_banner.offset_top + 56.0 * ui_scale
		if feedback_label:
			feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			feedback_label.add_theme_font_size_override("font_size", 17 if viewport_size.x < 800.0 else 21)
		right_col.add_theme_constant_override("separation", int(9.0 * ui_scale))

	var action_btns := get_node_or_null("ActionButtons") as Control
	if action_btns:
		action_btns.offset_bottom = -(bot_inset + 8.0)
		action_btns.offset_top = -(bot_inset + 292.0 * ui_scale)
		action_btns.offset_right = -(right_inset + 8.0)
		action_btns.offset_left = -(right_inset + 244.0 * ui_scale)
		_set_action_button_geometry(btn_dodge, 120.0, 165.0, 208.0, 253.0, ui_scale)
		_set_action_button_geometry(btn_skill, 18.0, 105.0, 106.0, 193.0, ui_scale)
		_set_action_button_geometry(btn_potion, 125.0, 65.0, 201.0, 141.0, ui_scale)
		if move_joystick:
			move_joystick.clamp_radius = 85.0 * ui_scale
			move_joystick.queue_redraw()

	if feedback_banner:
		var half_width := minf(260.0, maxf(140.0, (viewport_size.x - left_inset - right_inset - 32.0) * 0.5))
		feedback_banner.offset_left = -half_width
		feedback_banner.offset_right = half_width
		feedback_banner.offset_top = top_inset + top_height + 24.0
		feedback_banner.offset_bottom = top_inset + top_height + 84.0

	_apply_hud_readability()

func _set_action_button_geometry(button: Button, left: float, top: float, right: float, bottom: float, scale_factor: float) -> void:
	if not button:
		return
	button.offset_left = left * scale_factor
	button.offset_top = top * scale_factor
	button.offset_right = right * scale_factor
	button.offset_bottom = bottom * scale_factor
	button.custom_minimum_size = Vector2((right - left) * scale_factor, (bottom - top) * scale_factor)

func _apply_hud_readability() -> void:
	# Strong type hierarchy: floor identity first, health/XP second, utility last.
	var ui_scale := clampf(minf(get_viewport_rect().size.x / 720.0, get_viewport_rect().size.y / 1280.0), 0.82, 1.08)
	_set_label_font_size(floor_level_label, int(24 * ui_scale))
	_set_label_font_size(floor_theme_label, int(15 * ui_scale))
	_set_label_font_size(player_hp_label, int(18 * ui_scale))
	_set_label_font_size(gold_label, int(18 * ui_scale))
	_set_label_font_size(shades_label, int(18 * ui_scale))
	_set_label_font_size(xp_label, int(16 * ui_scale))
	_set_label_font_size(timer_label, int(18 * ui_scale))
	_set_label_font_size(wave_objective_label, int(14 * ui_scale))
	_set_label_font_size(revive_objective_label, int(14 * ui_scale))
	_set_label_font_size(feedback_label, int(20 * ui_scale))
	_set_button_font_size(btn_dodge, int(18 * ui_scale))
	_set_button_font_size(btn_skill, int(18 * ui_scale))
	_set_button_font_size(btn_potion, int(16 * ui_scale))
	_set_button_font_size(btn_pause, int(20 * ui_scale))
	_set_button_font_size(btn_speed, int(18 * ui_scale))
	for action_button in [btn_dodge, btn_skill, btn_potion]:
		if action_button:
			var action_label := action_button.get_node_or_null("ActionLabel") as Label
			var cooldown_label := action_button.get_node_or_null("CooldownLabel") as Label
			_set_label_font_size(action_label, maxi(9, int(11 * ui_scale)))
			_set_label_font_size(cooldown_label, maxi(15, int(19 * ui_scale)))

func _set_label_font_size(label: Label, size: int) -> void:
	if label:
		label.add_theme_font_size_override("font_size", size)

func _set_button_font_size(button: Button, size: int) -> void:
	if button:
		button.add_theme_font_size_override("font_size", size)
		button.focus_mode = Control.FOCUS_NONE

func _apply_action_button_styles() -> void:
	_style_action_button(btn_skill, Color(0.22, 0.16, 0.38, 0.96), Color(0.68, 0.42, 1.0, 1.0))
	_style_action_button(btn_dodge, Color(0.12, 0.26, 0.38, 0.96), Color(0.35, 0.82, 1.0, 1.0))
	_style_action_button(btn_potion, Color(0.24, 0.20, 0.12, 0.96), Color(1.0, 0.76, 0.30, 1.0))

func _style_action_button(button: Button, base_color: Color, accent_color: Color) -> void:
	if not button:
		return
	button.add_theme_stylebox_override("normal", _make_action_style(base_color, accent_color, 2))
	button.add_theme_stylebox_override("hover", _make_action_style(base_color.lightened(0.14), accent_color.lightened(0.08), 3))
	button.add_theme_stylebox_override("pressed", _make_action_style(base_color.darkened(0.18), accent_color, 3))
	button.add_theme_stylebox_override("disabled", _make_action_style(Color(0.10, 0.11, 0.14, 0.94), Color(0.42, 0.43, 0.50, 0.72), 1))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", accent_color)
	button.add_theme_color_override("font_disabled_color", Color(0.72, 0.74, 0.8, 0.95))
	button.focus_mode = Control.FOCUS_NONE
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _make_action_style(fill: Color, outline: Color, outline_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(outline_width)
	style.set_corner_radius_all(42)
	style.set_content_margin_all(6.0)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 2)
	return style
