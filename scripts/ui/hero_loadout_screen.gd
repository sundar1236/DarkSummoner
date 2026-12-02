class_name HeroLoadoutScreen
extends Control

# Hero Loadout Screen (Screen B - Ref Images 4, 5, 6)
# Houses the 3 sub-tabs: Characters (0), Gear (1), Runes / Summoning Circle (2).

@warning_ignore("unused_signal")
signal back_requested()
signal character_changed(char_id: String)
signal star_up_requested(char_id: String)
signal blacksmith_requested()
@warning_ignore("unused_signal")
signal rune_workshop_requested()

@export var active_subtab: int = 1 # Default to Gear or Runes

# Subtab Buttons
@onready var btn_sub_characters: Button = $SubTabHeader/HBox/BtnCharacters
@onready var btn_sub_gear: Button = $SubTabHeader/HBox/BtnGear
@onready var btn_sub_runes: Button = $SubTabHeader/HBox/BtnRunes

# View containers for top half
@onready var view_characters: Control = $ContentContainer/ViewCharacters
@onready var view_gear: Control = $ContentContainer/ViewGear
@onready var view_runes: Control = $ContentContainer/ViewRunes

# Pedestals
@onready var char_pedestal: HeroPedestalView = $ContentContainer/ViewCharacters/TopHalf/PedestalContainer/HeroPedestal
@onready var gear_pedestal: HeroPedestalView = $ContentContainer/ViewGear/TopHalf/CenterHero/HeroPedestal
@onready var char_name_badge: Label = $ContentContainer/ViewCharacters/TopHalf/PedestalContainer/HeroNameBadge
@onready var star_rating_row: Label = $ContentContainer/ViewCharacters/TopHalf/PedestalContainer/StarRatingRow

# Stat Pill
@onready var stat_atk_label: Label = $ContentContainer/ViewGear/TopHalf/StatPill/HBox/Atk
@onready var stat_hp_label: Label = $ContentContainer/ViewGear/TopHalf/StatPill/HBox/Hp

# Skill List Labels
@onready var skill_lbl_1: Label = $ContentContainer/ViewCharacters/TopHalf/SkillCardContainer/VBox/Scroll/SkillList/Skill1
@onready var skill_lbl_2: Label = $ContentContainer/ViewCharacters/TopHalf/SkillCardContainer/VBox/Scroll/SkillList/Skill2
@onready var skill_lbl_3: Label = $ContentContainer/ViewCharacters/TopHalf/SkillCardContainer/VBox/Scroll/SkillList/Skill3
@onready var skill_lbl_4: Label = $ContentContainer/ViewCharacters/TopHalf/SkillCardContainer/VBox/Scroll/SkillList/Skill4

# Character Roster Cards
@onready var ribbon_hunter: Label = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardHunter/VBox/Ribbon
@onready var ribbon_reaper: Label = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardReaper/VBox/Ribbon
@onready var ribbon_binder: Label = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardBinder/VBox/Ribbon
@onready var ribbon_valkyrie: Label = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardValkyrie/VBox/Ribbon

@onready var btn_star_up_hunter: Button = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardHunter/VBox/StarUpBtn
@onready var btn_select_reaper: Button = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardReaper/VBox/SelectBtn
@onready var btn_select_binder: Button = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardBinder/VBox/SelectBtn
@onready var btn_unlock_valkyrie: Button = $ContentContainer/ViewCharacters/BottomRoster/Grid/CardValkyrie/VBox/UnlockBtn

const GEAR_ART_TEXTURES: Dictionary = {
	"shadow_dagger": "res://assets/art/ui_gear/gear_shadow_dagger.png",
	"shadow_blade": "res://assets/art/ui_gear/gear_fire_sword.png",
	"abyssal_scythe": "res://assets/art/ui_gear/gear_fire_sword.png",
	"ember_amulet": "res://assets/art/ui_gear/gear_ember_amulet.png",
	"void_pendant": "res://assets/art/ui_gear/gear_void_amulet.png",
	"wraith_ring": "res://assets/art/ui_gear/gear_wraith_ring.png",
	"soul_band": "res://assets/art/ui_gear/gear_wraith_ring.png",
	"void_helm": "res://assets/art/ui_gear/gear_void_helm.png",
	"storm_circlet": "res://assets/art/ui_gear/gear_void_helm.png",
	"iron_shield": "res://assets/art/ui_gear/gear_iron_shield.png",
	"void_shield": "res://assets/art/ui_gear/gear_iron_shield.png",
	"ranger_boots": "res://assets/art/ui_gear/gear_ranger_boots.png",
	"titan_greaves": "res://assets/art/ui_gear/gear_ranger_boots.png"
}

const SLOT_FALLBACK_ART: Dictionary = {
	"weapon": "res://assets/art/ui_gear/gear_starter_sword.png",
	"amulet": "res://assets/art/ui_gear/gear_ember_amulet.png",
	"ring": "res://assets/art/ui_gear/gear_wraith_ring.png",
	"helmet": "res://assets/art/ui_gear/gear_void_helm.png",
	"armor": "res://assets/art/ui_gear/gear_iron_shield.png",
	"boots": "res://assets/art/ui_gear/gear_ranger_boots.png"
}

const SLOT_ACCENT_COLORS: Dictionary = {
	"weapon": Color(0.76, 0.34, 0.96, 0.95),
	"amulet": Color(0.92, 0.68, 0.25, 0.95),
	"ring": Color(0.32, 0.72, 0.98, 0.95),
	"helmet": Color(0.88, 0.74, 0.34, 0.95),
	"armor": Color(0.86, 0.72, 0.34, 0.95),
	"boots": Color(0.86, 0.72, 0.34, 0.95)
}

var current_char_id: String = "kael_varyn"
var hunter_stars: int = 1
var gear_sort_index: int = 0
var runes_sort_index: int = 0
var _toast_label: Label = null
var _info_modal: PanelContainer = null
var _gear_detail_modal: PanelContainer = null
var _gear_detail_title: Label = null
var _gear_detail_summary: Label = null
var _gear_detail_stats: Label = null
var _gear_detail_comparison: Label = null
var _gear_detail_equip_button: Button = null
var _gear_detail_unequip_button: Button = null
var _selected_gear_uid: String = ""

func _ready() -> void:
	if btn_sub_characters:
		btn_sub_characters.text = "Characters"
		btn_sub_characters.focus_mode = Control.FOCUS_NONE
		btn_sub_characters.pressed.connect(func(): _switch_subtab(0))
	if btn_sub_gear:
		btn_sub_gear.text = "Gear"
		btn_sub_gear.focus_mode = Control.FOCUS_NONE
		btn_sub_gear.pressed.connect(func(): _switch_subtab(1))
	if btn_sub_runes:
		btn_sub_runes.text = "Runes"
		btn_sub_runes.focus_mode = Control.FOCUS_NONE
		btn_sub_runes.pressed.connect(func(): _switch_subtab(2))
		
	var btn_blacksmith := $ContentContainer/ViewGear/MiddleBar/BlacksmithBtn as Button
	if btn_blacksmith:
		_apply_pill_texture_style(btn_blacksmith, "res://assets/art/ui_gear/pill_steel_blank.png")
		btn_blacksmith.focus_mode = Control.FOCUS_NONE
		btn_blacksmith.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			show_toast("Blacksmith: Equipment Forge ready!")
			blacksmith_requested.emit()
		)
		
	# Keep unfinished cosmetic/workshop actions out of the live navigation until they have real gameplay effects.
	var btn_workshop := $ContentContainer/ViewRunes/MiddleBar/WorkshopBtn as Button
	if btn_workshop:
		btn_workshop.visible = false
	var btn_rune_sort := $ContentContainer/ViewRunes/MiddleBar.get_node_or_null("SortBtn") as Button
	if btn_rune_sort:
		btn_rune_sort.visible = false

	var btn_outfit := $ContentContainer/ViewCharacters/TopHalf/PedestalContainer.get_node_or_null("OutfitBtn") as Button
	if btn_outfit:
		btn_outfit.visible = false
	var btn_sacred := $ContentContainer/ViewCharacters/TopHalf/PedestalContainer.get_node_or_null("SacredHallBtn") as Button
	if btn_sacred:
		btn_sacred.visible = false

	# Stat Pill Styling & Info Button
	var stat_pill := $ContentContainer/ViewGear/TopHalf/StatPill as PanelContainer
	if stat_pill:
		var sp_style := StyleBoxFlat.new()
		sp_style.bg_color = Color(0.08, 0.09, 0.13, 0.95)
		sp_style.border_color = Color(0.76, 0.58, 0.25, 0.92)
		sp_style.set_border_width_all(2)
		sp_style.set_corner_radius_all(14)
		stat_pill.add_theme_stylebox_override("panel", sp_style)
	var btn_info := $ContentContainer/ViewGear/TopHalf/StatPill/HBox.get_node_or_null("InfoBtn") as Button
	if btn_info:
		var info_sb := StyleBoxFlat.new()
		info_sb.bg_color = Color(0.14, 0.17, 0.24, 0.95)
		info_sb.border_color = Color(0.65, 0.55, 0.3, 0.85)
		info_sb.set_border_width_all(1)
		info_sb.set_corner_radius_all(6)
		btn_info.add_theme_stylebox_override("normal", info_sb)
		btn_info.add_theme_stylebox_override("hover", info_sb)
		btn_info.add_theme_stylebox_override("pressed", info_sb)
		btn_info.focus_mode = Control.FOCUS_NONE
		btn_info.pressed.connect(_toggle_combat_power_modal)

	# Sort Buttons on Gear and Runes subtabs
	var btn_gear_sort := $ContentContainer/ViewGear/MiddleBar.get_node_or_null("SortBtn") as Button
	if btn_gear_sort:
		_apply_pill_texture_style(btn_gear_sort, "res://assets/art/ui_gear/pill_steel_blank.png")
		btn_gear_sort.focus_mode = Control.FOCUS_NONE
		var sort_names := ["▼ By Quality", "▼ By Upgrade", "▼ By Slot"]
		btn_gear_sort.text = sort_names[gear_sort_index]
		btn_gear_sort.pressed.connect(func():
			gear_sort_index = (gear_sort_index + 1) % sort_names.size()
			btn_gear_sort.text = sort_names[gear_sort_index]
			if AudioManager: AudioManager.play_sfx("ui_click")
			_refresh_gear_inventory_grid()
			show_toast("Gear sorted: %s" % sort_names[gear_sort_index])
		)

		
	_setup_character_roster_wiring()
	_setup_gear_slots_wiring()
	_setup_runes_dock_wiring()
	_setup_toast_label()
	_setup_info_modal()
	_setup_gear_detail_modal()
	
	if SaveManager:
		if not SaveManager.active_character_id.is_empty():
			current_char_id = SaveManager.active_character_id
		hunter_stars = int(SaveManager.character_stars.get("shadow_hunter", 1))
	_refresh_hunter_star_up_button()
	refresh_loadout()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	_switch_subtab(active_subtab)

