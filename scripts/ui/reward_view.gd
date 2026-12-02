class_name RewardView
extends Control

# Abyssal Altar reward screen for post-encounter Soul Echo choices.
# Presents legendary / epic blessing cards with winged rarity banners,
# bold ability icons, stat arrow ratings (ATK PWR ↑↑↑), refresh rolls, and run spoils.

signal reward_claimed_and_continue()
signal victory_return_requested()
signal settings_requested()

@export var lbl_title: Label
@export var lbl_gold_earned: Label
@export var lbl_shades_earned: Label
@export var choices_container: HBoxContainer
@export var btn_refresh: Button
@export var lbl_refresh_left: Label
@export var btn_continue: Button

var selected_item_choice: ItemData = null
var is_claimed: bool = false
var is_boss_reward: bool = false
var refreshes_left: int = 1
var btn_menu: Button = null
var btn_victory_return: Button = null
var claim_feedback_label: Label = null
var combat_report_label: Label = null

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

func _ready() -> void:
	if btn_continue:
		btn_continue.pressed.connect(_on_continue_pressed)
	if btn_refresh:
		btn_refresh.pressed.connect(_on_refresh_pressed)
	_ensure_menu_button()
	_ensure_victory_return_button()
	_style_action_buttons()
	claim_feedback_label = get_node_or_null("VBox/ClaimFeedback") as Label
	_ensure_combat_report_label()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)

func _ensure_combat_report_label() -> void:
	if combat_report_label:
		return
	var vbox := get_node_or_null("VBox") as VBoxContainer
	if not vbox:
		return
	combat_report_label = Label.new()
	combat_report_label.name = "CombatReport"
	combat_report_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combat_report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	combat_report_label.add_theme_font_size_override("font_size", 12)
	combat_report_label.add_theme_color_override("font_color", Color(0.72, 0.80, 0.90, 0.95))
	vbox.add_child(combat_report_label)
	if btn_continue and btn_continue.get_parent() == vbox:
		vbox.move_child(combat_report_label, btn_continue.get_index())

func _style_action_buttons() -> void:
	if btn_refresh:
		btn_refresh.focus_mode = Control.FOCUS_NONE
		var r_sb := StyleBoxFlat.new()
		r_sb.bg_color = Color(0.12, 0.14, 0.24, 0.95)
		r_sb.border_color = Color(0.85, 0.72, 0.3, 0.9)
		r_sb.set_border_width_all(1)
		r_sb.set_corner_radius_all(10)
		btn_refresh.add_theme_stylebox_override("normal", r_sb)
		btn_refresh.add_theme_stylebox_override("hover", r_sb)
		btn_refresh.add_theme_stylebox_override("pressed", r_sb)
	if btn_continue:
		btn_continue.focus_mode = Control.FOCUS_NONE
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.24, 0.16, 0.38, 0.98)
		c_sb.border_color = Color(1.0, 0.84, 0.38, 1.0)
		c_sb.set_border_width_all(2)
		c_sb.set_corner_radius_all(12)
		btn_continue.add_theme_stylebox_override("normal", c_sb)
		btn_continue.add_theme_stylebox_override("hover", c_sb)
		btn_continue.add_theme_stylebox_override("pressed", c_sb)
		btn_continue.add_theme_color_override("font_color", Color(1.0, 0.94, 0.65, 1.0))

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var top_inset := float(safe.get("top", 24.0))
	var bot_inset := float(safe.get("bottom", 20.0))
	var left_inset := float(safe.get("left", 14.0))
	var right_inset := float(safe.get("right", 14.0))
	var avail_w := vp.x - left_inset - right_inset - 24.0
	var avail_h := vp.y - top_inset - bot_inset - 68.0
	var vbox := get_node_or_null("VBox") as Control
	if vbox:
		vbox.offset_left = left_inset + 12.0
		vbox.offset_right = -(right_inset + 12.0)
		vbox.offset_top = top_inset + 52.0
		vbox.offset_bottom = -(bot_inset + 16.0)
	if choices_container:
		var card_w := clampf((avail_w - 24.0) / 3.0, 145.0, 224.0)
		var card_h := clampf(avail_h * 0.44, 290.0, 390.0)
		for c in choices_container.get_children():
			if c is Control:
				c.custom_minimum_size = Vector2(card_w, card_h)
	if btn_menu:
		btn_menu.offset_top = top_inset + 6.0
		btn_menu.offset_bottom = top_inset + 46.0
		btn_menu.offset_right = -(right_inset + 8.0)
		btn_menu.offset_left = -(right_inset + 104.0)


