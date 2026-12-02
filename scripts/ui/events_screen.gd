class_name EventsScreen
extends Control

signal campaign_requested()
signal missions_requested()
signal upgrades_changed()

@onready var patrol_status: Label = $ScrollContainer/Content/PatrolCard/VBox/PatrolStatus
@onready var patrol_button: Button = $ScrollContainer/Content/PatrolCard/VBox/PatrolButton
@onready var shades_label: Label = get_node_or_null("ScrollContainer/Content/SanctuaryCard/VBox/HeaderRow/ShadesLabel")
@onready var upgrades_list: VBoxContainer = get_node_or_null("ScrollContainer/Content/SanctuaryCard/VBox/UpgradesList")

var _patrol_refresh_elapsed: float = 0.0

const UPGRADE_DEFS: Array[Dictionary] = [
	{"id": "max_hp", "name": "Abyssal Vitality", "desc": "+15 Max Health per tier"},
	{"id": "atk", "name": "Obsidian Might", "desc": "+8% Attack Damage per tier"},
	{"id": "speed", "name": "Shadow Stride", "desc": "+6% Movement Speed per tier"},
	{"id": "crit", "name": "Lethal Precision", "desc": "+4% Critical Chance per tier"},
	{"id": "altar_expand", "name": "Altar Expansion", "desc": "Expands Altar grid (4x4 -> 6x6)"},
	{"id": "start_gold", "name": "Greed of the Depths", "desc": "+25 Starting Run Gold per tier"},
	{"id": "potion_potency", "name": "Crimson Nectar", "desc": "+12 HP healed per potion"}
]

func _ready() -> void:
	_style_static_cards()
	_refresh_patrol()
	_refresh_sanctuary_upgrades()
	var tower_button := get_node_or_null("ScrollContainer/Content/TowerCard/VBox/TowerButton") as Button
	var missions_button := get_node_or_null("ScrollContainer/Content/MissionsCard/VBox/MissionsButton") as Button
	if tower_button:
		tower_button.pressed.connect(func(): campaign_requested.emit())
	if missions_button:
		missions_button.pressed.connect(func(): missions_requested.emit())
	if patrol_button:
		patrol_button.pressed.connect(_claim_patrol)
	if SaveManager:
		SaveManager.shades_changed.connect(func(_s): _refresh_sanctuary_upgrades())
		SaveManager.profile_changed.connect(_refresh_sanctuary_upgrades)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_refresh_patrol()
			_refresh_sanctuary_upgrades()
	)

func _style_static_cards() -> void:
	var card_specs := [
		["TowerCard", Color(0.55, 0.42, 0.85, 0.88)],
		["MissionsCard", Color(0.28, 0.72, 0.56, 0.88)],
		["PatrolCard", Color(0.85, 0.65, 0.25, 0.88)],
		["SanctuaryCard", Color(0.75, 0.42, 0.92, 0.92)]
	]
	for spec in card_specs:
		var card := get_node_or_null("ScrollContainer/Content/%s" % spec[0]) as PanelContainer
		if not card:
			continue
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.075, 0.085, 0.135, 0.96)
		sb.border_color = spec[1]
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(12)
		sb.set_content_margin_all(16.0)
		card.add_theme_stylebox_override("panel", sb)

	for btn_path in [
		"ScrollContainer/Content/TowerCard/VBox/TowerButton",
		"ScrollContainer/Content/MissionsCard/VBox/MissionsButton",
		"ScrollContainer/Content/PatrolCard/VBox/PatrolButton"
	]:
		var btn := get_node_or_null(btn_path) as Button
		if btn:
			_apply_cta_button_style(btn, Color(0.18, 0.2, 0.34, 0.96), Color(0.85, 0.72, 0.32, 0.95))

func _apply_cta_button_style(btn: Button, bg: Color, border: Color) -> void:
	var norm := StyleBoxFlat.new()
	norm.bg_color = bg
	norm.border_color = border
	norm.set_border_width_all(1)
	norm.set_corner_radius_all(10)
	var dis := StyleBoxFlat.new()
	dis.bg_color = Color(0.1, 0.11, 0.16, 0.75)
	dis.border_color = Color(0.28, 0.3, 0.38, 0.6)
	dis.set_border_width_all(1)
	dis.set_corner_radius_all(10)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", norm)
	btn.add_theme_stylebox_override("pressed", norm)
	btn.add_theme_stylebox_override("disabled", dis)
	btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.58, 0.66, 0.9))

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_patrol_refresh_elapsed += delta
	if _patrol_refresh_elapsed >= 1.0:
		_patrol_refresh_elapsed = 0.0
		_refresh_patrol()