func _setup_runes_dock_wiring() -> void:
	# Keep static placeholder rune tiles hidden; show live circle inspector & run supplies summary.
	var rune_inventory := $ContentContainer/ViewRunes/BottomInventory as Control
	if rune_inventory:
		rune_inventory.visible = false
	_setup_runes_info_panel()

var _runes_info_panel: PanelContainer = null
var _runes_info_label: Label = null

func _setup_runes_info_panel() -> void:
	var view_runes_node := get_node_or_null("ContentContainer/ViewRunes") as Control
	if not view_runes_node or view_runes_node.get_node_or_null("RunesInfoPanel"):
		return
	_runes_info_panel = PanelContainer.new()
	_runes_info_panel.name = "RunesInfoPanel"
	_runes_info_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_runes_info_panel.offset_left = 14.0
	_runes_info_panel.offset_right = -14.0
	_runes_info_panel.offset_bottom = -8.0
	_runes_info_panel.offset_top = -156.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.075, 0.125, 0.95)
	sb.border_color = Color(0.35, 0.62, 0.92, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(14.0)
	_runes_info_panel.add_theme_stylebox_override("panel", sb)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_runes_info_panel.add_child(vb)

	var hdr := Label.new()
	hdr.text = "✦ SUMMONING CIRCLE & NEXT-RUN SUPPLIES"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 14)
	hdr.add_theme_color_override("font_color", Color(0.45, 0.88, 1.0, 1.0))
	vb.add_child(hdr)

	_runes_info_label = Label.new()
	_runes_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_runes_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_runes_info_label.add_theme_font_size_override("font_size", 13)
	_runes_info_label.add_theme_color_override("font_color", Color(0.86, 0.9, 0.96, 1.0))
	vb.add_child(_runes_info_label)

	view_runes_node.add_child(_runes_info_panel)

	var circle := get_node_or_null("ContentContainer/ViewRunes/TopHalf/SummoningCircle")
	if circle:
		if circle.has_signal("socket_clicked"):
			circle.socket_clicked.connect(_on_circle_socket_clicked)
		if circle.has_signal("rune_moved"):
			circle.rune_moved.connect(func(_s1, _s2): _refresh_runes_info(-1))
	_refresh_runes_info(-1)

func _on_circle_socket_clicked(socket_id: int) -> void:
	_refresh_runes_info(socket_id)

func _refresh_runes_info(socket_id: int = -1) -> void:
	if not _runes_info_label:
		return
	var circle := get_node_or_null("ContentContainer/ViewRunes/TopHalf/SummoningCircle")
	var lines: PackedStringArray = []
	if circle and socket_id >= 0:
		var slot_type := "Outer Rune Hex"
		if socket_id >= 8 and socket_id < 10:
			slot_type = "Inner Spirit Vessel"
		elif socket_id == 10 or socket_id == 11:
			var expand_lvl := int(SaveManager.permanent_upgrades.get("altar_expand", 0)) if SaveManager else 0
			slot_type = "Abyssal Core" if expand_lvl >= 1 else "Sealed Core Diamond (Sanctuary Altar Expand)"
		elif socket_id == 12:
			slot_type = "Prime Apex Core"
		var sock_item: ItemInstance = circle.socket_items.get(socket_id, null) if "socket_items" in circle else null
		if sock_item and sock_item.data:
			lines.append("%s #%d — %s (T%d): %s" % [slot_type, socket_id + 1, sock_item.data.name, sock_item.data.tier, sock_item.data.description])
		elif (socket_id == 10 or socket_id == 11) and circle.has_method("_is_socket_locked") and circle._is_socket_locked(socket_id):
			lines.append("%s #%d — Locked until Sanctuary Altar Expansion Tier 1." % [slot_type, socket_id + 1])
		else:
			lines.append("%s #%d — Empty socket. Tap another socket to swap preview placements." % [slot_type, socket_id + 1])
	else:
		lines.append("Tap any socket to inspect or drag runes to preview adjacencies. Adjacent Fire Rune + Wolf Core activates Hellhound Evolution.")

	if SaveManager:
		var runes_q := SaveManager.get_shop_item_quantity("fire_rune")
		var wolf_q := SaveManager.get_shop_item_quantity("wolf_core")
		var pot_q := SaveManager.get_shop_item_quantity("healing_elixir")
		lines.append("Next-Run Stash: 🔥 Fire Runes: %d   •   🐺 Wolf Cores: %d   •   🧪 Bonus Elixirs: %d" % [runes_q, wolf_q, pot_q])
	_runes_info_label.text = "\n".join(lines)

func _apply_pill_texture_style(btn: Button, tex_path: String) -> void:
	var tex := TextureLoader.get_texture(tex_path)
	if not tex or not btn:
		return
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 20.0
	sb.texture_margin_right = 20.0
	sb.texture_margin_top = 10.0
	sb.texture_margin_bottom = 10.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)

func _get_gear_card_texture(item: ItemInstance) -> Texture2D:
	if item and item.data:
		var mapped_path: String = str(GEAR_ART_TEXTURES.get(item.data.id, ""))
		if not mapped_path.is_empty():
			var tex := TextureLoader.get_texture(mapped_path)
			if tex:
				return tex
		var fallback_path: String = str(SLOT_FALLBACK_ART.get(item.data.equipment_slot, ""))
		if not fallback_path.is_empty():
			var slot_tex := TextureLoader.get_texture(fallback_path)
			if slot_tex:
				return slot_tex
		return item.data.get_icon_texture()
	return TextureLoader.get_texture("res://assets/art/ui_gear/slot_empty_rune.png")

func refresh_loadout() -> void:
	if not SaveManager:
		return

	var slots := {
		"weapon": $ContentContainer/ViewGear/TopHalf/LeftSlots/SlotWeapon,
		"amulet": $ContentContainer/ViewGear/TopHalf/LeftSlots/SlotAmulet,
		"ring": $ContentContainer/ViewGear/TopHalf/LeftSlots/SlotRing,
		"helmet": $ContentContainer/ViewGear/TopHalf/RightSlots/SlotHelmet,
		"armor": $ContentContainer/ViewGear/TopHalf/RightSlots/SlotArmor,
		"boots": $ContentContainer/ViewGear/TopHalf/RightSlots/SlotBoots
	}
	for slot_name in slots:
		var slot: PanelContainer = slots[slot_name] as PanelContainer
		if not slot:
			continue
		var item: ItemInstance = SaveManager.get_equipped_gear(slot_name)
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.08, 0.09, 0.14, 0.96)
		slot_style.border_color = SLOT_ACCENT_COLORS.get(slot_name, Color(0.75, 0.62, 0.3, 0.9)) if item else Color(0.28, 0.32, 0.42, 0.7)
		slot_style.set_border_width_all(2)
		slot_style.set_corner_radius_all(8)
		slot.add_theme_stylebox_override("panel", slot_style)

		var vbox := slot.get_node_or_null("VBox") as VBoxContainer
		var icon_lbl := slot.get_node_or_null("VBox/Icon") as Label
		var level_lbl := slot.get_node_or_null("VBox/Level") as Label
		var art_rect := slot.get_node_or_null("VBox/ArtIcon") as TextureRect
		if vbox and not art_rect:
			art_rect = TextureRect.new()
			art_rect.name = "ArtIcon"
			art_rect.custom_minimum_size = Vector2(64, 64)
			art_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vbox.add_child(art_rect)
			vbox.move_child(art_rect, 0)

		if art_rect:
			art_rect.custom_minimum_size = Vector2(38, 38)
			art_rect.texture = _get_gear_card_texture(item) if (item and item.data) else TextureLoader.get_texture("res://assets/art/ui_gear/slot_empty_rune.png")
		if icon_lbl:
			icon_lbl.visible = false
		if level_lbl:
			level_lbl.clip_text = true
			level_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			if item and item.data:
				level_lbl.text = "%s\n+%d" % [item.data.name, item.upgrade_level]
				level_lbl.add_theme_font_size_override("font_size", 10)
				level_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.48, 1.0) if slot_name != "ring" else Color(0.55, 0.86, 1.0, 1.0))
			else:
				level_lbl.text = "%s\nEmpty" % slot_name.capitalize()
				level_lbl.add_theme_font_size_override("font_size", 10)
				level_lbl.add_theme_color_override("font_color", Color(0.55, 0.6, 0.7, 0.85))
				
	_update_character_ui()
	_refresh_gear_inventory_grid()
	if gear_pedestal:
		gear_pedestal.set_character(current_char_id)

