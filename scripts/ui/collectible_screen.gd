class_name CollectibleScreen
extends Control

# Collectibles / Talent Cards Screen (Screen C - Ref Image 1)
# Features top pill toggle (Talent Cards | Artifact),
# 4-column scrollable grid of collectible cards with 1-5 yellow stars,
# title ribbons, and level-locked overlays.

signal tab_switched(is_talent_cards: bool)
signal card_clicked(card_id: String)

@onready var btn_talent_cards: Button = $SubNav/PillToggle/HBox/BtnTalentCards
@onready var btn_artifact: Button = $SubNav/PillToggle/HBox/BtnArtifact
@onready var grid_container: GridContainer = $ScrollContainer/CardGrid

var is_talent_mode: bool = true
var _toast_label: Label = null

func _ready() -> void:
	if btn_talent_cards:
		btn_talent_cards.pressed.connect(func(): _set_mode(true))
	if btn_artifact:
		btn_artifact.disabled = true
		btn_artifact.tooltip_text = "Ancient Artifacts are not available in this build."
	_setup_card_clicks()
	_setup_toast_label()
	_set_mode(true)

func _setup_toast_label() -> void:
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(460, 52)
	_toast_label.anchors_preset = PRESET_CENTER
	_toast_label.position = Vector2(130, 480)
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
	var card_keys := ["glory", "tactics", "swift_wind", "super_crit", "iron_will", "vampiric", "storm_call", "flame_burst"]
	var card_info := [
		{"name": "Glory", "stars": 5, "desc": "+25% Gold Gain & +10% Crit Chance"},
		{"name": "Tactics", "stars": 4, "desc": "+20% Skill Cooldown Recovery"},
		{"name": "Swift Wind", "stars": 3, "desc": "+15% Movement Speed & Dash Distance"},
		{"name": "Super CRIT", "stars": 4, "desc": "+40% Critical Strike Damage"},
		{"name": "Iron Will", "stars": 3, "desc": "+200 Max HP & 10% Damage Resistance"},
		{"name": "Vampiric", "stars": 3, "desc": "Defeating enemies heals 2% Max HP"},
		{"name": "Storm Call", "stars": 1, "desc": "Lightning strikes every 8s. Unlocks at Floor 40"},
		{"name": "Flame Burst", "stars": 1, "desc": "Fire nova on taking damage. Unlocks at Floor 40"}
	]
	
	for i in range(mini(grid_container.get_child_count(), card_info.size())):
		var card := grid_container.get_child(i) as Control
		var key: String = card_keys[i]
		var info: Dictionary = card_info[i]
		if not card:
			continue

		# The profile currently stores only a card level; it has no equip/activation
		# state. Render the saved level instead of the old fabricated star ratings.
		var card_level := 0
		if SaveManager:
			card_level = maxi(0, int(SaveManager.talent_cards.get(key, 0)))
		var stars_label := card.get_node_or_null("VBox/Stars") as Label
		if stars_label:
			stars_label.text = ("★".repeat(mini(card_level, 5)) + "☆".repeat(maxi(0, 5 - mini(card_level, 5)))) if card_level > 0 else "☆☆☆☆☆"
		var title_label := card.get_node_or_null("VBox/Title") as Label
		if title_label:
			title_label.text = str(info.name) + (" · Lv.%d" % card_level if card_level > 0 else " · NOT ACQUIRED")
		card.tooltip_text = str(info.desc)

		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed:
				if AudioManager: AudioManager.play_sfx("ui_click")
				var saved_level := 0
				if SaveManager:
					saved_level = maxi(0, int(SaveManager.talent_cards.get(key, 0)))
				var state_text := "NOT ACQUIRED" if saved_level == 0 else "COLLECTED · Lv.%d" % saved_level
				show_toast("%s — %s. Collection effects are not yet implemented." % [info.name, state_text])
				card_clicked.emit(key)
		)

func _set_mode(talent: bool) -> void:
	is_talent_mode = talent
	if AudioManager:
		AudioManager.play_sfx("ui_click")
		
	var active_col := Color(1.0, 0.88, 0.35, 1.0)
	var inactive_col := Color(0.65, 0.7, 0.8, 0.8)
	if btn_talent_cards:
		btn_talent_cards.add_theme_color_override("font_color", active_col if is_talent_mode else inactive_col)
	if btn_artifact:
		btn_artifact.add_theme_color_override("font_color", inactive_col)

	show_toast("Talent Card collection · saved levels only")
	tab_switched.emit(true)
