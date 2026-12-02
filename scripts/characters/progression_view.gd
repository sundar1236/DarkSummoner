class_name ProgressionView
extends Control

# Character Selection and Permanent Meta-Progression Sanctuary.
# Allows selecting/unlocking characters, upgrading permanent stats with Shades,
# and starting runs.

signal start_run_requested(character_id: String)
signal back_requested()

@export var lbl_shades_balance: Label
@export var btn_tab_chars: Button
@export var btn_tab_upgrades: Button

# Character View
@export var chars_container: Control
@export var char_buttons_row: HBoxContainer
@export var lbl_char_name: Label
@export var lbl_char_title: Label
@export var lbl_char_desc: Label
@export var lbl_char_passive: Label
@export var lbl_char_active: Label
@export var lbl_char_stats: Label
@export var btn_select_or_unlock_char: Button

# Upgrades View
@export var upgrades_container: Control
@export var upgrades_list: VBoxContainer
@export var btn_back: Button

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

var selected_character_id: String = "kael_varyn"

func _ready() -> void:
	_setup_signals()
	_update_shades_display()
	_init_characters_ui()
	_init_upgrades_ui()
	_select_character("kael_varyn")
	_switch_tab("chars")
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var vbox := get_node_or_null("VBox") as Control
	if vbox:
		vbox.offset_left = float(safe.get("left", 14.0)) + 6.0
		vbox.offset_right = -(float(safe.get("right", 14.0)) + 6.0)
		vbox.offset_top = float(safe.get("top", 24.0)) + 6.0
		vbox.offset_bottom = -(float(safe.get("bottom", 20.0)) + 8.0)

func _setup_signals() -> void:
	if btn_tab_chars:
		btn_tab_chars.pressed.connect(func(): _switch_tab("chars"))
	if btn_tab_upgrades:
		btn_tab_upgrades.pressed.connect(func(): _switch_tab("upgrades"))
	if btn_back:
		btn_back.pressed.connect(func(): back_requested.emit())
	if btn_select_or_unlock_char:
		btn_select_or_unlock_char.pressed.connect(_on_char_action_pressed)
		
	SaveManager.shades_changed.connect(func(_s: int):
		_update_shades_display()
		_init_upgrades_ui()
		_update_char_details()
	)

func _switch_tab(tab: String) -> void:
	if chars_container:
		chars_container.visible = (tab == "chars")
	if upgrades_container:
		upgrades_container.visible = (tab == "upgrades")
	_style_tab_button(btn_tab_chars, tab == "chars")
	_style_tab_button(btn_tab_upgrades, tab == "upgrades")
	if tab == "upgrades":
		_init_upgrades_ui()

func _style_tab_button(btn: Button, is_active: bool) -> void:
	if not btn:
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.22, 0.14, 0.34, 0.96) if is_active else Color(0.08, 0.09, 0.14, 0.9)
	sb.border_color = Color(0.95, 0.78, 0.34, 1.0) if is_active else Color(0.32, 0.36, 0.48, 0.75)
	sb.set_border_width_all(2 if is_active else 1)
	sb.set_corner_radius_all(10)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.48, 1.0) if is_active else Color(0.75, 0.78, 0.88, 1.0))

func _update_shades_display() -> void:
	if lbl_shades_balance:
		lbl_shades_balance.text = "Permanent Shades: %d" % SaveManager.shades

func _init_characters_ui() -> void:
	if not char_buttons_row:
		return
	for c in char_buttons_row.get_children():
		c.queue_free()
		
	var chars := CharacterDatabase.get_all_characters()
	for ch in chars:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 50)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.clip_text = true
		btn.text = ch.name
		var cap_id := ch.id
		btn.pressed.connect(func(): _select_character(cap_id))
		char_buttons_row.add_child(btn)

func _select_character(char_id: String) -> void:
	selected_character_id = char_id
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	_update_char_details()

