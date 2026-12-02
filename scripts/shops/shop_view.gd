class_name ShopView
extends Control

# Working Shop with Blacksmith, Potion Merchant, and Relic Merchant.
# Validates gold, updates inventory safely, and handles purchases.

signal leave_shop_requested()
signal settings_requested()

@export var btn_tab_blacksmith: Button
@export var btn_tab_potion: Button
@export var btn_tab_relic: Button

@export var items_grid: HFlowContainer
@export var lbl_gold: Label
@export var btn_leave: Button
@export var btn_altar: Button

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

var current_category: String = "blacksmith"
var btn_menu: Button = null
var lbl_toast: Label = null
var _toast_tween: Tween = null

# Store stock per category: Array of Dictionary { "data": ItemData, "cost": int, "purchased": bool }
var shop_stock: Dictionary = {
	"blacksmith": [],
	"potion_merchant": [],
	"relic_merchant": []
}

func _ready() -> void:
	_init_shop_stock()
	_ensure_menu_button()
	_ensure_toast_label()
	_style_chrome()
	_setup_signals()
	_update_category("blacksmith")
	_refresh_gold_label()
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
		vbox.offset_left = float(safe.get("left", 14.0)) + 8.0
		vbox.offset_right = -(float(safe.get("right", 14.0)) + 8.0)
		vbox.offset_top = float(safe.get("top", 24.0)) + 6.0
		vbox.offset_bottom = -(float(safe.get("bottom", 20.0)) + 8.0)
	_render_stock()


func _ensure_menu_button() -> void:
	if btn_menu:
		return
	var header := get_node_or_null("VBox/Header") as HBoxContainer
	btn_menu = get_node_or_null("VBox/Header/BtnMenu") as Button
	if not btn_menu:
		btn_menu = get_node_or_null("BtnMenu") as Button
	if btn_menu:
		return
	btn_menu = Button.new()
	btn_menu.name = "BtnMenu"
	btn_menu.text = "MENU"
	btn_menu.custom_minimum_size = Vector2(72, 36)
	btn_menu.add_theme_font_size_override("font_size", 14)
	btn_menu.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65, 1.0))
	var sb := _make_box_style(Color(0.14, 0.13, 0.22, 0.94), Color(0.55, 0.45, 0.72, 0.85), 1, 8, 6)
	btn_menu.add_theme_stylebox_override("normal", sb)
	btn_menu.add_theme_stylebox_override("hover", _make_box_style(Color(0.20, 0.18, 0.30, 0.98), Color(0.75, 0.62, 0.92, 0.95), 1, 8, 6))
	btn_menu.add_theme_stylebox_override("pressed", sb)
	btn_menu.pressed.connect(func(): settings_requested.emit())
	if header:
		header.add_child(btn_menu)
		if btn_leave and btn_leave.get_parent() == header:
			header.move_child(btn_menu, btn_leave.get_index())
	else:
		add_child(btn_menu)


func _ensure_toast_label() -> void:
	if lbl_toast:
		return
	var vbox := get_node_or_null("VBox") as VBoxContainer
	if not vbox:
		return
	lbl_toast = Label.new()
	lbl_toast.name = "LblToast"
	lbl_toast.visible = false
	lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_toast.add_theme_font_size_override("font_size", 14)
	lbl_toast.add_theme_color_override("font_color", Color(1.0, 0.72, 0.48, 1.0))
	vbox.add_child(lbl_toast)
	var scroll := get_node_or_null("VBox/Scroll") as Control
	if scroll:
		vbox.move_child(lbl_toast, scroll.get_index())


func _show_toast(msg: String, is_error: bool = true) -> void:
	if not lbl_toast:
		return
	lbl_toast.text = msg
	lbl_toast.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1.0) if is_error else Color(0.52, 0.95, 0.65, 1.0))
	lbl_toast.modulate = Color(1, 1, 1, 1)
	lbl_toast.visible = true
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.6)
	_toast_tween.tween_property(lbl_toast, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func():
		if is_instance_valid(lbl_toast):
			lbl_toast.visible = false
	)


