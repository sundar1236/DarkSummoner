class_name BlacksmithModal
extends Control

signal gear_upgraded(slot_name: String, new_level: int)
signal gear_purchased(item_id: String)
signal closed()

@export var btn_upgrade_weapon: Button
@export var btn_upgrade_armor: Button
@export var btn_upgrade_ring: Button
@export var btn_upgrade_helmet: Button
@export var btn_upgrade_boots: Button
@export var btn_upgrade_amulet: Button
@export var btn_close: Button
@export var lbl_gold_balance: Label
@export var shop_items_container: VBoxContainer

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

func _ready() -> void:
	var backdrop := get_node_or_null("Backdrop") as Control
	if backdrop:
		backdrop.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				if AudioManager: AudioManager.play_sfx("ui_click")
				visible = false
				closed.emit()
		)
	if btn_close:
		btn_close.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			visible = false
			closed.emit()
		)
	if btn_upgrade_weapon:
		btn_upgrade_weapon.pressed.connect(func(): _upgrade_slot("weapon"))
	if btn_upgrade_armor:
		btn_upgrade_armor.pressed.connect(func(): _upgrade_slot("armor"))
	if btn_upgrade_ring:
		btn_upgrade_ring.pressed.connect(func(): _upgrade_slot("ring"))
	if btn_upgrade_helmet:
		btn_upgrade_helmet.pressed.connect(func(): _upgrade_slot("helmet"))
	if btn_upgrade_boots:
		btn_upgrade_boots.pressed.connect(func(): _upgrade_slot("boots"))
	if btn_upgrade_amulet:
		btn_upgrade_amulet.pressed.connect(func(): _upgrade_slot("amulet"))
	var shop_scroll := get_node_or_null("CenterContainer/Card/VBox/ShopScroll")
	if shop_scroll:
		SafeAreaHelperClass.enable_touch_scroll_passthrough(shop_scroll)
		
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)
	refresh_modal()
	if SaveManager:
		SaveManager.gold_changed.connect(func(_g): refresh_modal())
		SaveManager.profile_changed.connect(refresh_modal)

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var avail_h := maxf(460.0, vp.y - float(safe.get("top", 24.0)) - float(safe.get("bottom", 20.0)) - 24.0)
	var card_w := clampf(vp.x - float(safe.get("left", 14.0)) - float(safe.get("right", 14.0)) - 16.0, 300.0, 580.0)
	var card := get_node_or_null("CenterContainer/Card") as Control
	if card:
		card.custom_minimum_size = Vector2(card_w, 0.0)
	var compact := avail_h < 780.0
	var upgrade_grid := get_node_or_null("CenterContainer/Card/VBox/UpgradeGrid") as GridContainer
	if upgrade_grid:
		upgrade_grid.columns = 1 if card_w < 380.0 else 2
	var cell_w := clampf((card_w - 60.0) * (1.0 if card_w < 380.0 else 0.5), 140.0, 260.0)
	var btn_h := 52.0 if compact else 58.0
	for btn in [btn_upgrade_weapon, btn_upgrade_armor, btn_upgrade_ring, btn_upgrade_helmet, btn_upgrade_boots, btn_upgrade_amulet]:
		if btn:
			btn.custom_minimum_size = Vector2(cell_w, btn_h)
			btn.add_theme_font_size_override("font_size", 13 if compact else 14)
	var vbox := get_node_or_null("CenterContainer/Card/VBox") as VBoxContainer
	if vbox:
		vbox.add_theme_constant_override("separation", 8 if compact else 12)
	var shop_scroll := get_node_or_null("CenterContainer/Card/VBox/ShopScroll") as Control
	if shop_scroll:
		shop_scroll.custom_minimum_size = Vector2(clampf(card_w - 44.0, 240.0, 520.0), clampf(avail_h * 0.24, 120.0, 200.0))

func open_modal() -> void:
	visible = true
	refresh_modal()
	if AudioManager: AudioManager.play_sfx("ui_click")