func _update_char_details() -> void:
	var ch := CharacterDatabase.get_character(selected_character_id)
	if not ch: return
	
	if lbl_char_name:
		lbl_char_name.text = ch.name
		lbl_char_name.modulate = ch.primary_color
	if lbl_char_title:
		lbl_char_title.text = ch.title
	if lbl_char_desc:
		lbl_char_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_char_desc.text = ch.description
	if lbl_char_passive:
		lbl_char_passive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_char_passive.text = "Passive: " + ch.passive_desc
	if lbl_char_active:
		lbl_char_active.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_char_active.text = "Active Skill: " + ch.active_desc
	if lbl_char_stats:
		lbl_char_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_char_stats.text = "Base HP: %.0f | Base ATK: %.0f | Speed: %.0f | Crit: %.0f%%" % [
			ch.base_hp, ch.base_atk, ch.base_speed, ch.base_crit_chance * 100.0
		]
		
	var is_unlocked: bool = SaveManager.is_character_unlocked(ch.id)
	if btn_select_or_unlock_char:
		if is_unlocked:
			btn_select_or_unlock_char.text = "ENTER TOWER WITH " + ch.name.to_upper()
			btn_select_or_unlock_char.disabled = false
		else:
			var can_afford: bool = (SaveManager.shades >= ch.unlock_cost_shades)
			btn_select_or_unlock_char.text = "UNLOCK (%d SHADES)" % ch.unlock_cost_shades
			btn_select_or_unlock_char.disabled = not can_afford

func _on_char_action_pressed() -> void:
	var ch := CharacterDatabase.get_character(selected_character_id)
	if not ch: return
	
	if SaveManager.is_character_unlocked(ch.id):
		if not SaveManager.spend_energy(5):
			if AudioManager: AudioManager.play_sfx("ui_error")
			if lbl_char_stats:
				lbl_char_stats.text = "Not enough Energy! Need 5 ⚡ (Have %d)" % SaveManager.energy
			return
		SaveManager.set_active_character(ch.id)
		if GameManager:
			GameManager.set_character(ch.id)
		# Start run!
		start_run_requested.emit(ch.id)
	else:
		if SaveManager.unlock_character(ch.id, ch.unlock_cost_shades):
			_update_char_details()
		else:
			if AudioManager: AudioManager.play_sfx("ui_error")

func _init_upgrades_ui() -> void:
	if not upgrades_list:
		return
	for c in upgrades_list.get_children():
		c.queue_free()
		
	var upgrade_defs := [
		{ "id": "max_hp", "name": "Abyssal Vitality", "desc": "+15 Max Health per tier" },
		{ "id": "atk", "name": "Obsidian Might", "desc": "+8% Attack Damage per tier" },
		{ "id": "speed", "name": "Shadow Stride", "desc": "+6% Movement Speed per tier" },
		{ "id": "crit", "name": "Lethal Precision", "desc": "+4% Critical Chance per tier" },
		{ "id": "altar_expand", "name": "Altar Expansion", "desc": "Expands Altar grid (4x4 -> 5x4 -> 5x5 -> 6x5 -> 6x6)" },
		{ "id": "start_gold", "name": "Greed of the Depths", "desc": "+25 Starting Gold per run" },
		{ "id": "potion_potency", "name": "Crimson Nectar", "desc": "+12 HP restored per potion" }
	]
	
	for u in upgrade_defs:
		var card := PanelContainer.new()
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(0.085, 0.095, 0.15, 0.95)
		card_sb.border_color = Color(0.55, 0.45, 0.25, 0.85)
		card_sb.set_border_width_all(1)
		card_sb.set_corner_radius_all(10)
		card_sb.set_content_margin_all(12.0)
		card.add_theme_stylebox_override("panel", card_sb)
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		
		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var title := Label.new()
		var lvl: int = SaveManager.permanent_upgrades.get(u["id"], 0)
		var ticks: String = ""
		for t in range(5):
			ticks += ("◆ " if t < lvl else "◇ ")
		title.text = "%s   %s [Tier %d/5]" % [u["name"], ticks.strip_edges(), lvl]
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.modulate = Color(1.0, 0.85, 0.4)
		
		var desc := Label.new()
		desc.text = u["desc"]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 12)
		desc.modulate = Color(0.8, 0.8, 0.85)
		
		vbox.add_child(title)
		vbox.add_child(desc)
		
		var btn_upg := Button.new()
		btn_upg.custom_minimum_size = Vector2(130, 42)
		if lvl >= 5:
			btn_upg.text = "MAXED"
			btn_upg.disabled = true
		else:
			var cost: int = SaveManager.get_upgrade_cost(u["id"])
			btn_upg.text = "UPGRADE\n(%d Shades)" % cost
			btn_upg.disabled = (SaveManager.shades < cost)
			var cap_id: String = u["id"]
			btn_upg.pressed.connect(func():
				SaveManager.upgrade_stat(cap_id)
			)
			
		hbox.add_child(vbox)
		hbox.add_child(btn_upg)
		card.add_child(hbox)
		upgrades_list.add_child(card)
	SafeAreaHelperClass.enable_touch_scroll_passthrough(upgrades_list)