func _make_box_style(bg: Color, border: Color, border_w: int = 1, radius: int = 10, pad: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb


func _style_chrome() -> void:
	if btn_leave:
		btn_leave.text = "TO ALTAR ▸"
		btn_leave.add_theme_font_size_override("font_size", 14)
		btn_leave.add_theme_color_override("font_color", Color(0.98, 0.90, 0.68, 1.0))
		btn_leave.add_theme_stylebox_override("normal", _make_box_style(Color(0.20, 0.14, 0.10, 0.95), Color(0.82, 0.66, 0.30, 0.9), 1, 8, 6))
		btn_leave.add_theme_stylebox_override("hover", _make_box_style(Color(0.28, 0.20, 0.14, 0.98), Color(0.95, 0.78, 0.38, 1.0), 1, 8, 6))
		btn_leave.add_theme_stylebox_override("pressed", _make_box_style(Color(0.16, 0.11, 0.08, 0.98), Color(0.82, 0.66, 0.30, 0.9), 1, 8, 6))


func _style_tabs() -> void:
	var tab_map := {
		"blacksmith": btn_tab_blacksmith,
		"potion_merchant": btn_tab_potion,
		"relic_merchant": btn_tab_relic,
	}
	for cat_key in tab_map:
		var btn: Button = tab_map[cat_key]
		if not btn:
			continue
		var active: bool = (cat_key == current_category)
		var bg := Color(0.20, 0.15, 0.28, 0.98) if active else Color(0.10, 0.08, 0.15, 0.92)
		var border := Color(0.92, 0.74, 0.34, 0.95) if active else Color(0.35, 0.28, 0.48, 0.70)
		var fg := Color(0.98, 0.88, 0.56, 1.0) if active else Color(0.76, 0.73, 0.84, 1.0)
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_color_override("font_color", fg)
		btn.add_theme_stylebox_override("normal", _make_box_style(bg, border, 2 if active else 1, 8, 6))
		btn.add_theme_stylebox_override("hover", _make_box_style(bg.lightened(0.08), border, 2 if active else 1, 8, 6))
		btn.add_theme_stylebox_override("pressed", _make_box_style(bg, border, 2 if active else 1, 8, 6))


func reset_stock() -> void:
	_init_shop_stock()
	_update_category("blacksmith")
	_refresh_gold_label()


func _setup_signals() -> void:
	if btn_tab_blacksmith:
		btn_tab_blacksmith.pressed.connect(func(): _update_category("blacksmith"))
	if btn_tab_potion:
		btn_tab_potion.pressed.connect(func(): _update_category("potion_merchant"))
	if btn_tab_relic:
		btn_tab_relic.pressed.connect(func(): _update_category("relic_merchant"))
	if btn_leave:
		btn_leave.pressed.connect(func(): leave_shop_requested.emit())
	if btn_altar:
		btn_altar.pressed.connect(func(): leave_shop_requested.emit())
	if GameManager:
		GameManager.gold_changed.connect(func(_g: int): _refresh_gold_label())

func _init_shop_stock() -> void:
	# Blacksmith: Weapons, shields, upgrades
	shop_stock["blacksmith"] = [
		{ "data": ItemDatabase.get_item("shadow_dagger"), "cost": 25, "is_potion": false, "sold": false },
		{ "data": ItemDatabase.get_item("shadow_blade"), "cost": 50, "is_potion": false, "sold": false },
		{ "data": ItemDatabase.get_item("iron_shield"), "cost": 30, "is_potion": false, "sold": false },
		{ "data": ItemDatabase.get_item("void_shield"), "cost": 65, "is_potion": false, "sold": false }
	]
	
	# Potion Merchant: Potions & Vitality
	shop_stock["potion_merchant"] = [
		{ "data": null, "cost": 20, "is_potion": true, "name": "Healing Potion (+1)", "desc": "Restores 1 potion charge.", "sold": false },
		{ "data": ItemDatabase.get_item("blood_chalice"), "cost": 35, "is_potion": false, "sold": false }
	]
	
	# Relic Merchant: Runes, Cores, Magical Relics
	shop_stock["relic_merchant"] = [
		{ "data": ItemDatabase.get_item("fire_rune"), "cost": 30, "is_potion": false, "sold": false },
		{ "data": ItemDatabase.get_item("wolf_core"), "cost": 40, "is_potion": false, "sold": false },
		{ "data": ItemDatabase.get_item("lightning_orb"), "cost": 45, "is_potion": false, "sold": false },
		{ "data": ItemDatabase.get_item("soul_urn"), "cost": 40, "is_potion": false, "sold": false }
	]

func _update_category(cat: String) -> void:
	current_category = cat
	_style_tabs()
	_render_stock()

func _refresh_gold_label() -> void:
	if lbl_gold:
		lbl_gold.text = "Run Gold: %d" % GameManager.run_gold

func _render_stock() -> void:
	if not items_grid:
		return
	for c in items_grid.get_children():
		c.queue_free()

	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	var usable_w := maxf(260.0, vp.x - 48.0)
	var card_w := clampf((usable_w - 14.0) * 0.5, 250.0, 360.0) if usable_w >= 560.0 else clampf(usable_w, 260.0, 440.0)

	var stock_list: Array = shop_stock.get(current_category, [])
	for entry in stock_list:
		var is_sold: bool = entry.get("sold", false)
		var cost: int = entry.get("cost", 30)
		var d: ItemData = entry.get("data", null)
		var is_potion: bool = entry.get("is_potion", false)
		var accent: Color = Color(0.45, 0.92, 0.55) if is_potion else (d.color if d else Color(0.75, 0.65, 0.92))

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(card_w, 118)
		card.add_theme_stylebox_override("panel", _make_box_style(
			Color(0.09, 0.08, 0.14, 0.96),
			accent.darkened(0.25) if not is_sold else Color(0.25, 0.23, 0.30, 0.65),
			1, 10, 12
		))

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 10)

		var icon_frame := PanelContainer.new()
		icon_frame.custom_minimum_size = Vector2(48, 48)
		icon_frame.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.04, 0.09, 0.95), accent.darkened(0.15), 1, 8, 4))
		if d and d.get_icon_texture():
			var icon := TextureRect.new()
			icon.texture = d.get_icon_texture()
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.custom_minimum_size = Vector2(38, 38)
			icon_frame.add_child(icon)
		else:
			var badge := Label.new()
			badge.text = "+" if is_potion else "◈"
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			badge.add_theme_font_size_override("font_size", 22)
			badge.add_theme_color_override("font_color", accent)
			icon_frame.add_child(badge)
		top_row.add_child(icon_frame)

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", 3)

		var title := Label.new()
		var desc := Label.new()
		if is_potion:
			title.text = entry.get("name", "Potion")
			title.add_theme_color_override("font_color", Color(0.55, 0.95, 0.62, 1.0))
			desc.text = entry.get("desc", "")
		elif d:
			title.text = "%s (Tier %d)" % [d.name, d.tier]
			title.add_theme_color_override("font_color", d.color.lightened(0.18))
			desc.text = d.description
		title.add_theme_font_size_override("font_size", 15)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", Color(0.76, 0.74, 0.84, 1.0))

		text_col.add_child(title)
		text_col.add_child(desc)
		top_row.add_child(text_col)
		vbox.add_child(top_row)

		var btn_buy := Button.new()
		btn_buy.custom_minimum_size = Vector2(0, 36)
		btn_buy.add_theme_font_size_override("font_size", 13)
		if is_sold:
			btn_buy.text = "SOLD OUT"
			btn_buy.disabled = true
			btn_buy.add_theme_stylebox_override("disabled", _make_box_style(Color(0.12, 0.11, 0.16, 0.7), Color(0.28, 0.25, 0.35, 0.5), 1, 7, 6))
		else:
			var can_afford: bool = GameManager.run_gold >= cost
			btn_buy.text = "BUY · %d Gold" % cost
			btn_buy.add_theme_color_override("font_color", Color(0.98, 0.92, 0.70, 1.0) if can_afford else Color(0.85, 0.50, 0.50, 0.95))
			var btn_bg := Color(0.14, 0.26, 0.18, 0.95) if can_afford else Color(0.20, 0.11, 0.14, 0.90)
			var btn_border := Color(0.45, 0.82, 0.52, 0.92) if can_afford else Color(0.55, 0.30, 0.34, 0.75)
			btn_buy.add_theme_stylebox_override("normal", _make_box_style(btn_bg, btn_border, 1, 7, 6))
			btn_buy.add_theme_stylebox_override("hover", _make_box_style(btn_bg.lightened(0.08), btn_border, 1, 7, 6))
			btn_buy.add_theme_stylebox_override("pressed", _make_box_style(btn_bg.darkened(0.08), btn_border, 1, 7, 6))
			var cap_entry: Dictionary = entry
			btn_buy.pressed.connect(func(): _attempt_purchase(cap_entry))

		vbox.add_child(btn_buy)
		card.add_child(vbox)
		items_grid.add_child(card)

