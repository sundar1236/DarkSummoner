class_name IntroScreen
extends Control

# Cinematic opening splash screen for Dark Summoner: Abyssal Altar.
# Displays the Abyssal Tower splash keyart, dark-fantasy logo, loading seal bar,
# dynamic hunter status badge, and tap-to-enter interaction with safe tween lifecycles.

signal intro_completed()

@export var logo_rect: TextureRect
@export var subtitle_label: Label
@export var prompt_label: Label
@export var btn_skip: Button
@export var status_label: Label
@export var loading_bar: ProgressBar
@export var profile_pill_label: Label
@export var version_label: Label

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

var _has_proceeded: bool = false
var _entrance_tween: Tween = null
var _progress_tween: Tween = null
var _prompt_tween: Tween = null
var _pulse_tween: Tween = null


func _ready() -> void:
	if btn_skip and not btn_skip.pressed.is_connected(_on_proceed):
		btn_skip.pressed.connect(_on_proceed)

	_refresh_profile_badge()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)

	if AudioManager:
		AudioManager.play_ambience(true)
		AudioManager.play_music("none")

	_animate_entrance()
	_animate_loading_seal()
	_start_prompt_pulse()

func _apply_responsive_layout() -> void:
	var vp := size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var top_inset := float(safe.get("top", 24.0))
	var bot_inset := float(safe.get("bottom", 20.0))
	var left_inset := float(safe.get("left", 14.0))
	var right_inset := float(safe.get("right", 14.0))

	var top_bar := get_node_or_null("TopBar") as Control
	if top_bar:
		top_bar.offset_top = top_inset + 6.0
		top_bar.offset_bottom = top_inset + 50.0
		top_bar.offset_left = left_inset + 10.0
		top_bar.offset_right = -(right_inset + 10.0)

	var header_block := get_node_or_null("HeaderLogoBlock") as Control
	if header_block:
		var logo_w := clampf(vp.x - left_inset - right_inset - 40.0, 260.0, 520.0)
		var logo_h := clampf(vp.y * 0.20, 140.0, 260.0)
		header_block.offset_left = -logo_w * 0.5
		header_block.offset_right = logo_w * 0.5
		header_block.offset_top = top_inset + 44.0
		header_block.offset_bottom = top_inset + 44.0 + logo_h + 44.0
		if logo_rect:
			logo_rect.custom_minimum_size = Vector2(logo_w, logo_h)
			logo_rect.pivot_offset = Vector2(logo_w * 0.5, logo_h * 0.5)

	var bottom_block := get_node_or_null("BottomBlock") as Control
	if bottom_block:
		var side_pad := clampf(vp.x * 0.08, 24.0, 72.0)
		bottom_block.offset_left = maxf(left_inset + 12.0, side_pad)
		bottom_block.offset_right = -maxf(right_inset + 12.0, side_pad)
		bottom_block.offset_bottom = -maxf(20.0, bot_inset + 8.0)
		bottom_block.offset_top = -(maxf(20.0, bot_inset + 8.0) + clampf(vp.y * 0.25, 220.0, 310.0))

	var embers := get_node_or_null("EmberParticles") as CPUParticles2D
	if embers:
		embers.position = Vector2(vp.x * 0.5, vp.y - 20.0)
		embers.emission_rect_extents = Vector2(vp.x * 0.48, 20.0)


func _exit_tree() -> void:
	_kill_active_tweens()


func _refresh_profile_badge() -> void:
	if profile_pill_label and SaveManager:
		var hunter_name: String = SaveManager.player_name if not SaveManager.player_name.is_empty() else "WANDERER"
		var hunter_lvl: int = maxi(1, int(SaveManager.player_level))
		profile_pill_label.text = "%s • Lv. %d • Abyssal Sanctuary" % [hunter_name, hunter_lvl]
	if version_label:
		version_label.text = "DARK SUMMONER • v1.0.0"


func _kill_active_tweens() -> void:
	for tw in [_entrance_tween, _progress_tween, _prompt_tween, _pulse_tween]:
		if tw and is_instance_valid(tw):
			tw.kill()
	_entrance_tween = null
	_progress_tween = null
	_prompt_tween = null
	_pulse_tween = null


func _animate_entrance() -> void:
	if logo_rect:
		logo_rect.modulate.a = 0.0
		logo_rect.scale = Vector2(0.92, 0.92)
		logo_rect.pivot_offset = logo_rect.size * 0.5 if logo_rect.size != Vector2.ZERO else Vector2(230, 125)

	if subtitle_label:
		subtitle_label.modulate.a = 0.0

	_entrance_tween = create_tween()
	if logo_rect:
		_entrance_tween.tween_property(logo_rect, "modulate:a", 1.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_entrance_tween.parallel().tween_property(logo_rect, "scale", Vector2(1.0, 1.0), 0.95).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if subtitle_label:
		_entrance_tween.tween_property(subtitle_label, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _animate_loading_seal() -> void:
	if not loading_bar:
		return
	loading_bar.value = 0.0
	if status_label:
		status_label.text = "UNSEALING THE ABYSSAL TOWER..."
	_progress_tween = create_tween()
	_progress_tween.tween_property(loading_bar, "value", 100.0, 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_progress_tween.tween_callback(func():
		if not is_instance_valid(self) or _has_proceeded:
			return
		if is_instance_valid(status_label):
			status_label.text = "THE ABYSSAL SEAL IS OPEN"
	)


func _start_prompt_pulse() -> void:
	if not prompt_label:
		return
	prompt_label.modulate.a = 0.0
	_prompt_tween = create_tween()
	_prompt_tween.tween_interval(0.55)
	_prompt_tween.tween_property(prompt_label, "modulate:a", 1.0, 0.55)
	_prompt_tween.tween_callback(func():
		if not is_instance_valid(self) or not is_instance_valid(prompt_label) or _has_proceeded:
			return
		_pulse_tween = create_tween().set_loops()
		_pulse_tween.tween_property(prompt_label, "modulate:a", 0.42, 0.85).set_trans(Tween.TRANS_SINE)
		_pulse_tween.tween_property(prompt_label, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE)
	)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			accept_event()
			return
		accept_event()
		_on_proceed()
	elif event is InputEventScreenTouch and event.pressed:
		accept_event()
		_on_proceed()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER):
		accept_event()
		_on_proceed()


func skip_intro() -> void:
	_on_proceed()


func _on_proceed() -> void:
	if _has_proceeded:
		return
	_has_proceeded = true
	_kill_active_tweens()

	if AudioManager:
		AudioManager.play_sfx("ui_click")

	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fade.tween_callback(func():
		if not is_instance_valid(self):
			return
		intro_completed.emit()
	)
