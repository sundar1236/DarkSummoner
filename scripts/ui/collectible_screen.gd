class_name CollectibleScreen
extends Control

# Collectibles / Talent Cards Screen (Screen C)
# Features top pill toggle (Talent Cards | Artifact),
# responsive grid of collectible cards with star ratings,
# framed emblems, level badges, and an inspection modal.

signal tab_switched(is_talent_cards: bool)
signal card_clicked(card_id: String)

@onready var btn_talent_cards: Button = $SubNav/PillToggle/HBox/BtnTalentCards
@onready var btn_artifact: Button = $SubNav/PillToggle/HBox/BtnArtifact
@onready var grid_container: GridContainer = $ScrollContainer/CardGrid

const TALENT_CARD_KEYS: Array[String] = [
	"glory", "tactics", "swift_wind", "super_crit",
	"iron_will", "vampiric", "storm_call", "flame_burst"
]

const TALENT_CARD_INFO: Array[Dictionary] = [
	{"name": "Glory", "tier": "GOLD", "desc": "+25% Gold Gain & +10% Crit Chance", "source": "Tower Milestone & Hunts"},
	{"name": "Tactics", "tier": "GOLD", "desc": "+20% Skill Cooldown Recovery", "source": "Tower Milestone & Hunts"},
	{"name": "Swift Wind", "tier": "ARCANE", "desc": "+15% Movement Speed & Dash Distance", "source": "Floor Boss Drop"},
	{"name": "Super CRIT", "tier": "ARCANE", "desc": "+40% Critical Strike Damage", "source": "Floor Boss Drop"},
	{"name": "Iron Will", "tier": "ARCANE", "desc": "+200 Max HP & 10% Damage Resistance", "source": "Tower Milestone"},
	{"name": "Vampiric", "tier": "ARCANE", "desc": "Defeating enemies heals 2% Max HP", "source": "Floor Boss Drop"},
	{"name": "Storm Call", "tier": "MYTHIC", "desc": "Lightning strikes every 8s. Unlocks at Floor 40.", "source": "High-Tower Relic (Floor 40)"},
	{"name": "Flame Burst", "tier": "MYTHIC", "desc": "Fire nova on taking damage. Unlocks at Floor 40.", "source": "High-Tower Relic (Floor 40)"}
]

var is_talent_mode: bool = true
var _toast_label: Label = null
var _detail_backdrop: Control = null
var _detail_title: Label = null
var _detail_tier: Label = null
var _detail_stars: Label = null
var _detail_desc: Label = null
var _detail_power: Label = null
var _detail_status: Label = null
var _progress_label: Label = null

func _ready() -> void:
	if btn_talent_cards:
		btn_talent_cards.focus_mode = Control.FOCUS_NONE
		btn_talent_cards.pressed.connect(func(): _set_mode(true))
	if btn_artifact:
		btn_artifact.disabled = true
		btn_artifact.focus_mode = Control.FOCUS_NONE
		btn_artifact.text = "Artifact · Soon"
		btn_artifact.tooltip_text = "Ancient Artifacts are not available in this build."
	_setup_card_clicks()
	_setup_progress_label()
	_setup_toast_label()
	_setup_detail_modal()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_refresh_cards()
	)
	if SaveManager and SaveManager.has_signal("profile_changed"):
		SaveManager.profile_changed.connect(_refresh_cards)
	_set_mode(true, false)

func has_open_detail_modal() -> bool:
	return is_instance_valid(_detail_backdrop) and _detail_backdrop.visible

func close_detail_modal() -> void:
	if is_instance_valid(_detail_backdrop):
		_detail_backdrop.visible = false

func _setup_progress_label() -> void:
	var subnav := get_node_or_null("SubNav") as Control
	if not subnav or _progress_label:
		return
	_progress_label = Label.new()
	_progress_label.name = "CollectionProgress"
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_progress_label.offset_top = -22.0
	_progress_label.offset_bottom = -2.0
	_progress_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_label.add_theme_font_size_override("font_size", 13)
	_progress_label.add_theme_color_override("font_color", Color(0.68, 0.84, 0.96, 0.92))
	subnav.add_child(_progress_label)
	subnav.custom_minimum_size.y = 82.0
	subnav.offset_bottom = 90.0
	var sc := get_node_or_null("ScrollContainer") as Control
	if sc:
		sc.offset_top = 96.0
	_refresh_cards()