func _refresh_gear_inventory_grid() -> void:
	var gear_grid := $ContentContainer/ViewGear/BottomInventory/Grid as GridContainer
	if not gear_grid or not SaveManager:
		return
	for child in gear_grid.get_children():
		gear_grid.remove_child(child)
		child.queue_free()

	var empty_rune_tex := TextureLoader.get_texture("res://assets/art/ui_gear/slot_empty_rune.png")
	var ribbon_eq_tex := TextureLoader.get_texture("res://assets/art/ui_gear/ribbon_equipped.png")
	var items: Array[ItemInstance] = _get_sorted_gear_items(SaveManager.get_gear_items(), gear_sort_index)
	for item in items:
		if not item or not item.data:
			continue
		var slot_name := item.data.equipment_slot
		var equipped := str(SaveManager.equipped_gear.get(slot_name, "")) == item.uid
		var is_selected := (item.uid == _selected_gear_uid)

		var button := Button.new()
		button.custom_minimum_size = Vector2(124, 118)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.text = ""

		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.08, 0.09, 0.13, 0.96)
		if is_selected:
			style.border_color = Color(0.28, 0.88, 1.0, 1.0)
		elif equipped:
			style.border_color = Color(0.92, 0.74, 0.28, 0.96)
		else:
			style.border_color = Color(0.32, 0.38, 0.5, 0.8)
		style.set_border_width_all(2)
		style.set_corner_radius_all(6)
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("hover", style)
		button.add_theme_stylebox_override("pressed", style)
		button.add_theme_stylebox_override("focus", style)

		var art := TextureRect.new()
		art.texture = _get_gear_card_texture(item)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.offset_left = 8.0
		art.offset_top = 6.0
		art.offset_right = -8.0
		art.offset_bottom = -26.0
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(art)

		if equipped:
			var eq_badge := Label.new()
			eq_badge.text = "EQ"
			eq_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			eq_badge.offset_left = 4.0
			eq_badge.offset_top = 4.0
			eq_badge.offset_right = 34.0
			eq_badge.offset_bottom = 22.0
			eq_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			eq_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			eq_badge.add_theme_font_size_override("font_size", 10)
			eq_badge.add_theme_color_override("font_color", Color(0.12, 0.08, 0.02, 1.0))
			var eq_sb := StyleBoxFlat.new()
			eq_sb.bg_color = Color(0.95, 0.78, 0.25, 0.96)
			eq_sb.set_corner_radius_all(5)
			eq_badge.add_theme_stylebox_override("normal", eq_sb)
			eq_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(eq_badge)

		var footer_bg := ColorRect.new()
		footer_bg.color = Color(0.03, 0.04, 0.07, 0.84)
		footer_bg.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		footer_bg.offset_top = -24.0
		footer_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(footer_bg)

		var footer_lbl := Label.new()
		footer_lbl.text = "%s +%d" % [item.data.name, item.upgrade_level]
		footer_lbl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		footer_lbl.offset_left = 4.0
		footer_lbl.offset_right = -4.0
		footer_lbl.offset_top = -23.0
		footer_lbl.offset_bottom = -2.0
		footer_lbl.clip_text = true
		footer_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		footer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		footer_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		footer_lbl.add_theme_font_size_override("font_size", 10)
		footer_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35, 1.0) if equipped else Color(0.9, 0.92, 0.96, 1.0))
		footer_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(footer_lbl)

		var item_uid := item.uid
		button.pressed.connect(func():
			_show_gear_details(item_uid)
		)
		gear_grid.add_child(button)

	# Fill remaining slots up to at least 20 (4 full rows of 5) with carved stone rune empty slots
	@warning_ignore("integer_division")
	var total_slots := maxi(20, ((items.size() + 4) / 5) * 5)
	for i in range(items.size(), total_slots):
		var empty_panel := PanelContainer.new()
		empty_panel.custom_minimum_size = Vector2(124, 118)
		empty_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var empty_style := StyleBoxFlat.new()
		empty_style.bg_color = Color(0.06, 0.07, 0.1, 0.85)
		empty_style.border_color = Color(0.2, 0.22, 0.28, 0.65)
		empty_style.set_border_width_all(1)
		empty_style.set_corner_radius_all(6)
		empty_panel.add_theme_stylebox_override("panel", empty_style)
		if empty_rune_tex:
			var empty_tex := TextureRect.new()
			empty_tex.texture = empty_rune_tex
			empty_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			empty_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			empty_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
			empty_panel.add_child(empty_tex)
		gear_grid.add_child(empty_panel)


func _get_sorted_gear_items(items: Array[ItemInstance], sort_index: int) -> Array[ItemInstance]:
	var sorted_items: Array[ItemInstance] = []
	for item in items:
		if item and item.data:
			sorted_items.append(item)

	var rarity_order := {
		"common": 0,
		"uncommon": 1,
		"rare": 2,
		"epic": 3,
		"legendary": 4,
		"mythic": 5
	}
	var slot_order: Array[String] = SaveManager.EQUIPMENT_SLOTS if SaveManager else [
		"weapon", "helmet", "armor", "boots", "amulet", "ring"
	]
	sorted_items.sort_custom(func(a: ItemInstance, b: ItemInstance) -> bool:
		match sort_index:
			1:
				if a.upgrade_level != b.upgrade_level:
					return a.upgrade_level > b.upgrade_level
				if a.data.tier != b.data.tier:
					return a.data.tier > b.data.tier
			2:
				var a_slot := slot_order.find(a.data.equipment_slot)
				var b_slot := slot_order.find(b.data.equipment_slot)
				if a_slot != b_slot:
					return a_slot < b_slot
				return a.data.name.nocasecmp_to(b.data.name) < 0
			_:
				if a.data.tier != b.data.tier:
					return a.data.tier > b.data.tier
				var a_rarity: int = rarity_order.get(a.rarity.to_lower(), 0)
				var b_rarity: int = rarity_order.get(b.rarity.to_lower(), 0)
				if a_rarity != b_rarity:
					return a_rarity > b_rarity
		return a.data.name.nocasecmp_to(b.data.name) < 0
	)
	return sorted_items

var _gear_detail_upgrade_button: Button = null