func _refresh_patrol() -> void:
	if not patrol_status or not patrol_button:
		return
	if not SaveManager:
		patrol_status.text = "Patrol rewards are unavailable."
		patrol_button.text = "UNAVAILABLE"
		patrol_button.disabled = true
		return
	var status: Dictionary = SaveManager.get_patrol_reward_status()
	if bool(status.get("ready", false)):
		patrol_status.text = "Your patrol reward (+%d Gold) is ready to claim." % int(status.get("gold", 0))
		patrol_button.text = "CLAIM GOLD"
		patrol_button.disabled = false
	else:
		var remaining: int = int(status.get("seconds_remaining", 0))
		@warning_ignore("integer_division")
		var hours: int = remaining / 3600
		@warning_ignore("integer_division")
		var minutes: int = (remaining % 3600) / 60
		var seconds: int = remaining % 60
		patrol_status.text = "Next patrol reward in %02d:%02d:%02d" % [hours, minutes, seconds]
		patrol_button.text = "PATROL ACTIVE"
		patrol_button.disabled = true

func _claim_patrol() -> void:
	if not SaveManager or not patrol_button:
		return
	var result: Dictionary = SaveManager.claim_patrol_rewards()
	if bool(result.get("ready", false)):
		var reward_gold := int(result.get("gold", 0))
		patrol_status.text = "Patrol claimed · +%d Gold" % reward_gold
		patrol_button.text = "CLAIMED"
		patrol_button.disabled = true
		if AudioManager:
			AudioManager.play_sfx("shop_buy")
		_patrol_refresh_elapsed = 0.0
	else:
		_refresh_patrol()

func _refresh_sanctuary_upgrades() -> void:
	if shades_label and SaveManager:
		shades_label.text = "◆ %d Shades" % SaveManager.shades
	if not upgrades_list or not SaveManager:
		return
	for child in upgrades_list.get_children():
		upgrades_list.remove_child(child)
		child.queue_free()

	for def in UPGRADE_DEFS:
		var upg_id: String = str(def["id"])
		var lvl: int = int(SaveManager.permanent_upgrades.get(upg_id, 0))
		var row_panel := PanelContainer.new()
		var row_sb := StyleBoxFlat.new()
		row_sb.bg_color = Color(0.055, 0.065, 0.105, 0.94)
		row_sb.border_color = Color(0.35, 0.32, 0.52, 0.72)
		row_sb.set_border_width_all(1)
		row_sb.set_corner_radius_all(8)
		row_sb.set_content_margin_all(10.0)
		row_panel.add_theme_stylebox_override("panel", row_sb)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row_panel.add_child(hbox)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		hbox.add_child(info_vb)

		var pips := ""
		for t in range(5):
			pips += ("◆ " if t < lvl else "◇ ")
		var title := Label.new()
		title.text = "%s  %s [%d/5]" % [str(def["name"]), pips.strip_edges(), lvl]
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.add_theme_font_size_override("font_size", 14)
		title.add_theme_color_override("font_color", Color(0.98, 0.86, 0.45, 1.0))
		info_vb.add_child(title)

		var desc := Label.new()
		desc.text = str(def["desc"])
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", Color(0.75, 0.78, 0.88, 1.0))
		info_vb.add_child(desc)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(124, 42)
		btn.add_theme_font_size_override("font_size", 13)
		if lvl >= 5:
			btn.text = "MAXED"
			btn.disabled = true
			_apply_cta_button_style(btn, Color(0.14, 0.15, 0.2, 0.9), Color(0.35, 0.38, 0.46, 0.7))
		else:
			var cost := SaveManager.get_upgrade_cost(upg_id)
			btn.text = "UPGRADE\n◆ %d" % cost
			btn.disabled = SaveManager.shades < cost
			_apply_cta_button_style(btn, Color(0.24, 0.16, 0.38, 0.96), Color(0.78, 0.56, 0.98, 0.95))
			btn.pressed.connect(func():
				if SaveManager.upgrade_stat(upg_id):
					_refresh_sanctuary_upgrades()
					upgrades_changed.emit()
			)
		hbox.add_child(btn)
		upgrades_list.add_child(row_panel)

	SafeAreaHelper.enable_touch_scroll_passthrough(self)