func _setup_toast_label() -> void:
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(320, 46)
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_label.offset_left = -210.0
	_toast_label.offset_right = 210.0
	_toast_label.offset_top = -68.0
	_toast_label.offset_bottom = -20.0
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label.add_theme_font_size_override("font_size", 15)
	_toast_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45, 1.0))
	_toast_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.14, 0.95)
	sb.border_color = Color(0.85, 0.72, 0.25, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	_toast_label.add_theme_stylebox_override("normal", sb)
	_toast_label.visible = false
	_toast_label.z_index = 50
	add_child(_toast_label)

func _setup_detail_modal() -> void:
	_detail_backdrop = Control.new()
	_detail_backdrop.name = "CardDetailModal"
	_detail_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_detail_backdrop.z_index = 65
	_detail_backdrop.visible = false

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.025, 0.05, 0.82)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close_detail_modal()
	)
	_detail_backdrop.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail_backdrop.add_child(center)

	var card := PanelContainer.new()
	card.name = "ModalCard"
	card.custom_minimum_size = Vector2(360, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.065, 0.075, 0.125, 0.98)
	sb.border_color = Color(0.92, 0.74, 0.28, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(22.0)
	sb.shadow_color = Color(0, 0, 0, 0.75)
	sb.shadow_size = 16
	card.add_theme_stylebox_override("panel", sb)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	_detail_tier = Label.new()
	_detail_tier.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_tier.add_theme_font_size_override("font_size", 12)
	_detail_tier.add_theme_color_override("font_color", Color(0.75, 0.65, 0.98, 1.0))
	vb.add_child(_detail_tier)

	_detail_title = Label.new()
	_detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_title.add_theme_font_size_override("font_size", 24)
	_detail_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42, 1.0))
	vb.add_child(_detail_title)

	_detail_stars = Label.new()
	_detail_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_stars.add_theme_font_size_override("font_size", 22)
	_detail_stars.add_theme_color_override("font_color", Color(1.0, 0.84, 0.24, 1.0))
	vb.add_child(_detail_stars)

	var sep := HSeparator.new()
	vb.add_child(sep)

	_detail_desc = Label.new()
	_detail_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_font_size_override("font_size", 16)
	_detail_desc.add_theme_color_override("font_color", Color(0.9, 0.93, 0.98, 1.0))
	vb.add_child(_detail_desc)

	_detail_power = Label.new()
	_detail_power.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_power.add_theme_font_size_override("font_size", 15)
	_detail_power.add_theme_color_override("font_color", Color(0.42, 0.92, 0.68, 1.0))
	vb.add_child(_detail_power)

	_detail_status = Label.new()
	_detail_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_status.add_theme_font_size_override("font_size", 13)
	_detail_status.add_theme_color_override("font_color", Color(0.72, 0.76, 0.86, 1.0))
	vb.add_child(_detail_status)

	var btn_close := Button.new()
	btn_close.text = "CLOSE"
	btn_close.custom_minimum_size = Vector2(140, 44)
	btn_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_close.focus_mode = Control.FOCUS_NONE
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.16, 0.18, 0.28, 0.96)
	btn_sb.border_color = Color(0.82, 0.68, 0.28, 0.9)
	btn_sb.set_border_width_all(1)
	btn_sb.set_corner_radius_all(10)
	btn_close.add_theme_stylebox_override("normal", btn_sb)
	btn_close.add_theme_stylebox_override("hover", btn_sb)
	btn_close.add_theme_stylebox_override("pressed", btn_sb)
	btn_close.pressed.connect(close_detail_modal)
	vb.add_child(btn_close)

	add_child(_detail_backdrop)

func _apply_responsive_layout() -> void:
	var avail_w := size.x if size.x > 0.0 else get_viewport_rect().size.x
	if avail_w <= 0.0:
		avail_w = 692.0
	if grid_container:
		var cols := 2 if avail_w < 440.0 else (3 if avail_w < 610.0 else (5 if avail_w >= 880.0 else 4))
		grid_container.columns = cols
		for child in grid_container.get_children():
			if child is Control:
				child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				child.custom_minimum_size = Vector2(0, 196 if cols <= 3 else 206)
	var pill := get_node_or_null("SubNav/PillToggle") as Control
	if pill:
		var pill_w := clampf(avail_w - 40.0, 260.0, 360.0)
		pill.custom_minimum_size.x = pill_w
		pill.offset_left = -pill_w * 0.5
		pill.offset_right = pill_w * 0.5
		pill.offset_top = -34.0
		pill.offset_bottom = 12.0
	if _detail_backdrop:
		var modal_card := _detail_backdrop.get_node_or_null("CenterContainer/ModalCard") as Control
		if modal_card:
			modal_card.custom_minimum_size.x = clampf(avail_w - 40.0, 280.0, 440.0)
	if _toast_label:
		var half_w := clampf((avail_w - 40.0) * 0.5, 130.0, 230.0)
		_toast_label.offset_left = -half_w
		_toast_label.offset_right = half_w

func show_toast(text: String) -> void:
	if not _toast_label: return
	_toast_label.text = text
	_toast_label.visible = true
	_toast_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(_toast_label, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): _toast_label.visible = false)