func _setup_gear_detail_modal() -> void:
	_gear_detail_modal = PanelContainer.new()
	_gear_detail_modal.name = "GearDetailModal"
	_gear_detail_modal.anchor_left = 0.5
	_gear_detail_modal.anchor_top = 0.5
	_gear_detail_modal.anchor_right = 0.5
	_gear_detail_modal.anchor_bottom = 0.5
	_gear_detail_modal.offset_left = -250.0
	_gear_detail_modal.offset_top = -230.0
	_gear_detail_modal.offset_right = 250.0
	_gear_detail_modal.offset_bottom = 230.0
	_gear_detail_modal.custom_minimum_size = Vector2(500, 440)
	_gear_detail_modal.z_index = 70

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.045, 0.055, 0.09, 0.98)
	panel_style.border_color = Color(0.86, 0.69, 0.28, 1.0)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(14)
	panel_style.set_content_margin_all(20.0)
	panel_style.shadow_color = Color(0, 0, 0, 0.8)
	panel_style.shadow_size = 18
	_gear_detail_modal.add_theme_stylebox_override("panel", panel_style)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	_gear_detail_modal.add_child(content)

	_gear_detail_title = Label.new()
	_gear_detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gear_detail_title.add_theme_font_size_override("font_size", 22)
	_gear_detail_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.38, 1.0))
	content.add_child(_gear_detail_title)

	_gear_detail_summary = Label.new()
	_gear_detail_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_gear_detail_summary.add_theme_font_size_override("font_size", 14)
	_gear_detail_summary.add_theme_color_override("font_color", Color(0.82, 0.85, 0.94, 1.0))
	content.add_child(_gear_detail_summary)

	_gear_detail_stats = Label.new()
	_gear_detail_stats.add_theme_font_size_override("font_size", 15)
	_gear_detail_stats.add_theme_color_override("font_color", Color(0.75, 0.92, 1.0, 1.0))
	content.add_child(_gear_detail_stats)

	_gear_detail_comparison = Label.new()
	_gear_detail_comparison.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_gear_detail_comparison.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gear_detail_comparison.add_theme_font_size_override("font_size", 14)
	_gear_detail_comparison.add_theme_color_override("font_color", Color(0.78, 0.86, 0.78, 1.0))
	content.add_child(_gear_detail_comparison)

	var actions := HFlowContainer.new()
	actions.alignment = FlowContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 8)
	content.add_child(actions)

	_gear_detail_equip_button = Button.new()
	_gear_detail_equip_button.text = "EQUIP"
	_gear_detail_equip_button.custom_minimum_size = Vector2(118, 44)
	_gear_detail_equip_button.pressed.connect(_on_gear_detail_equip_pressed)
	actions.add_child(_gear_detail_equip_button)

	_gear_detail_unequip_button = Button.new()
	_gear_detail_unequip_button.text = "UNEQUIP"
	_gear_detail_unequip_button.custom_minimum_size = Vector2(118, 44)
	_gear_detail_unequip_button.pressed.connect(_on_gear_detail_unequip_pressed)
	actions.add_child(_gear_detail_unequip_button)

	_gear_detail_upgrade_button = Button.new()
	_gear_detail_upgrade_button.text = "UPGRADE"
	_gear_detail_upgrade_button.custom_minimum_size = Vector2(138, 44)
	_gear_detail_upgrade_button.pressed.connect(_on_gear_detail_upgrade_pressed)
	actions.add_child(_gear_detail_upgrade_button)

	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size = Vector2(96, 44)
	close_button.pressed.connect(func(): _gear_detail_modal.visible = false)
	actions.add_child(close_button)

	for modal_btn in [_gear_detail_equip_button, _gear_detail_unequip_button, _gear_detail_upgrade_button, close_button]:
		modal_btn.focus_mode = Control.FOCUS_NONE
		var m_sb := StyleBoxFlat.new()
		m_sb.bg_color = Color(0.14, 0.17, 0.28, 0.96)
		m_sb.border_color = Color(0.76, 0.62, 0.28, 0.9)
		m_sb.set_border_width_all(1)
		m_sb.set_corner_radius_all(8)
		modal_btn.add_theme_stylebox_override("normal", m_sb)
		modal_btn.add_theme_stylebox_override("hover", m_sb)
		modal_btn.add_theme_stylebox_override("pressed", m_sb)

	_gear_detail_modal.visible = false
	add_child(_gear_detail_modal)

func _show_gear_details(uid: String) -> bool:
	if not SaveManager or not _gear_detail_modal:
		return false
	var item: ItemInstance = SaveManager.get_gear_item(uid)
	if not item or not item.data:
		return false

	_selected_gear_uid = uid
	var slot_name := item.data.equipment_slot
	var equipped: ItemInstance = SaveManager.get_equipped_gear(slot_name)
	var is_equipped := equipped != null and equipped.uid == item.uid
	_gear_detail_title.text = item.data.name
	_gear_detail_summary.text = "%s  •  %s  •  Tier %d  •  Upgrade +%d\n%s" % [
		slot_name.capitalize(), item.rarity.capitalize(), item.data.tier, item.upgrade_level, item.data.description
	]
	var stats := _get_gear_item_stats(item)
	_gear_detail_stats.text = "ATK  +%s     HP  +%s\nCRIT  +%.1f%%     MOVE SPD  +%s\nATK SPD  +%.1f%%" % [
		_format_gear_stat(stats["bonus_atk"]),
		_format_gear_stat(stats["bonus_hp"]),
		stats["bonus_crit"] * 100.0,
		_format_gear_stat(stats["bonus_speed"]),
		stats["bonus_atk_speed"] * 100.0
	]
	_gear_detail_comparison.text = _build_gear_comparison_text(item, equipped)
	_gear_detail_equip_button.text = "EQUIPPED" if is_equipped else "EQUIP"
	_gear_detail_equip_button.disabled = is_equipped
	_gear_detail_unequip_button.visible = is_equipped
	if _gear_detail_upgrade_button:
		_gear_detail_upgrade_button.visible = is_equipped
		if is_equipped:
			var upg_cost := SaveManager.get_gear_upgrade_cost(slot_name)
			_gear_detail_upgrade_button.text = "FORGE +1 (🪙%d)" % upg_cost
			_gear_detail_upgrade_button.disabled = SaveManager.profile_gold < upg_cost
	_gear_detail_modal.visible = true
	_refresh_gear_inventory_grid()
	return true

func _on_gear_detail_upgrade_pressed() -> void:
	if not SaveManager or _selected_gear_uid.is_empty():
		return
	var item: ItemInstance = SaveManager.get_gear_item(_selected_gear_uid)
	if not item or not item.data:
		return
	if SaveManager.upgrade_equipped_gear(item.data.equipment_slot):
		refresh_loadout()
		_show_gear_details(item.uid)
		show_toast("Forged %s to +%d!" % [item.data.name, item.upgrade_level + 1])
	else:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Not enough Gold to forge.")

func _get_gear_item_stats(item: ItemInstance) -> Dictionary:
	if not item or not item.data:
		return {}
	var level := maxi(0, item.upgrade_level)
	return {
		"bonus_atk": item.data.bonus_atk + level,
		"bonus_hp": item.data.bonus_hp + (level * 5.0),
		"bonus_crit": item.data.bonus_crit + (level * 0.001),
		"bonus_speed": item.data.bonus_speed + level,
		"bonus_atk_speed": item.data.bonus_atk_speed + (level * 0.005)
	}

func _build_gear_comparison_text(item: ItemInstance, equipped: ItemInstance) -> String:
	if not equipped or not equipped.data:
		return "Comparison: This slot is empty. Equipping this item will add its full bonuses."
	if equipped.uid == item.uid:
		return "Currently equipped in this slot."
	var candidate_stats := _get_gear_item_stats(item)
	var current_stats := _get_gear_item_stats(equipped)
	return "Compared with %s:\nATK %s  •  HP %s\nCRIT %s  •  MOVE SPD %s  •  ATK SPD %s" % [
		equipped.data.name,
		_format_gear_delta(candidate_stats["bonus_atk"] - current_stats["bonus_atk"], false),
		_format_gear_delta(candidate_stats["bonus_hp"] - current_stats["bonus_hp"], false),
		_format_gear_delta(candidate_stats["bonus_crit"] - current_stats["bonus_crit"], true),
		_format_gear_delta(candidate_stats["bonus_speed"] - current_stats["bonus_speed"], false),
		_format_gear_delta(candidate_stats["bonus_atk_speed"] - current_stats["bonus_atk_speed"], true)
	]

func _format_gear_set_bonus(bonus: Dictionary) -> String:
	var labels: Array[String] = []
	var names := {"bonus_atk": "ATK", "bonus_hp": "HP", "bonus_crit": "CRIT", "bonus_speed": "MOVE SPD", "bonus_atk_speed": "ATK SPD"}
	for stat_name in bonus:
		var value := float(bonus[stat_name])
		var percent: bool = stat_name in ["bonus_crit", "bonus_atk_speed"]
		var display_value := value * 100.0 if percent else value
		labels.append("%s +%s%s" % [names.get(stat_name, stat_name), _format_gear_stat(display_value), "%" if percent else ""])
	return ", ".join(labels)

func _format_gear_stat(value: float) -> String:
	return "%d" % roundi(value) if is_equal_approx(value, roundf(value)) else "%.2f" % value

func _format_gear_delta(value: float, as_percent: bool) -> String:
	var display_value := value * 100.0 if as_percent else value
	var prefix_sign := "+" if display_value >= 0.0 else ""
	return "%s%.1f%s" % [prefix_sign, display_value, "%" if as_percent else ""]

func _on_gear_detail_equip_pressed() -> void:
	if not SaveManager or _selected_gear_uid.is_empty():
		return
	var uid := _selected_gear_uid
	if SaveManager.equip_gear_item(uid):
		if AudioManager: AudioManager.play_sfx("item_place")
		refresh_loadout()
		_show_gear_details(uid)
		show_toast("Equipment updated")
	else:
		show_toast("This item cannot be equipped")

func _on_gear_detail_unequip_pressed() -> void:
	if not SaveManager or _selected_gear_uid.is_empty():
		return
	var item: ItemInstance = SaveManager.get_gear_item(_selected_gear_uid)
	if item and SaveManager.unequip_gear_slot(item.data.equipment_slot):
		if AudioManager: AudioManager.play_sfx("item_place")
		refresh_loadout()
		_show_gear_details(item.uid)
		show_toast("Equipment removed")


