class_name PlayerNameSetupModal
extends Control

signal name_confirmed(player_name: String)
signal cancelled()

@export var lbl_title: Label
@export var lbl_description: Label
@export var lbl_champion: Label
@export var name_input: LineEdit
@export var lbl_error: Label
@export var btn_confirm: Button
@export var btn_cancel: Button

var _is_edit_mode: bool = false
var _has_attempted_submit: bool = false
var _card: PanelContainer = null

func _ready() -> void:
	visible = false
	_card = get_node_or_null("CenterContainer/Card") as PanelContainer
	_apply_responsive_layout()
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)
	if btn_confirm and not btn_confirm.pressed.is_connected(_submit_name):
		btn_confirm.pressed.connect(_submit_name)
	if btn_cancel and not btn_cancel.pressed.is_connected(cancel_modal):
		btn_cancel.pressed.connect(cancel_modal)
	if name_input:
		name_input.max_length = 16
		if not name_input.text_changed.is_connected(_on_name_changed):
			name_input.text_changed.connect(_on_name_changed)
		if not name_input.text_submitted.is_connected(_on_name_submitted):
			name_input.text_submitted.connect(_on_name_submitted)
	if lbl_error:
		lbl_error.visible = false

func _apply_responsive_layout() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var center := get_node_or_null("CenterContainer") as CenterContainer
	if center:
		center.offset_left = -8.0
		center.offset_right = 8.0
	if _card:
		_card.custom_minimum_size = Vector2(maxf(240.0, minf(520.0, viewport_size.x - 16.0)), clampf(viewport_size.y * 0.34, 320.0, 390.0))
	var scale := clampf(viewport_size.x / 420.0, 0.82, 1.0)
	if lbl_title:
		lbl_title.add_theme_font_size_override("font_size", roundi(25.0 * scale))
	if lbl_description:
		lbl_description.add_theme_font_size_override("font_size", roundi(15.0 * scale))
	if name_input:
		name_input.add_theme_font_size_override("font_size", roundi(21.0 * scale))

func open_modal(champion_name: String = "", edit_mode: bool = false) -> void:
	_is_edit_mode = edit_mode
	_has_attempted_submit = false
	if lbl_title:
		lbl_title.text = "EDIT YOUR SUMMONER NAME" if edit_mode else "NAME YOUR SUMMONER"
	if lbl_description:
		lbl_description.text = "This name will appear on your profile and throughout your journey." if edit_mode else "Your chosen champion is ready. Choose the name that will represent you in the Abyss."
	if lbl_champion:
		lbl_champion.text = ("CHOSEN CHAMPION  •  " + champion_name.to_upper()) if not champion_name.is_empty() else "YOUR JOURNEY BEGINS"
	if name_input:
		name_input.text = SaveManager.player_name if edit_mode and SaveManager else ""
	if btn_confirm:
		btn_confirm.text = "SAVE NAME" if edit_mode else "CONFIRM NAME"
	if btn_cancel:
		btn_cancel.visible = edit_mode
	if lbl_error:
		lbl_error.text = ""
		lbl_error.visible = false
	visible = true
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	call_deferred("_focus_name_input")

func _focus_name_input() -> void:
	if visible and is_instance_valid(name_input):
		name_input.grab_focus()
		name_input.caret_column = name_input.text.length()

func _on_name_changed(_value: String) -> void:
	if not lbl_error or not name_input:
		return
	var error := SaveManager.get_player_name_validation_error(name_input.text) if SaveManager else "Profile service is unavailable."
	lbl_error.text = error
	lbl_error.visible = not error.is_empty() and (not name_input.text.strip_edges().is_empty() or _has_attempted_submit)

func _on_name_submitted(_value: String) -> void:
	_submit_name()

func _show_error(message: String) -> void:
	if lbl_error:
		lbl_error.text = message
		lbl_error.visible = true
	if AudioManager:
		AudioManager.play_sfx("ui_error")

func _submit_name() -> void:
	_has_attempted_submit = true
	if not SaveManager:
		_show_error("Profile service is unavailable. Please try again.")
		return
	var validation_error := SaveManager.get_player_name_validation_error(name_input.text if name_input else "")
	if not validation_error.is_empty():
		_show_error(validation_error)
		return
	if not SaveManager.set_player_name(name_input.text):
		_show_error("The name could not be saved. Please try again.")
		return
	var confirmed_name := SaveManager.player_name
	visible = false
	if AudioManager:
		AudioManager.play_sfx("upgrade")
	name_confirmed.emit(confirmed_name)

func cancel_modal() -> void:
	if not visible or not _is_edit_mode:
		return
	visible = false
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	cancelled.emit()