func refresh_modal() -> void:
	if not SaveManager:
		return
	if lbl_gold_balance:
		lbl_gold_balance.text = "Available Gold: 🪙 %s" % _format_num(SaveManager.profile_gold)
	_refresh_upgrade_button(btn_upgrade_weapon, "weapon", "Forge Weapon")
	_refresh_upgrade_button(btn_upgrade_armor, "armor", "Reinforce Armor")
	_refresh_upgrade_button(btn_upgrade_ring, "ring", "Infuse Ring")
	_refresh_upgrade_button(btn_upgrade_helmet, "helmet", "Temper Helmet")
	_refresh_upgrade_button(btn_upgrade_boots, "boots", "Reinforce Boots")
	_refresh_upgrade_button(btn_upgrade_amulet, "amulet", "Enchant Amulet")
	_refresh_shop_items()

func _refresh_upgrade_button(button: Button, slot_name: String, action_name: String) -> void:
	if not button or not SaveManager:
		return
	var item: ItemInstance = SaveManager.get_equipped_gear(slot_name)
	if not item or not item.data:
		button.text = "No %s equipped" % slot_name
		button.disabled = true
		return
	var cost: int = SaveManager.get_gear_upgrade_cost(slot_name)
	button.text = "%s\n%s Lv.%d→%d · 🪙 %d" % [
		action_name, item.data.name, item.upgrade_level, item.upgrade_level + 1, cost
	]
	button.disabled = SaveManager.profile_gold < cost

func _refresh_shop_items() -> void:
	if not shop_items_container:
		return
	for child in shop_items_container.get_children():
		shop_items_container.remove_child(child)
		child.queue_free()

	var available_items: Array[ItemData] = []
	for item_data in ItemDatabase.get_all_items():
		if item_data.equipment_slot.is_empty() or SaveManager.has_gear_item(item_data.id):
			continue
		available_items.append(item_data)
	available_items.sort_custom(func(a: ItemData, b: ItemData) -> bool:
		if a.tier == b.tier:
			return a.price < b.price
		return a.tier < b.tier
	)

	if available_items.is_empty():
		var empty_label := Label.new()
		empty_label.text = "All available forge designs collected."
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		shop_items_container.add_child(empty_label)
		return

	for item_data in available_items:
		var item_id := item_data.id
		var row_card := PanelContainer.new()
		var row_sb := StyleBoxFlat.new()
		row_sb.bg_color = Color(0.06, 0.075, 0.12, 0.95)
		row_sb.border_color = Color(0.36, 0.42, 0.56, 0.8)
		row_sb.set_border_width_all(1)
		row_sb.set_corner_radius_all(8)
		row_sb.set_content_margin_all(10.0)
		row_card.add_theme_stylebox_override("panel", row_sb)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row_card.add_child(hbox)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		hbox.add_child(info_vb)

		var title := Label.new()
		title.text = "%s (%s · T%d)" % [item_data.name, item_data.equipment_slot.capitalize(), item_data.tier]
		title.add_theme_font_size_override("font_size", 14)
		title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55, 1.0))
		info_vb.add_child(title)

		var desc := Label.new()
		desc.text = item_data.description
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 11)
		desc.add_theme_color_override("font_color", Color(0.76, 0.8, 0.88, 1.0))
		info_vb.add_child(desc)

		var button := Button.new()
		button.custom_minimum_size = Vector2(116, 42)
		button.text = "BUY\n🪙 %d" % item_data.price
		button.add_theme_font_size_override("font_size", 13)
		button.disabled = SaveManager.profile_gold < item_data.price
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func(): _purchase_gear(item_id))
		hbox.add_child(button)
		shop_items_container.add_child(row_card)
	SafeAreaHelperClass.enable_touch_scroll_passthrough(shop_items_container)


func _purchase_gear(item_id: String) -> void:
	if not SaveManager:
		return
	if SaveManager.buy_gear_item(item_id):
		refresh_modal()
		gear_purchased.emit(item_id)
	else:
		if AudioManager:
			AudioManager.play_sfx("ui_error")


func _upgrade_slot(slot: String) -> void:
	if not SaveManager:
		return
	if SaveManager.upgrade_equipped_gear(slot):
		var item: ItemInstance = SaveManager.get_equipped_gear(slot)
		refresh_modal()
		if item:
			gear_upgraded.emit(slot, item.upgrade_level)
	else:
		if AudioManager:
			AudioManager.play_sfx("ui_error")


func _format_num(val: int) -> String:
	if val < 1000:
		return str(val)
	@warning_ignore("integer_division")
	var thousands := val / 1000
	var rem := val % 1000
	return "%d,%03d" % [thousands, rem]