func _setup_toast_label() -> void:
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(320, 44)
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_label.offset_left = -200.0
	_toast_label.offset_right = 200.0
	_toast_label.offset_top = -64.0
	_toast_label.offset_bottom = -18.0
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_font_size_override("font_size", 15)
	_toast_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45, 1.0))
	_toast_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.14, 0.94)
	sb.border_color = Color(0.85, 0.72, 0.25, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	_toast_label.add_theme_stylebox_override("normal", sb)
	_toast_label.visible = false
	_toast_label.z_index = 50
	add_child(_toast_label)

func _apply_responsive_layout() -> void:
	var avail := size
	if avail.x <= 0.0 or avail.y <= 0.0:
		avail = get_viewport_rect().size
	if avail.x <= 0.0 or avail.y <= 0.0:
		avail = Vector2(692.0, 978.0)
	var avail_w := avail.x
	var avail_h := maxf(420.0, avail.y - 52.0)

	# Sub-tabs header responsiveness
	var subtab_hbox := get_node_or_null("SubTabHeader/HBox") as HBoxContainer
	if subtab_hbox:
		var compact_tabs := avail_w < 540.0
		subtab_hbox.add_theme_constant_override("separation", 8 if compact_tabs else 20)
		for btn in [btn_sub_characters, btn_sub_gear, btn_sub_runes]:
			if btn:
				btn.custom_minimum_size.x = 92.0 if compact_tabs else 116.0
				btn.add_theme_font_size_override("font_size", 16 if compact_tabs else 19)

	# Characters view responsiveness
	var char_top := get_node_or_null("ContentContainer/ViewCharacters/TopHalf") as Control
	var char_bottom := get_node_or_null("ContentContainer/ViewCharacters/BottomRoster") as Control
	var char_top_h := clampf(avail_h * 0.47, 250.0, 440.0)
	if char_top:
		char_top.custom_minimum_size.y = char_top_h
		char_top.offset_top = 4.0
		char_top.offset_bottom = 4.0 + char_top_h
	var skill_card := get_node_or_null("ContentContainer/ViewCharacters/TopHalf/SkillCardContainer") as Control
	if skill_card:
		skill_card.custom_minimum_size = Vector2(clampf(avail_w * 0.37, 190.0, 290.0), clampf(char_top_h - 32.0, 210.0, 340.0))
	if char_bottom:
		char_bottom.offset_top = char_top_h + 10.0
	var skill_scroll := get_node_or_null("ContentContainer/ViewCharacters/TopHalf/SkillCardContainer/VBox/Scroll")
	if skill_scroll:
		SafeAreaHelper.enable_touch_scroll_passthrough(skill_scroll)
	var roster_grid := get_node_or_null("ContentContainer/ViewCharacters/BottomRoster/Grid") as HBoxContainer
	if roster_grid:
		var card_h := clampf(avail_h - char_top_h - 20.0, 180.0, 280.0)
		roster_grid.add_theme_constant_override("separation", 6 if avail_w < 580.0 else 8)
		for card in roster_grid.get_children():
			if card is Control:
				card.custom_minimum_size = Vector2(0, card_h)
				card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# Gear view responsiveness
	var gear_top := get_node_or_null("ContentContainer/ViewGear/TopHalf") as Control
	var gear_mid := get_node_or_null("ContentContainer/ViewGear/MiddleBar") as Control
	var gear_bot := get_node_or_null("ContentContainer/ViewGear/BottomInventory") as Control
	var gear_top_h := clampf(avail_h * 0.41, 256.0, 368.0)
	if gear_top:
		gear_top.custom_minimum_size.y = gear_top_h
		gear_top.offset_top = 4.0
		gear_top.offset_bottom = 4.0 + gear_top_h
	var slot_sz := clampf(gear_top_h * 0.255, 74.0, 106.0)
	for side_path in ["ContentContainer/ViewGear/TopHalf/LeftSlots", "ContentContainer/ViewGear/TopHalf/RightSlots"]:
		var side_col := get_node_or_null(side_path) as VBoxContainer
		if side_col:
			if side_path.ends_with("LeftSlots"):
				side_col.offset_left = 10.0
				side_col.offset_right = 10.0 + slot_sz
			else:
				side_col.offset_left = -(10.0 + slot_sz)
				side_col.offset_right = -10.0
			for slot_node in side_col.get_children():
				if slot_node is Control:
					slot_node.custom_minimum_size = Vector2(slot_sz, slot_sz)
	var stat_pill := get_node_or_null("ContentContainer/ViewGear/TopHalf/StatPill") as Control
	if stat_pill:
		var pill_w := clampf(avail_w - (slot_sz * 2.0 + 36.0), 250.0, 420.0)
		stat_pill.custom_minimum_size = Vector2(pill_w, 42.0)
		stat_pill.offset_left = -pill_w * 0.5
		stat_pill.offset_right = pill_w * 0.5
	if gear_mid:
		gear_mid.offset_top = gear_top_h + 8.0
		gear_mid.offset_bottom = gear_top_h + 54.0
	if gear_bot:
		gear_bot.offset_top = gear_top_h + 60.0
	var gear_grid := get_node_or_null("ContentContainer/ViewGear/BottomInventory/Grid") as GridContainer
	if gear_grid:
		gear_grid.columns = 3 if avail_w < 460.0 else (4 if avail_w < 580.0 else (6 if avail_w >= 820.0 else 5))

	# Runes view responsiveness
	var runes_top := get_node_or_null("ContentContainer/ViewRunes/TopHalf") as Control
	if runes_top:
		var info_h := 156.0 if avail_h >= 600.0 else 124.0
		var runes_h := maxf(260.0, avail_h - info_h - 16.0)
		runes_top.custom_minimum_size.y = runes_h
		runes_top.offset_top = 4.0
		runes_top.offset_bottom = 4.0 + runes_h
		if _runes_info_panel:
			_runes_info_panel.offset_top = -info_h
			_runes_info_panel.offset_bottom = -8.0
	var gear_inv := get_node_or_null("ContentContainer/ViewGear/BottomInventory")
	if gear_inv:
		SafeAreaHelper.enable_touch_scroll_passthrough(gear_inv)

	# Modals & Toast responsiveness
	var modal_w := minf(500.0, avail_w - 28.0)
	var info_h := minf(430.0, avail_h)
	if _info_modal:
		_info_modal.custom_minimum_size = Vector2(modal_w, info_h)
		_info_modal.offset_left = -modal_w * 0.5
		_info_modal.offset_right = modal_w * 0.5
		_info_modal.offset_top = -info_h * 0.5
		_info_modal.offset_bottom = info_h * 0.5
	var detail_h := minf(460.0, avail_h)
	if _gear_detail_modal:
		_gear_detail_modal.custom_minimum_size = Vector2(modal_w, detail_h)
		_gear_detail_modal.offset_left = -modal_w * 0.5
		_gear_detail_modal.offset_right = modal_w * 0.5
		_gear_detail_modal.offset_top = -detail_h * 0.5
		_gear_detail_modal.offset_bottom = detail_h * 0.5
	if _toast_label:
		var half_w := clampf((avail_w - 40.0) * 0.5, 130.0, 210.0)
		_toast_label.offset_left = -half_w
		_toast_label.offset_right = half_w

func _setup_info_modal() -> void:
	_info_modal = PanelContainer.new()
	_info_modal.anchors_preset = PRESET_CENTER
	_info_modal.custom_minimum_size = Vector2(500, 430)
	_info_modal.anchor_left = 0.5
	_info_modal.anchor_top = 0.5
	_info_modal.anchor_right = 0.5
	_info_modal.anchor_bottom = 0.5
	_info_modal.offset_left = -250.0
	_info_modal.offset_top = -215.0
	_info_modal.offset_right = 250.0
	_info_modal.offset_bottom = 215.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.12, 0.98)
	sb.border_color = Color(0.9, 0.75, 0.3, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(20.0)
	sb.shadow_color = Color(0, 0, 0, 0.8)
	sb.shadow_size = 18
	_info_modal.add_theme_stylebox_override("panel", sb)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_info_modal.add_child(vb)

	var title := Label.new()
	title.text = "⚔ COMBAT ATTRIBUTES BREAKDOWN ⚔"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4, 1.0))
	vb.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var desc := Label.new()
	desc.name = "StatDescLabel"
	desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95, 1.0))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(desc)

	var btn_close := Button.new()
	btn_close.text = "CLOSE"
	btn_close.custom_minimum_size = Vector2(130, 42)
	btn_close.size_flags_horizontal = SIZE_SHRINK_CENTER
	btn_close.focus_mode = Control.FOCUS_NONE
	var close_sb := StyleBoxFlat.new()
	close_sb.bg_color = Color(0.14, 0.17, 0.28, 0.96)
	close_sb.border_color = Color(0.76, 0.62, 0.28, 0.9)
	close_sb.set_border_width_all(1)
	close_sb.set_corner_radius_all(8)
	btn_close.add_theme_stylebox_override("normal", close_sb)
	btn_close.add_theme_stylebox_override("hover", close_sb)
	btn_close.add_theme_stylebox_override("pressed", close_sb)
	btn_close.pressed.connect(func():
		if AudioManager: AudioManager.play_sfx("ui_click")
		_info_modal.visible = false
	)
	vb.add_child(btn_close)

	_info_modal.visible = false
	_info_modal.z_index = 60
	add_child(_info_modal)

