class_name TopResourceBar
extends Control

# Persistent Top Status Header across all meta-game screens.
# Displays Avatar, Level badge, Player Name, Combat Power counter,
# and 3 pill counters with '+' buttons for Energy/Stamina, Gold, and Gems.

signal energy_clicked()
signal gold_clicked()
signal gems_clicked()
signal avatar_clicked()

@onready var avatar_rect: TextureRect = $HeaderContent/LeftCluster/AvatarAnchor/AvatarFrame/AvatarIcon
@onready var level_label: Label = $HeaderContent/LeftCluster/AvatarAnchor/LevelBadge/LevelLabel
@onready var name_label: Label = $HeaderContent/LeftCluster/InfoCluster/PlayerNameLabel
@onready var power_label: Label = $HeaderContent/LeftCluster/InfoCluster/PowerPill/PowerLabel

@onready var energy_label: Label = $HeaderContent/RightCluster/EnergyPill/HBox/ValueLabel
@onready var gold_label: Label = $HeaderContent/RightCluster/GoldPill/HBox/ValueLabel
@onready var gems_label: Label = $HeaderContent/RightCluster/GemsPill/HBox/ValueLabel

var current_energy: int = 201
var max_energy: int = 36
var current_gold: int = 48250
var current_gems: int = 1280
var player_power: int = 14850
var player_level: int = 24

func _ready() -> void:
	_apply_cartouche_frame()
	_setup_signals()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	refresh_display()
	if SaveManager:
		SaveManager.energy_changed.connect(func(_c, _m): refresh_display())
		SaveManager.gold_changed.connect(func(_val): refresh_display())
		SaveManager.gems_changed.connect(func(_val): refresh_display())
		SaveManager.shades_changed.connect(func(_val): refresh_display())
		SaveManager.profile_changed.connect(func(): refresh_display())
	if GameManager:
		GameManager.gold_changed.connect(func(_g): refresh_display())

func _apply_cartouche_frame() -> void:
	var left_cluster := get_node_or_null("HeaderContent/LeftCluster") as Control
	var header_content := get_node_or_null("HeaderContent") as Control
	var crt_tex := TextureLoader.get_texture("res://assets/art/ui_header/profile_cartouche_left.png")
	if not left_cluster or not header_content or not crt_tex:
		return
	var frame_rect := get_node_or_null("CartoucheFrameRect") as TextureRect
	if not frame_rect:
		frame_rect = TextureRect.new()
		frame_rect.name = "CartoucheFrameRect"
		frame_rect.texture = crt_tex
		frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
		frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(frame_rect)
		move_child(frame_rect, 1)
	_sync_cartouche_rect()

func _sync_cartouche_rect() -> void:
	var left_cluster := get_node_or_null("HeaderContent/LeftCluster") as Control
	var header_content := get_node_or_null("HeaderContent") as Control
	var frame_rect := get_node_or_null("CartoucheFrameRect") as TextureRect
	if left_cluster and header_content and frame_rect:
		frame_rect.position = header_content.position + left_cluster.position
		frame_rect.size = left_cluster.size

func _apply_responsive_layout() -> void:
	var w := size.x if size.x > 0.0 else get_viewport_rect().size.x
	var h := size.y if size.y > 0.0 else custom_minimum_size.y
	if w <= 0.0:
		w = 720.0
	if h <= 0.0:
		h = 106.0
	var compact := w < 620.0 or h < 94.0
	var avatar_box := clampf(h * 0.68, 52.0, 72.0)
	var avatar_anchor := get_node_or_null("HeaderContent/LeftCluster/AvatarAnchor") as Control
	if avatar_anchor:
		avatar_anchor.custom_minimum_size = Vector2(avatar_box, avatar_box)
	var avatar_frame := get_node_or_null("HeaderContent/LeftCluster/AvatarAnchor/AvatarFrame") as Control
	if avatar_frame:
		var frame_sz := avatar_box - 4.0
		avatar_frame.custom_minimum_size = Vector2(frame_sz, frame_sz)
		avatar_frame.offset_left = -frame_sz * 0.5
		avatar_frame.offset_top = -frame_sz * 0.5
		avatar_frame.offset_right = frame_sz * 0.5
		avatar_frame.offset_bottom = frame_sz * 0.5
	var pill_h := clampf(h * 0.46, 38.0, 50.0)
	for pill_name in ["EnergyPill", "GoldPill", "GemsPill"]:
		var pill := get_node_or_null("HeaderContent/RightCluster/" + pill_name) as Control
		if pill:
			pill.custom_minimum_size.y = pill_h
	if name_label:
		name_label.add_theme_font_size_override("font_size", 15 if compact else 18)
	if power_label:
		power_label.add_theme_font_size_override("font_size", 13 if compact else 15)
	for lbl in [energy_label, gold_label, gems_label]:
		if lbl:
			lbl.add_theme_font_size_override("font_size", 13 if compact else 15)
	call_deferred("_sync_cartouche_rect")