func _ensure_menu_button() -> void:
	if btn_menu:
		return
	btn_menu = get_node_or_null("BtnMenu") as Button
	if btn_menu:
		return
	btn_menu = Button.new()
	btn_menu.name = "BtnMenu"
	btn_menu.text = "MENU"
	btn_menu.custom_minimum_size = Vector2(96, 40)
	btn_menu.anchor_left = 1.0
	btn_menu.anchor_right = 1.0
	btn_menu.anchor_top = 0.0
	btn_menu.anchor_bottom = 0.0
	btn_menu.offset_left = -114.0
	btn_menu.offset_right = -18.0
	btn_menu.offset_top = 18.0
	btn_menu.offset_bottom = 58.0
	btn_menu.add_theme_font_size_override("font_size", 15)
	btn_menu.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65, 1.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.13, 0.22, 0.92)
	sb.border_color = Color(0.55, 0.45, 0.72, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	btn_menu.add_theme_stylebox_override("normal", sb)
	btn_menu.add_theme_stylebox_override("hover", sb)
	btn_menu.add_theme_stylebox_override("pressed", sb)
	btn_menu.pressed.connect(func(): settings_requested.emit())
	add_child(btn_menu)

func _ensure_victory_return_button() -> void:
	if btn_victory_return:
		return
	var vbox := get_node_or_null("VBox") as VBoxContainer
	if not vbox:
		return
	btn_victory_return = Button.new()
	btn_victory_return.name = "BtnVictoryCampaign"
	btn_victory_return.custom_minimum_size = Vector2(0, 48)
	btn_victory_return.text = "CLAIM VICTORY · RETURN TO CAMPAIGN"
	btn_victory_return.visible = false
	btn_victory_return.focus_mode = Control.FOCUS_NONE
	btn_victory_return.add_theme_font_size_override("font_size", 15)
	btn_victory_return.add_theme_color_override("font_color", Color(0.95, 0.90, 0.72, 1.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.22, 0.16, 0.95)
	sb.border_color = Color(0.42, 0.84, 0.56, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	btn_victory_return.add_theme_stylebox_override("normal", sb)
	btn_victory_return.add_theme_stylebox_override("hover", sb)
	btn_victory_return.add_theme_stylebox_override("pressed", sb)
	btn_victory_return.pressed.connect(_on_victory_return_pressed)
	vbox.add_child(btn_victory_return)

func setup(is_boss: bool) -> void:
	is_claimed = false
	is_boss_reward = is_boss
	selected_item_choice = null
	refreshes_left = 1
	_update_refresh_ui()
	
	var gold_gain := 50 if is_boss else 20
	var shades_gain := 12 if is_boss else 2
	var is_tower_conquered := is_boss and GameManager and GameManager.floor_number >= 5
	
	GameManager.add_gold(gold_gain)
	GameManager.add_run_shades(shades_gain)
	
	if lbl_title:
		if is_tower_conquered:
			lbl_title.text = "✦ TOWER CONQUERED — LORD MALAKAR VANQUISHED! ✦"
		elif is_boss and GameManager.floor_number == 1:
			lbl_title.text = "✦ THE HOLLOW SENTINEL FALLS — FIRST SEAL RESTORED ✦"
		elif is_boss:
			lbl_title.text = "✦ FLOOR %02d GUARDIAN VANQUISHED! CLAIM CELESTIAL GEAR ✦" % (GameManager.floor_number if GameManager else 1)
		else:
			lbl_title.text = "✦ ABYSSAL ALTAR RESONANCE ✦\nBind a Soul Echo to shape your descent"
	if lbl_gold_earned:
		lbl_gold_earned.text = "+%d Gold" % gold_gain
	if lbl_shades_earned:
		lbl_shades_earned.text = "+%d Shades" % shades_gain
		
	_generate_item_choices(is_boss)
	if combat_report_label:
		var report := GameManager.get_run_combat_report()
		combat_report_label.text = "RUN DAMAGE DEALT  %d     •     DAMAGE TAKEN  %d     •     CRITICALS  %d" % [
			roundi(float(report.get("damage_dealt", 0.0))),
			roundi(float(report.get("damage_received", 0.0))),
			int(report.get("critical_hits", 0))
		]
	if claim_feedback_label:
		claim_feedback_label.text = "Tap a blessing card to select your reward."
	if btn_continue:
		btn_continue.text = ("ENDLESS FLOOR %d (SKIP)" % (GameManager.floor_number + 1)) if is_tower_conquered else "SKIP BLESSING"
	if btn_victory_return:
		btn_victory_return.visible = is_tower_conquered

func _update_refresh_ui() -> void:
	if lbl_refresh_left:
		lbl_refresh_left.text = "Skill refreshes left: %d" % refreshes_left
	if btn_refresh:
		btn_refresh.disabled = (refreshes_left <= 0)
		btn_refresh.modulate = Color(1.0, 1.0, 1.0) if refreshes_left > 0 else Color(0.6, 0.6, 0.6)

func _on_refresh_pressed() -> void:
	if is_claimed or refreshes_left <= 0:
		return
	refreshes_left -= 1
	# A reroll replaces every visible card, so discard any selection from
	# the previous set. Otherwise Continue could grant a hidden old reward.
	selected_item_choice = null
	if claim_feedback_label:
		claim_feedback_label.text = "Choose a new blessing from the refreshed rewards."
	_update_refresh_ui()
	if AudioManager:
		AudioManager.play_sfx("item_rotate")
	_generate_item_choices(is_boss_reward)

func get_reward_item_pool(is_boss: bool) -> Array[ItemData]:
	var pool: Array[ItemData] = []
	for item_data in ItemDatabase.get_all_items():
		var is_persistent_gear := not item_data.equipment_slot.is_empty()
		if is_boss:
			if is_persistent_gear and not SaveManager.has_gear_item(item_data.id):
				pool.append(item_data)
		elif not is_persistent_gear:
			pool.append(item_data)

	# Once every gear definition has been collected, boss rewards fall back to run items.
	if pool.is_empty():
		for item_data in ItemDatabase.get_all_items():
			if item_data.equipment_slot.is_empty():
				pool.append(item_data)
	return pool


func _generate_item_choices(is_boss: bool) -> void:
	if not choices_container:
		return
	for c in choices_container.get_children():
		c.queue_free()
		
	var pool: Array[ItemData] = get_reward_item_pool(is_boss)
	pool.shuffle()
	
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	var avail_w := maxf(460.0, vp.x - 52.0)
	var card_w := clampf((avail_w - 24.0) / 3.0, 145.0, 224.0)
	var card_h := clampf(vp.y * 0.34, 290.0, 390.0)
	var count: int = mini(3, pool.size())
	for i in range(count):
		var item_data: ItemData = pool[i]
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(card_w, card_h)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		# Custom Rarity Border & Styling (Archero 2 Valkyrie style)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.09, 0.07, 0.14, 0.96)
		style.set_border_width_all(2)
		
		var banner_title := "✦ RARE ✦"
		var banner_color := Color(0.35, 0.8, 1.0) # Tier 1
		if item_data.tier == 2:
			banner_title = "⭐ EPIC ⭐"
			banner_color = Color(0.8, 0.4, 1.0) # Tier 2
		elif item_data.tier >= 3:
			banner_title = "👑 LEGENDARY 👑"
			banner_color = Color(1.0, 0.85, 0.25) # Tier 3
			
		style.border_color = banner_color
		style.set_corner_radius_all(12)
		style.shadow_color = Color(0, 0, 0, 0.65)
		style.shadow_size = 6
		style.content_margin_left = 12
		style.content_margin_right = 12
		style.content_margin_top = 10
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)
		
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		
		# 1. Crown / Winged Rarity Banner Pill
		var banner_panel := PanelContainer.new()
		var b_style := StyleBoxFlat.new()
		b_style.bg_color = Color(banner_color.r * 0.25, banner_color.g * 0.25, banner_color.b * 0.25, 0.9)
		b_style.set_border_width_all(1)
		b_style.border_color = banner_color
		b_style.set_corner_radius_all(6)
		b_style.content_margin_left = 6
		b_style.content_margin_right = 6
		b_style.content_margin_top = 2
		b_style.content_margin_bottom = 2
		banner_panel.add_theme_stylebox_override("panel", b_style)
		
		var banner_lbl := Label.new()
		banner_lbl.text = banner_title
		banner_lbl.modulate = banner_color
		banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner_lbl.add_theme_font_size_override("font_size", 12)
		banner_panel.add_child(banner_lbl)
		
		# 2. Blessing Title
		var name_lbl := Label.new()
		name_lbl.text = item_data.name
		name_lbl.modulate = Color(1.0, 1.0, 1.0)
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 16)
		
		# 3. High-Contrast Icon Panel
		var icon_panel := PanelContainer.new()
		icon_panel.custom_minimum_size = Vector2(80, 80)
		icon_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var icon_style := StyleBoxFlat.new()
		icon_style.bg_color = Color(0.05, 0.04, 0.08, 0.92)
		icon_style.set_border_width_all(2)
		icon_style.border_color = banner_color
		icon_style.set_corner_radius_all(10)
		icon_panel.add_theme_stylebox_override("panel", icon_style)
		
		var icon_rect := TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(72, 72)
		icon_rect.texture = item_data.get_icon_texture()
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_panel.add_child(icon_rect)
		
		# 4. Stat Arrows & Ratings (Archero 2 style)
		var stats_lbl := Label.new()
		var stat_lines: Array[String] = []
		if item_data.bonus_atk > 0:
			var arrows := "↑↑" if item_data.bonus_atk < 10 else "↑↑↑↑"
			stat_lines.append("ATK PWR %s (+%.0f)" % [arrows, item_data.bonus_atk])
		if item_data.bonus_hp > 0:
			stat_lines.append("MAX HP ↑↑↑ (+%.0f)" % item_data.bonus_hp)
		if item_data.bonus_crit > 0:
			stat_lines.append("CRIT RATE ↑↑ (+%.0f%%)" % (item_data.bonus_crit * 100.0))
		if item_data.bonus_speed > 0:
			stat_lines.append("SPEED ↑↑ (+%.0f)" % item_data.bonus_speed)
		if item_data.bonus_atk_speed > 0:
			stat_lines.append("ATK SPD ↑↑↑ (+%.0f%%)" % (item_data.bonus_atk_speed * 100.0))
		if item_data.passive_type != "none":
			stat_lines.append(item_data.passive_type.capitalize() + " Infusion")
			
		stats_lbl.text = "\n".join(stat_lines) if not stat_lines.is_empty() else "Special Relic"
		stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats_lbl.add_theme_font_size_override("font_size", 12)
		stats_lbl.modulate = Color(0.3, 1.0, 0.6)
		
		# 5. Lore / Ability Description
		var desc_lbl := Label.new()
		desc_lbl.text = item_data.description
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.modulate = Color(0.85, 0.85, 0.95, 0.9)
		desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		
		# 6. Select Button
		var btn_pick := Button.new()
		btn_pick.name = "PickBtn"
		btn_pick.custom_minimum_size = Vector2(0, 42)
		btn_pick.text = "CLAIM GEAR" if not item_data.equipment_slot.is_empty() else "SELECT BLESSING"
		btn_pick.focus_mode = Control.FOCUS_NONE
		btn_pick.add_theme_font_size_override("font_size", 13)
		card.set_meta("base_border_color", banner_color)
		card.set_meta("pick_default_text", btn_pick.text)
		var cap_data := item_data
		var cap_card := card
		btn_pick.pressed.connect(func():
			_select_item(cap_data, cap_card)
		)
		
		# Card click fallback
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_select_item(cap_data, cap_card)
			elif ev is InputEventScreenTouch and ev.pressed:
				_select_item(cap_data, cap_card)
		)
		
		vbox.add_child(banner_panel)
		vbox.add_child(name_lbl)
		vbox.add_child(icon_panel)
		vbox.add_child(stats_lbl)
		vbox.add_child(desc_lbl)
		vbox.add_child(btn_pick)
		card.add_child(vbox)
		choices_container.add_child(card)