func _toggle_combat_power_modal() -> void:
	if not _info_modal:
		return
	if _info_modal.visible:
		_info_modal.visible = false
		return

	var breakdown: Dictionary = SaveManager.get_combat_power_breakdown() if SaveManager else {}
	var gear_stats: Dictionary = breakdown.get("gear_stats", {})
	var equipped_count := 0
	if SaveManager:
		for slot_name in SaveManager.EQUIPMENT_SLOTS:
			if SaveManager.get_equipped_gear(slot_name):
				equipped_count += 1
	var set_lines := PackedStringArray()
	for set_info in breakdown.get("active_gear_sets", []):
		var count: int = int(set_info.get("count", 0))
		var threshold: int = int(set_info.get("active_threshold", 0))
		var next_threshold: int = int(set_info.get("next_threshold", 0))
		var status := "ACTIVE %d-PIECE" % threshold if threshold > 0 else "INCOMPLETE"
		var progress := "%d/%d" % [count, int(set_info.get("required", 0))]
		if next_threshold > 0:
			progress += "  · next bonus at %d" % next_threshold
		set_lines.append("%s  %s  [%s]" % [str(set_info.get("name", "Gear Set")), progress, status])
		var bonus: Dictionary = set_info.get("bonus", {})
		if not bonus.is_empty():
			set_lines.append("  Active: %s" % _format_gear_set_bonus(bonus))
	var set_text := "\n".join(set_lines) if not set_lines.is_empty() else "No gear sets equipped."
	var desc_lbl := _info_modal.find_child("StatDescLabel", true, false) as Label
	if desc_lbl:
		desc_lbl.text = "TOTAL COMBAT POWER  %s\n\nPOWER SOURCES\nHunter level       %s\nEquipment (legacy)  %s\nEquipped gear       %s\nGear set bonuses    %s\nCharacter stars     %s\nTalent cards        %s\n\nTOTAL EQUIPPED BONUSES\nATK  +%s     HP  +%s\nCRIT  +%.1f%%     MOVE SPD  +%s\nATK SPD  +%.1f%%\n\nGEAR SET PROGRESS\n%s\n\nEquipment slots: %d/6\nRune resonance is calculated separately during runs." % [
			_format_num(int(breakdown.get("total", 0))),
			_format_num(int(breakdown.get("base", 0))),
			_format_num(int(breakdown.get("legacy_gear", 0))),
			_format_num(int(breakdown.get("equipped_gear", 0))),
			_format_num(int(breakdown.get("set_bonus", 0))),
			_format_num(int(breakdown.get("character", 0))),
			_format_num(int(breakdown.get("talents", 0))),
			_format_gear_stat(gear_stats.get("bonus_atk", 0.0)),
			_format_gear_stat(gear_stats.get("bonus_hp", 0.0)),
			float(gear_stats.get("bonus_crit", 0.0)) * 100.0,
			_format_gear_stat(gear_stats.get("bonus_speed", 0.0)),
			float(gear_stats.get("bonus_atk_speed", 0.0)) * 100.0,
			set_text,
			equipped_count
		]
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	_info_modal.visible = true

func show_toast(text: String) -> void:
	if not _toast_label: return
	_toast_label.text = text
	_toast_label.visible = true
	_toast_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(_toast_label, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): _toast_label.visible = false)

func _setup_character_roster_wiring() -> void:
	if btn_star_up_hunter:
		btn_star_up_hunter.pressed.connect(_on_star_up_hunter)
	if btn_select_reaper:
		btn_select_reaper.pressed.connect(func(): _on_roster_card_button_pressed("storm_reaper"))
	if btn_select_binder:
		btn_select_binder.pressed.connect(func(): _on_roster_card_button_pressed("soul_binder"))
	# Frost Valkyrie is a roster placeholder until its CharacterData and combat
	# implementation exist. Never offer a paid unlock for a non-playable hero.
	if btn_unlock_valkyrie:
		btn_unlock_valkyrie.text = "COMING SOON"
		btn_unlock_valkyrie.disabled = true
		btn_unlock_valkyrie.tooltip_text = "Frost Valkyrie is still in development."
	if ribbon_valkyrie:
		ribbon_valkyrie.text = "COMING SOON"
		ribbon_valkyrie.visible = true
	if SaveManager and SaveManager.has_signal("shades_changed"):
		SaveManager.shades_changed.connect(func(_s): _sync_roster_cards())
	_configure_live_character_stage()
	_sync_roster_cards()

func _on_roster_card_button_pressed(char_id: String) -> void:
	if not SaveManager or SaveManager.is_character_unlocked(char_id):
		_select_character(char_id)
		return
	var ch := CharacterDatabase.get_character(char_id)
	if not ch:
		return
	if SaveManager.unlock_character(char_id, ch.unlock_cost_shades):
		show_toast("✦ Unlocked %s!" % ch.name)
		_select_character(char_id)
	else:
		if AudioManager:
			AudioManager.play_sfx("ui_error")
		show_toast("Need %d Shades to unlock %s (have %d)" % [ch.unlock_cost_shades, ch.name, SaveManager.shades])

var _card_kael: PanelContainer = null
var _btn_select_kael: Button = null
var _ribbon_kael: Label = null

func _configure_live_character_stage() -> void:
	var master_tex := get_node_or_null("ContentContainer/ViewCharacters/MasterStageTex") as Control
	if master_tex:
		master_tex.visible = false
	var hero_stage_img := get_node_or_null("ContentContainer/ViewCharacters/TopHalf/PedestalContainer/HeroStageImg") as Control
	if hero_stage_img:
		hero_stage_img.visible = false
	if char_pedestal:
		char_pedestal.visible = true
		char_pedestal.set_character(current_char_id)
	if char_name_badge:
		char_name_badge.visible = true
		char_name_badge.add_theme_font_size_override("font_size", 22)
		char_name_badge.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55, 1.0))
	if star_rating_row:
		star_rating_row.visible = true

	var skill_card := get_node_or_null("ContentContainer/ViewCharacters/TopHalf/SkillCardContainer") as Control
	if skill_card:
		if not skill_card.get_node_or_null("SkillBg"):
			var skill_bg := Panel.new()
			skill_bg.name = "SkillBg"
			skill_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			skill_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var skill_sb := StyleBoxFlat.new()
			skill_sb.bg_color = Color(0.065, 0.08, 0.135, 0.94)
			skill_sb.border_color = Color(0.55, 0.45, 0.25, 0.85)
			skill_sb.set_border_width_all(2)
			skill_sb.set_corner_radius_all(12)
			skill_bg.add_theme_stylebox_override("panel", skill_sb)
			skill_card.add_child(skill_bg)
			skill_card.move_child(skill_bg, 0)
		var skill_vbox := skill_card.get_node_or_null("VBox") as VBoxContainer
		if skill_vbox:
			skill_vbox.visible = true
			skill_vbox.offset_left = 12.0
			skill_vbox.offset_top = 10.0
			skill_vbox.offset_right = -12.0
			skill_vbox.offset_bottom = -10.0
			skill_vbox.add_theme_constant_override("separation", 6)
			var hdr := skill_vbox.get_node_or_null("Header") as Label
			if hdr:
				hdr.add_theme_font_size_override("font_size", 16)
				hdr.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45, 1.0))
				hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			for sk in [skill_lbl_1, skill_lbl_2, skill_lbl_3, skill_lbl_4]:
				if sk:
					sk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					sk.add_theme_font_size_override("font_size", 13)

	var roster_grid := get_node_or_null("ContentContainer/ViewCharacters/BottomRoster/Grid") as HBoxContainer
	if not roster_grid:
		return

	if not _card_kael and not roster_grid.get_node_or_null("CardKael"):
		_card_kael = _build_kael_roster_card()
		roster_grid.add_child(_card_kael)
		roster_grid.move_child(_card_kael, 0)

	var card_specs := [
		{"node": "CardKael", "id": "kael_varyn", "name": "Kael Varyn", "portrait": "res://assets/art/characters/kael_varyn_portrait.png", "selectable": true},
		{"node": "CardHunter", "id": "shadow_hunter", "name": "Shadow Hunter", "portrait": "res://assets/art/characters/shadow_hunter_portrait.png", "selectable": true},
		{"node": "CardReaper", "id": "storm_reaper", "name": "Storm Reaper", "portrait": "res://assets/art/characters/storm_reaper_portrait.png", "selectable": true},
		{"node": "CardBinder", "id": "soul_binder", "name": "Soul Binder", "portrait": "res://assets/art/characters/soul_binder_portrait.png", "selectable": true},
		{"node": "CardValkyrie", "id": "frost_valkyrie", "name": "Frost Valkyrie", "portrait": "res://assets/art/ui/icon_padlock.png", "selectable": false}
	]
	for spec in card_specs:
		var card := roster_grid.get_node_or_null(str(spec["node"])) as Control
		if not card:
			continue
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if not (card is PanelContainer) and not card.get_node_or_null("CardBg"):
			var card_bg := Panel.new()
			card_bg.name = "CardBg"
			card_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(card_bg)
			card.move_child(card_bg, 0)
		var vbox := card.get_node_or_null("VBox") as VBoxContainer
		if vbox:
			vbox.modulate = Color.WHITE
			if not (card is PanelContainer):
				vbox.offset_left = 6.0
				vbox.offset_top = 6.0
				vbox.offset_right = -6.0
				vbox.offset_bottom = -6.0
			vbox.add_theme_constant_override("separation", 4)
			SafeAreaHelper.enable_touch_scroll_passthrough(vbox)
			for lbl_name in ["Ribbon", "Name", "ShardProgress"]:
				var lbl := vbox.get_node_or_null(lbl_name) as Label
				if lbl:
					lbl.visible = true
					lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					lbl.clip_text = true
					lbl.add_theme_font_size_override("font_size", 11 if lbl_name == "ShardProgress" else 13)
			var name_lbl := vbox.get_node_or_null("Name") as Label
			if name_lbl:
				name_lbl.text = str(spec["name"])
				name_lbl.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88, 1.0))
			var emoji_port := vbox.get_node_or_null("Portrait") as Control
			if emoji_port:
				emoji_port.visible = false
			if not vbox.get_node_or_null("PortraitImg"):
				var img := TextureRect.new()
				img.name = "PortraitImg"
				img.custom_minimum_size = Vector2(88, 108)
				img.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				img.size_flags_vertical = Control.SIZE_EXPAND_FILL
				img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				img.mouse_filter = Control.MOUSE_FILTER_IGNORE
				img.texture = TextureLoader.get_texture(str(spec["portrait"]))
				vbox.add_child(img)
				var name_idx := name_lbl.get_index() if name_lbl else 1
				vbox.move_child(img, mini(name_idx, vbox.get_child_count() - 1))
			for child in vbox.get_children():
				if child is Button:
					var btn := child as Button
					btn.flat = false
					btn.custom_minimum_size = Vector2(0, 38)
					btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					btn.clip_text = true
					btn.add_theme_font_size_override("font_size", 11)
		if bool(spec["selectable"]) and not card.has_meta("roster_tap_wired"):
			card.set_meta("roster_tap_wired", true)
			var tap_id: String = str(spec["id"])
			card.gui_input.connect(func(ev: InputEvent):
				if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
					_select_character(tap_id)
			)

