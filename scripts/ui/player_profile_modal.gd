class_name PlayerProfileModal
extends Control

# Hunter Profile & Account Status Modal for Dark Summoner.
# Features weathered gothic iron frames, double gold borders, dark slate textures,
# 3D gold-and-ruby ritual sword icon, Combat Power banner, and progression stats.

signal closed()
signal edit_name_requested()
signal settings_requested()

@export var lbl_name: Label
@export var lbl_level: Label
@export var lbl_power: Label
@export var lbl_floor: Label
@export var lbl_shades: Label
@export var lbl_champions: Label
@export var btn_close: Button
@export var btn_edit_name: Button
@export var btn_settings: Button

@onready var backdrop: Control = $Backdrop
@onready var card: Control = $CenterContainer/Card
@onready var sword_texture: TextureRect = $CenterContainer/Card/VBox/HeaderIcon/SwordTexture

var _is_animating: bool = false
var _lbl_summary: Label = null

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

func _ready() -> void:
	if sword_texture:
		sword_texture.texture = TextureLoader.get_texture("res://assets/art/items/icon_ritual_sword.png")
		
	if btn_close:
		btn_close.pressed.connect(close_modal)
	if btn_edit_name:
		btn_edit_name.pressed.connect(func():
			if has_node("/root/AudioManager"):
				get_node("/root/AudioManager").play_sfx("ui_click")
			edit_name_requested.emit()
		)
	if btn_settings:
		btn_settings.pressed.connect(func():
			if has_node("/root/AudioManager"):
				get_node("/root/AudioManager").play_sfx("ui_click")
			settings_requested.emit()
		)
		
	if backdrop:
		backdrop.gui_input.connect(_on_backdrop_gui_input)
		
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)
	refresh_modal()

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var avail_h := vp.y - float(safe.get("top", 24.0)) - float(safe.get("bottom", 20.0)) - 24.0
	var card_w := clampf(vp.x - float(safe.get("left", 14.0)) - float(safe.get("right", 14.0)) - 16.0, 290.0, 500.0)
	var card_h := clampf(avail_h * 0.72, 360.0, 580.0)
	if card:
		card.custom_minimum_size = Vector2(card_w, card_h)
	if sword_texture:
		sword_texture.custom_minimum_size = Vector2(56.0, clampf(card_h * 0.20, 68.0, 128.0))

func _on_backdrop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_modal()

func open_modal() -> void:
	if _is_animating: return
	visible = true
	refresh_modal()
	
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_sfx("ui_click")
		
	if card:
		card.scale = Vector2.ONE
		card.modulate.a = 1.0

func close_modal() -> void:
	if _is_animating: return
	_is_animating = true
	
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_sfx("ui_click")
		
	visible = false
	_is_animating = false
	closed.emit()

func refresh_modal() -> void:
	var p_name := SaveManager.player_name if SaveManager and not SaveManager.player_name.is_empty() else "WANDERER"
	# Display persisted values faithfully; zero and floor 1 are valid profile states.
	var p_level := SaveManager.player_level if SaveManager else 1
	var p_power := SaveManager.calculate_combat_power() if SaveManager else 0
	var p_floor := SaveManager.highest_floor_unlocked if SaveManager else 1
	var p_shades := SaveManager.shades if SaveManager else 0
	var p_champions := SaveManager.unlocked_characters.size() if SaveManager else 0
	
	if lbl_name:
		lbl_name.text = p_name
	if lbl_level:
		lbl_level.text = "Account Level %d" % p_level
	if lbl_power:
		lbl_power.text = "⚔ Combat Power: %s" % _format_number(p_power)
	if lbl_floor:
		lbl_floor.text = "Deepest Floor Reached: Floor %d" % p_floor
	if lbl_shades:
		lbl_shades.text = "Total Shades Harvested: %s" % _format_number(p_shades)
	if lbl_champions:
		lbl_champions.text = "Unlocked Champions: %d / 4" % p_champions
	_ensure_summary_label()
	if _lbl_summary and SaveManager:
		var total_stars := 0
		for fl in SaveManager.chapter_stars.keys():
			total_stars += int(SaveManager.chapter_stars.get(fl, 0))
		var total_upgrades := 0
		for uk in SaveManager.permanent_upgrades.keys():
			total_upgrades += int(SaveManager.permanent_upgrades.get(uk, 0))
		var diff_name := str(SaveManager.difficulty).capitalize()
		_lbl_summary.text = "Difficulty: %s  •  ★ %d Stars  •  Altar Ranks: %d" % [diff_name, total_stars, total_upgrades]


func _ensure_summary_label() -> void:
	if _lbl_summary or not card:
		return
	var vbox := card.get_node_or_null("VBox") as VBoxContainer
	if not vbox:
		return
	_lbl_summary = Label.new()
	_lbl_summary.name = "ProfileSummaryStats"
	_lbl_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_summary.add_theme_font_size_override("font_size", 13)
	_lbl_summary.add_theme_color_override("font_color", Color(0.72, 0.78, 0.90, 0.92))
	vbox.add_child(_lbl_summary)
	if lbl_champions and lbl_champions.get_parent():
		var stats_box := lbl_champions.get_parent()
		if stats_box.get_parent() == vbox:
			vbox.move_child(_lbl_summary, stats_box.get_index() + 1)

func _format_number(value: int) -> String:
	var s := str(value)
	var formatted := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		formatted = s[i] + formatted
		count += 1
		if count % 3 == 0 and i > 0:
			formatted = "," + formatted
	return formatted