func _select_item(data: ItemData, card_node: PanelContainer) -> void:
	selected_item_choice = data
	for c in choices_container.get_children():
		var panel := c as PanelContainer
		if not panel:
			continue
		var is_chosen := (panel == card_node)
		panel.modulate = Color.WHITE if is_chosen else Color(0.76, 0.78, 0.85, 0.92)
		var sb := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		if sb:
			var base_col: Color = panel.get_meta("base_border_color", Color(0.35, 0.8, 1.0))
			sb.border_color = Color(1.0, 0.88, 0.32, 1.0) if is_chosen else base_col
			sb.set_border_width_all(3 if is_chosen else 2)
			sb.shadow_color = Color(1.0, 0.82, 0.25, 0.45) if is_chosen else Color(0, 0, 0, 0.65)
			sb.shadow_size = 12 if is_chosen else 6
			panel.add_theme_stylebox_override("panel", sb)
		var pick_btn := panel.find_child("PickBtn", true, false) as Button
		if pick_btn:
			pick_btn.text = "✓ SELECTED" if is_chosen else str(panel.get_meta("pick_default_text", "SELECT BLESSING"))
	if claim_feedback_label:
		claim_feedback_label.text = "Selected: %s" % data.name
	if btn_continue:
		btn_continue.text = "CLAIM & CONTINUE"
	if AudioManager:
		AudioManager.play_sfx("item_pickup")