func _build_kael_roster_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "CardKael"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(vbox)
	_ribbon_kael = Label.new()
	_ribbon_kael.name = "Ribbon"
	_ribbon_kael.text = "Select"
	vbox.add_child(_ribbon_kael)
	var name_lbl := Label.new()
	name_lbl.name = "Name"
	name_lbl.text = "Kael Varyn"
	vbox.add_child(name_lbl)
	var shard_lbl := Label.new()
	shard_lbl.name = "ShardProgress"
	shard_lbl.text = "Soulbound"
	vbox.add_child(shard_lbl)
	_btn_select_kael = Button.new()
	_btn_select_kael.name = "SelectBtn"
	_btn_select_kael.text = "Select"
	_btn_select_kael.pressed.connect(func(): _select_character("kael_varyn"))
	vbox.add_child(_btn_select_kael)
	return card

func _sync_roster_cards() -> void:
	var roster_grid := get_node_or_null("ContentContainer/ViewCharacters/BottomRoster/Grid") as HBoxContainer
	if not roster_grid:
		return
	var hunter_stars := int(SaveManager.character_stars.get("shadow_hunter", 1)) if SaveManager else 1
	var hunter_shards := int(SaveManager.character_shards.get("shadow_hunter", 0)) if SaveManager else 0
	var card_map := [
		{"node": "CardKael", "id": "kael_varyn", "sub": "Soulbound"},
		{"node": "CardHunter", "id": "shadow_hunter", "sub": "Shards: %d/%d" % [hunter_shards, hunter_stars * 15]},
		{"node": "CardReaper", "id": "storm_reaper", "sub": "40 Shades / F2"},
		{"node": "CardBinder", "id": "soul_binder", "sub": "80 Shades / F3"},
		{"node": "CardValkyrie", "id": "frost_valkyrie", "sub": "In Development"}
	]
	for entry in card_map:
		var card := roster_grid.get_node_or_null(str(entry["node"])) as Control
		if not card:
			continue
		var cid: String = str(entry["id"])
		var is_active := (cid == current_char_id)
		var is_unlocked := (cid != "frost_valkyrie") and (not SaveManager or SaveManager.is_character_unlocked(cid))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.13, 0.22, 0.96) if is_active else (Color(0.065, 0.08, 0.13, 0.94) if is_unlocked else Color(0.05, 0.055, 0.085, 0.88))
		sb.border_color = Color(0.95, 0.78, 0.3, 1.0) if is_active else (Color(0.32, 0.42, 0.58, 0.8) if is_unlocked else Color(0.24, 0.25, 0.32, 0.7))
		sb.set_border_width_all(2 if is_active else 1)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 6.0
		sb.content_margin_right = 6.0
		sb.content_margin_top = 6.0
		sb.content_margin_bottom = 6.0
		if card is PanelContainer:
			card.add_theme_stylebox_override("panel", sb)
		else:
			var card_bg := card.get_node_or_null("CardBg") as Panel
			if card_bg:
				card_bg.add_theme_stylebox_override("panel", sb)

		var shard_lbl := card.get_node_or_null("VBox/ShardProgress") as Label
		if shard_lbl:
			shard_lbl.text = str(entry["sub"])
			shard_lbl.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9, 1.0) if is_unlocked else Color(0.55, 0.58, 0.66, 0.9))

		var ribbon := card.get_node_or_null("VBox/Ribbon") as Label
		if ribbon:
			if cid == "frost_valkyrie":
				ribbon.text = "COMING SOON"
			elif is_active:
				ribbon.text = "● IN USE"
			elif is_unlocked:
				ribbon.text = "Ready"
			else:
				ribbon.text = "LOCKED"
			ribbon.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38, 1.0) if is_active else (Color(0.68, 0.74, 0.86, 1.0) if is_unlocked else Color(0.58, 0.56, 0.66, 0.9)))
		if cid == "kael_varyn" and _btn_select_kael:
			_btn_select_kael.text = "IN USE" if is_active else "Select"
			_btn_select_kael.disabled = is_active
		elif cid == "storm_reaper" and btn_select_reaper:
			btn_select_reaper.text = "IN USE" if is_active else ("Select" if is_unlocked else "UNLOCK ◆40")
			btn_select_reaper.disabled = is_active
		elif cid == "soul_binder" and btn_select_binder:
			btn_select_binder.text = "IN USE" if is_active else ("Select" if is_unlocked else "UNLOCK ◆80")
			btn_select_binder.disabled = is_active

func _select_character(char_id: String) -> void:
	# Roster cards must never bypass profile unlock requirements.
	if not CharacterDatabase.has_character(char_id):
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("This champion is not available yet")
		return
	if SaveManager and not SaveManager.is_character_unlocked(char_id):
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Champion locked — meet its unlock requirements first")
		return
	if SaveManager and not SaveManager.set_active_character(char_id):
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Could not save champion selection")
		return

	current_char_id = char_id
	if GameManager:
		GameManager.set_character(char_id)
	if AudioManager:
		AudioManager.play_sfx("ui_click")
		
	if char_pedestal: char_pedestal.set_character(char_id)
	if gear_pedestal: gear_pedestal.set_character(char_id)
	
	_update_character_ui()
	_sync_roster_cards()
	character_changed.emit(char_id)
	show_toast("Switched Active Hero: %s" % char_name_badge.text)

func _on_star_up_hunter() -> void:
	if not SaveManager:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Character progression is unavailable")
		return

	var current_stars: int = int(SaveManager.character_stars.get("shadow_hunter", 1))
	if current_stars >= 6:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Shadow Hunter has reached the 6★ limit")
		_refresh_hunter_star_up_button()
		return

	var shard_cost := current_stars * 15
	var gold_cost := current_stars * 800
	var available_shards: int = int(SaveManager.character_shards.get("shadow_hunter", 0))
	if available_shards < shard_cost:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Need %d Shadow Shards (you have %d)" % [shard_cost, available_shards])
		return
	if int(SaveManager.profile_gold) < gold_cost:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Need %d Gold (you have %d)" % [gold_cost, int(SaveManager.profile_gold)])
		return

	if not SaveManager.star_up_character("shadow_hunter"):
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Star upgrade failed — check your resources and try again")
		_refresh_hunter_star_up_button()
		return

	hunter_stars = int(SaveManager.character_stars.get("shadow_hunter", current_stars + 1))
	_update_character_ui()
	show_toast("Shadow Hunter upgraded to %d★" % hunter_stars)
	star_up_requested.emit("shadow_hunter")