func _attempt_purchase(entry: Dictionary) -> void:
	var cost: int = entry.get("cost", 30)
	if GameManager.run_gold < cost:
		if AudioManager: AudioManager.play_sfx("ui_error")
		_show_toast("Need %d Run Gold." % cost, true)
		return

	if entry.get("is_potion", false):
		if GameManager.potions >= GameManager.MAX_POTIONS:
			if AudioManager: AudioManager.play_sfx("ui_error")
			_show_toast("Potions full (%d/%d)." % [GameManager.potions, GameManager.MAX_POTIONS], true)
			return
		GameManager.spend_gold(cost)
		GameManager.potions += 1
		GameManager.potion_count_changed.emit(GameManager.potions)
		entry["sold"] = true
		if AudioManager: AudioManager.play_sfx("shop_buy")
		_show_toast("Purchased %s!" % entry.get("name", "Potion"), false)
	else:
		var d: ItemData = entry.get("data", null)
		if not d: return

		# Try to add to backpack first, or altar
		var inst := ItemInstance.new(d)
		if GameManager.backpack_items.size() >= GameManager.BACKPACK_CAPACITY:
			# Check if altar has space
			var placed: bool = false
			for y in range(GameManager.grid_manager.height):
				for x in range(GameManager.grid_manager.width):
					if GameManager.move_item_to_altar(inst, Vector2i(x, y)):
						placed = true
						break
				if placed: break
			if not placed:
				# Inventory completely full!
				if AudioManager: AudioManager.play_sfx("ui_error")
				_show_toast("Backpack & Altar are full!", true)
				return
		else:
			GameManager.add_item_to_backpack(inst)

		GameManager.spend_gold(cost)
		entry["sold"] = true
		if AudioManager: AudioManager.play_sfx("shop_buy")
		_show_toast("Acquired %s!" % d.name, false)

	_render_stock()
	_refresh_gold_label()