func _setup_signals() -> void:
	var btn_energy := $HeaderContent/RightCluster/EnergyPill/HBox/PlusBtn as Button
	if btn_energy: btn_energy.pressed.connect(func(): energy_clicked.emit())
	
	var btn_gold := $HeaderContent/RightCluster/GoldPill/HBox/PlusBtn as Button
	if btn_gold: btn_gold.pressed.connect(func(): gold_clicked.emit())
	
	var btn_gems := $HeaderContent/RightCluster/GemsPill/HBox/PlusBtn as Button
	if btn_gems: btn_gems.pressed.connect(func(): gems_clicked.emit())
	
	var btn_avatar := $HeaderContent/LeftCluster/AvatarAnchor/AvatarBtn as Button
	if btn_avatar: btn_avatar.pressed.connect(func(): avatar_clicked.emit())

func refresh_display() -> void:
	var lvl: int = SaveManager.player_level if SaveManager else 1
	var p_name: String = SaveManager.player_name if (SaveManager and not SaveManager.player_name.strip_edges().is_empty()) else "WANDERER"
	var power: int = SaveManager.calculate_combat_power() if SaveManager else 6420
	var cur_eng: int = SaveManager.energy if SaveManager else 45
	var max_eng: int = SaveManager.max_energy if SaveManager else 50
	var g: int = GameManager.run_gold if (GameManager and GameManager.is_in_run) else (SaveManager.profile_gold if SaveManager else 5000)
	var gem_val: int = SaveManager.gems if SaveManager else 150
	var active_hero: String = SaveManager.active_character_id if (SaveManager and not SaveManager.active_character_id.is_empty()) else "kael_varyn"
	if avatar_rect:
		var portrait := TextureLoader.get_texture("res://assets/art/characters/%s_portrait.png" % active_hero)
		if portrait:
			avatar_rect.texture = portrait
	
	if level_label:
		level_label.text = "%d" % lvl
	if name_label:
		name_label.text = p_name
	if power_label:
		power_label.text = "⚔ %s" % _format_number(power)
	if energy_label:
		energy_label.text = "%d/%d" % [cur_eng, max_eng]
	if gold_label:
		gold_label.text = _format_number(g)
	if gems_label:
		gems_label.text = _format_number(gem_val)

func spend_energy(amount: int) -> bool:
	if SaveManager:
		return SaveManager.spend_energy(amount)
	return true

func add_energy(amount: int) -> void:
	if SaveManager:
		SaveManager.add_energy(amount)

func spend_gold(amount: int) -> bool:
	if SaveManager:
		return SaveManager.spend_gold(amount)
	return true

func add_gold(amount: int) -> void:
	if SaveManager:
		SaveManager.add_gold(amount)

func spend_gems(amount: int) -> bool:
	if SaveManager:
		return SaveManager.spend_gems(amount)
	return true

func add_gems(amount: int) -> void:
	if SaveManager:
		SaveManager.add_gems(amount)

func _format_number(val: int) -> String:
	if val >= 1000000:
		return "%.1fM" % (float(val) / 1000000.0)
	elif val >= 1000:
		@warning_ignore("integer_division")
		var thousands := val / 1000
		var remainder := val % 1000
		return "%d,%03d" % [thousands, remainder]
	return str(val)