func _grant_overflow_compensation(item_data: ItemData) -> void:
	# Never silently discard a claimed reward when both storage areas are full.
	var compensation := 25 + maxi(0, item_data.tier - 1) * 25
	GameManager.add_gold(compensation)
	if claim_feedback_label:
		claim_feedback_label.text = "Storage full — %s converted into +%d bonus gold." % [item_data.name, compensation]

func _grant_selected_reward() -> void:
	if selected_item_choice:
		var inst := ItemInstance.new(selected_item_choice)
		if not selected_item_choice.equipment_slot.is_empty():
			# Boss gear is permanent profile loot, never a run-only altar item.
			if not SaveManager.add_gear_item(inst):
				_grant_overflow_compensation(selected_item_choice)
		elif GameManager.add_item_to_backpack(inst):
			pass
		else:
			var placed := false
			if GameManager.grid_manager:
				for y in range(GameManager.grid_manager.height):
					for x in range(GameManager.grid_manager.width):
						if GameManager.move_item_to_altar(inst, Vector2i(x, y)):
							placed = true
							break
					if placed:
						break
			if not placed:
				_grant_overflow_compensation(selected_item_choice)
	elif claim_feedback_label:
		claim_feedback_label.text = "No blessing selected — journey continued without an item."

func _on_continue_pressed() -> void:
	if is_claimed:
		return
	is_claimed = true
	_grant_selected_reward()
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	reward_claimed_and_continue.emit()

func _on_victory_return_pressed() -> void:
	if is_claimed:
		return
	is_claimed = true
	_grant_selected_reward()
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	victory_return_requested.emit()