func _setup_card_clicks() -> void:
	if not grid_container: return
	for i in range(mini(grid_container.get_child_count(), TALENT_CARD_INFO.size())):
		var card := grid_container.get_child(i) as Control
		var key: String = TALENT_CARD_KEYS[i]
		var info: Dictionary = TALENT_CARD_INFO[i]
		if not card:
			continue
		card.tooltip_text = str(info.desc)
		var vbox := card.get_node_or_null("VBox") as VBoxContainer
		if vbox:
			vbox.add_theme_constant_override("separation", 6)
			var icon_lbl := vbox.get_node_or_null("Icon") as Label
			if icon_lbl:
				icon_lbl.add_theme_font_size_override("font_size", 46)
		if not card.has_meta("collectible_tap_wired"):
			card.set_meta("collectible_tap_wired", true)
			card.gui_input.connect(func(ev: InputEvent):
				if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
					if AudioManager: AudioManager.play_sfx("ui_click")
					_open_card_detail(key, info)
					card_clicked.emit(key)
			)
	_refresh_cards()

func _refresh_cards() -> void:
	if not grid_container:
		return
	var collected_count := 0
	for i in range(mini(grid_container.get_child_count(), TALENT_CARD_INFO.size())):
		var card := grid_container.get_child(i) as PanelContainer
		var key: String = TALENT_CARD_KEYS[i]
		var info: Dictionary = TALENT_CARD_INFO[i]
		if not card:
			continue
		var card_level := maxi(0, int(SaveManager.talent_cards.get(key, 0))) if SaveManager else 0
		var is_acquired := card_level > 0
		if is_acquired:
			collected_count += 1
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(0.11, 0.095, 0.18, 0.96) if is_acquired else Color(0.075, 0.08, 0.125, 0.92)
		if is_acquired:
			card_sb.border_color = Color(0.95, 0.78, 0.25, 1.0) if str(info.tier) == "GOLD" else Color(0.75, 0.42, 0.96, 1.0)
		else:
			card_sb.border_color = Color(0.28, 0.32, 0.44, 0.85)
		card_sb.set_border_width_all(2)
		card_sb.set_corner_radius_all(12)
		card_sb.set_content_margin_all(8.0)
		card.add_theme_stylebox_override("panel", card_sb)

		var stars_label := card.get_node_or_null("VBox/Stars") as Label
		if stars_label:
			var filled := mini(card_level, 5)
			stars_label.text = ("★".repeat(filled) + "☆".repeat(maxi(0, 5 - filled))) if is_acquired else "☆☆☆☆☆"
			stars_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.28, 1.0) if is_acquired else Color(0.45, 0.48, 0.58, 0.85))
		var title_label := card.get_node_or_null("VBox/Title") as Label
		if title_label:
			title_label.text = "%s\n%s" % [str(info.name), "Lv.%d" % card_level if is_acquired else "Uncollected"]
			title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			title_label.add_theme_font_size_override("font_size", 14)
			title_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58, 1.0) if is_acquired else Color(0.68, 0.72, 0.82, 0.9))

		var lock_overlay := card.get_node_or_null("LockOverlay") as Control
		if lock_overlay:
			lock_overlay.visible = not is_acquired and (key == "storm_call" or key == "flame_burst")
			lock_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var lock_lbl := lock_overlay.get_node_or_null("LockText") as Label
			if lock_lbl:
				lock_lbl.text = "Floor 40\nUnlocks Later"
				lock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _progress_label:
		_progress_label.text = "Collected: %d / %d Cards" % [collected_count, TALENT_CARD_KEYS.size()]

func _open_card_detail(key: String, info: Dictionary) -> void:
	if not _detail_backdrop:
		return
	var saved_level := maxi(0, int(SaveManager.talent_cards.get(key, 0))) if SaveManager else 0
	var filled := mini(saved_level, 5)
	if _detail_tier:
		_detail_tier.text = "%s TALENT CARD" % str(info.get("tier", "ARCANE"))
	if _detail_title:
		_detail_title.text = str(info.get("name", key.capitalize()))
	if _detail_stars:
		_detail_stars.text = ("★ ".repeat(filled) + "☆ ".repeat(maxi(0, 5 - filled))).strip_edges()
	if _detail_desc:
		_detail_desc.text = str(info.get("desc", ""))
	if _detail_power:
		_detail_power.text = "Combat Power Bonus: +%d CP" % (saved_level * 400)
	if _detail_status:
		var status_str := "COLLECTED · Level %d" % saved_level if saved_level > 0 else "NOT ACQUIRED YET"
		_detail_status.text = "%s  •  Source: %s" % [status_str, str(info.get("source", "Tower Expedition"))]
	_detail_backdrop.visible = true

func _set_mode(talent: bool, announce: bool = true) -> void:
	is_talent_mode = talent
	if announce and AudioManager:
		AudioManager.play_sfx("ui_click")

	var active_col := Color(1.0, 0.88, 0.35, 1.0)
	var inactive_col := Color(0.65, 0.7, 0.8, 0.8)
	if btn_talent_cards:
		btn_talent_cards.add_theme_color_override("font_color", active_col if is_talent_mode else inactive_col)
	if btn_artifact:
		btn_artifact.add_theme_color_override("font_color", inactive_col)

	if announce:
		show_toast("Talent Card Collection")
	tab_switched.emit(true)