func _refresh_hunter_star_up_button() -> void:
	if not btn_star_up_hunter:
		return
	if not SaveManager:
		btn_star_up_hunter.text = "UNAVAILABLE"
		btn_star_up_hunter.disabled = true
		return

	hunter_stars = int(SaveManager.character_stars.get("shadow_hunter", 1))
	if hunter_stars >= 6:
		btn_star_up_hunter.text = "MAX STAR"
		btn_star_up_hunter.disabled = true
		btn_star_up_hunter.tooltip_text = "Shadow Hunter has reached the maximum star level."
		return

	var shard_cost := hunter_stars * 15
	var gold_cost := hunter_stars * 800
	btn_star_up_hunter.text = "STAR UP\n%d♦ · %d🪙" % [shard_cost, gold_cost]
	btn_star_up_hunter.disabled = false
	btn_star_up_hunter.tooltip_text = "Requires %d Shadow Shards and %d Gold." % [shard_cost, gold_cost]

func _on_unlock_valkyrie() -> void:
	# Defensive fallback for old scene connections: this hero has no playable
	# CharacterData yet, so this action must never consume premium currency.
	if AudioManager: AudioManager.play_sfx("ui_error")
	show_toast("Frost Valkyrie is still in development")

func _update_character_ui() -> void:
	var active_stars: int = int(SaveManager.character_stars.get(current_char_id, 1)) if SaveManager else 1
	if star_rating_row:
		var stars_str := ""
		for i in range(6):
			stars_str += "★ " if i < active_stars else "☆ "
		star_rating_row.text = stars_str.strip_edges()

	match current_char_id:
		"kael_varyn":
			if char_name_badge: char_name_badge.text = "Kael Varyn"
			if skill_lbl_1: skill_lbl_1.text = "✦ Lv.1 Soulbound Resonance [Unlocked]\nEvery 3rd cast launches twin homing cyan bolts."
			if skill_lbl_2: skill_lbl_2.text = "✦ Lv.2 Living Grimoire [Unlocked]\nCompanions gain +40% DMG and siphon life."
			if skill_lbl_3: skill_lbl_3.text = "✧ Lv.3 Grimoire Nova [Unlocked]\nUnleashes 8 piercing homing arcane bolts."
			if skill_lbl_4: skill_lbl_4.text = "✧ Lv.4 Soul Ward [Locked - 5★]\nGenerates an arcane barrier every 12 seconds."
		"storm_reaper":
			if char_name_badge: char_name_badge.text = "Storm Reaper"
			if skill_lbl_1: skill_lbl_1.text = "✦ Lv.1 Chain Surge [Unlocked]\nLightning jumps to 2 extra nearby targets."
			if skill_lbl_2: skill_lbl_2.text = "✦ Lv.2 Tempest Strike [Unlocked]\nEvery 4th hit calls down a thunderbolt."
			if skill_lbl_3: skill_lbl_3.text = "✦ Lv.3 Static Overload [Unlocked]\nShocked enemies explode on defeat."
			if skill_lbl_4: skill_lbl_4.text = "✧ Lv.4 Eye of the Maelstrom [Locked - 5★]\nStorm aura zaps surrounding foes."
		"soul_binder":
			if char_name_badge: char_name_badge.text = "Soul Binder"
			if skill_lbl_1: skill_lbl_1.text = "✦ Lv.1 Soul Tether [Unlocked]\nAttacks leach life and slow enemy movespeed."
			if skill_lbl_2: skill_lbl_2.text = "✦ Lv.2 Spectral Harvest [Unlocked]\nDefeated enemies spawn orbiting wisps."
			if skill_lbl_3: skill_lbl_3.text = "✧ Lv.3 Void Absorption [Locked - 3★]\nAbsorb enemy projectiles into healing."
			if skill_lbl_4: skill_lbl_4.text = "✧ Lv.4 Soul Rebirth [Locked - 5★]\nFatal damage triggers 3s invulnerability."
		_:
			if char_name_badge: char_name_badge.text = "Shadow Hunter"
			if skill_lbl_1: skill_lbl_1.text = "✦ Lv.1 Shadow Veil [Unlocked]\n+15% Dodge, shadow dash leaves decoy."
			if skill_lbl_2: skill_lbl_2.text = "✦ Lv.2 Abyssal Surge [Unlocked]\nConsecutive hits gain +5% ATK SPD (up to 25%)."
			if skill_lbl_3: skill_lbl_3.text = "✧ Lv.3 Soul Harvester [Locked - 3★]" if hunter_stars < 3 else "✦ Lv.3 Soul Harvester [Unlocked]\nDefeating an elite restores 10% max HP."
			if skill_lbl_4: skill_lbl_4.text = "✧ Lv.4 Void Singularity [Locked - 5★]\nCrits unleash shockwave dealing 180% damage."

	_refresh_hunter_star_up_button()
	_refresh_gear_stat_labels()

func _refresh_gear_stat_labels() -> void:
	if not SaveManager:
		return
	var gear_stats: Dictionary = SaveManager.get_total_gear_stats()
	if stat_atk_label:
		stat_atk_label.text = "⚔ Gear ATK: +%d" % int(gear_stats.get("bonus_atk", 0.0))
	if stat_hp_label:
		stat_hp_label.text = "❤ Gear HP: +%d" % int(gear_stats.get("bonus_hp", 0.0))

func _setup_gear_slots_wiring() -> void:
	var slots := {
		"weapon": $ContentContainer/ViewGear/TopHalf/LeftSlots/SlotWeapon,
		"amulet": $ContentContainer/ViewGear/TopHalf/LeftSlots/SlotAmulet,
		"ring": $ContentContainer/ViewGear/TopHalf/LeftSlots/SlotRing,
		"helmet": $ContentContainer/ViewGear/TopHalf/RightSlots/SlotHelmet,
		"armor": $ContentContainer/ViewGear/TopHalf/RightSlots/SlotArmor,
		"boots": $ContentContainer/ViewGear/TopHalf/RightSlots/SlotBoots
	}
	for slot_name in slots:
		var slot: Control = slots[slot_name]
		slot.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_on_gear_slot_pressed(slot_name)
		)

func _on_gear_slot_pressed(slot_name: String) -> void:
	if not SaveManager:
		return
	var item: ItemInstance = SaveManager.get_equipped_gear(slot_name)
	if item:
		_show_gear_details(item.uid)
	else:
		show_toast("No %s equipped" % slot_name.capitalize())


func _format_num(val: int) -> String:
	if val < 1000:
		return str(val)
	@warning_ignore("integer_division")
	var thousands := val / 1000
	var rem := val % 1000
	return "%d,%03d" % [thousands, rem]

func _switch_subtab(idx: int) -> void:
	active_subtab = idx
	if SaveManager and not SaveManager.active_character_id.is_empty() and CharacterDatabase.has_character(SaveManager.active_character_id):
		if current_char_id != SaveManager.active_character_id:
			current_char_id = SaveManager.active_character_id
			if char_pedestal: char_pedestal.set_character(current_char_id)
			if gear_pedestal: gear_pedestal.set_character(current_char_id)
			_update_character_ui()
	_sync_roster_cards()
	if AudioManager:
		AudioManager.play_sfx("ui_click")
		
	if view_characters: view_characters.visible = (idx == 0)
	if view_gear: view_gear.visible = (idx == 1)
	if view_runes: view_runes.visible = (idx == 2)
	
	# Update subtab button styling
	var active_color := Color(1.0, 0.88, 0.35, 1.0)
	var inactive_color := Color(0.65, 0.7, 0.8, 0.8)
	
	var active_style := StyleBoxFlat.new()
	active_style.bg_color = Color(0.14, 0.1, 0.24, 0.95)
	active_style.border_color = Color(0.95, 0.8, 0.35, 1.0)
	active_style.set_border_width_all(1)
	active_style.border_width_bottom = 2
	active_style.set_corner_radius_all(8)
	active_style.content_margin_left = 16.0
	active_style.content_margin_right = 16.0
	active_style.content_margin_top = 6.0
	active_style.content_margin_bottom = 6.0
	
	var empty_style := StyleBoxEmpty.new()
	empty_style.content_margin_left = 16.0
	empty_style.content_margin_right = 16.0
	empty_style.content_margin_top = 6.0
	empty_style.content_margin_bottom = 6.0
	
	var subtab_buttons := [btn_sub_characters, btn_sub_gear, btn_sub_runes]
	var subtab_names := ["Characters", "Gear", "Runes"]
	for i in range(subtab_buttons.size()):
		var btn = subtab_buttons[i]
		if btn:
			var is_cur := (i == idx)
			btn.text = subtab_names[i]
			btn.focus_mode = Control.FOCUS_NONE
			var cur_col := active_color if is_cur else inactive_color
			btn.add_theme_color_override("font_color", cur_col)
			btn.add_theme_color_override("font_hover_color", active_color)
			btn.add_theme_color_override("font_pressed_color", active_color)
			btn.add_theme_color_override("font_focus_color", cur_col)
			var cur_style: StyleBox = (active_style as StyleBox) if is_cur else (empty_style as StyleBox)
			btn.add_theme_stylebox_override("normal", cur_style)
			btn.add_theme_stylebox_override("hover", cur_style)
			btn.add_theme_stylebox_override("pressed", cur_style)
			btn.add_theme_stylebox_override("focus", cur_style)
