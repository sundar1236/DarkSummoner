class_name EventsScreen
extends Control

signal campaign_requested()
signal missions_requested()
signal upgrades_changed()
signal rewards_claimed()

@onready var patrol_status: Label = $ScrollContainer/Content/PatrolCard/VBox/TopRow/InfoCol/PatrolStatus
@onready var patrol_button: Button = $ScrollContainer/Content/PatrolCard/VBox/PatrolButton
@onready var shades_label: Label = get_node_or_null("ScrollContainer/Content/SanctuaryCard/VBox/AltarBanner/HeaderRow/ShadesLabel")
@onready var upgrades_list: VBoxContainer = get_node_or_null("ScrollContainer/Content/SanctuaryCard/VBox/UpgradesList")
@onready var daily_mission_list: VBoxContainer = get_node_or_null("ScrollContainer/Content/DailyMissionsCard/VBox/MissionList")
@onready var achievements_list: VBoxContainer = get_node_or_null("ScrollContainer/Content/AchievementsCard/VBox/AchievementsList")
@onready var daily_reset_label: Label = get_node_or_null("ScrollContainer/Content/DailyMissionsCard/VBox/HeaderBanner/HeaderRow/ResetLabel")
@onready var achievements_summary: Label = get_node_or_null("ScrollContainer/Content/AchievementsCard/VBox/HeaderRow/SummaryBadge")
@onready var tower_progress_chip: Label = get_node_or_null("ScrollContainer/Content/TowerCard/VBox/BannerClip/Overlay/TitleBox/ProgressChip")

var _patrol_refresh_elapsed: float = 0.0
var _toast_label: Label = null

const UPGRADE_DEFS: Array[Dictionary] = [
	{"id": "max_hp", "name": "Abyssal Vitality", "desc": "+15 Max Health per tier", "icon": "res://assets/art/ui_shop/icon_healing_elixir.png"},
	{"id": "atk", "name": "Obsidian Might", "desc": "+8% Attack Damage per tier", "icon": "res://assets/art/ui_shop/icon_epic_sword.png"},
	{"id": "speed", "name": "Shadow Stride", "desc": "+6% Movement Speed per tier", "icon": "res://assets/art/ui_gear/gear_ranger_boots.png"},
	{"id": "crit", "name": "Lethal Precision", "desc": "+4% Critical Chance per tier", "icon": "res://assets/art/ui_shop/icon_fire_rune.png"},
	{"id": "altar_expand", "name": "Altar Expansion", "desc": "Expands Altar grid (4x4 -> 6x6)", "icon": "res://assets/art/ui_gear/slot_frame_gold.png"},
	{"id": "start_gold", "name": "Greed of the Depths", "desc": "+25 Starting Run Gold per tier", "icon": "res://assets/art/ui_shop/icon_gold_cache.png"},
	{"id": "potion_potency", "name": "Crimson Nectar", "desc": "+12 HP healed per potion", "icon": "res://assets/art/items/item_blood_chalice.png"}
]

const MISSION_ICON_MAP: Dictionary = {
	"enemy_slayer": "res://assets/art/ui_shop/icon_epic_sword.png",
	"boss_hunter": "res://assets/art/items/item_shadow_blade.png",
	"tower_climber": "res://assets/art/ui_campaign/icon_castle_banner.png",
	"abyssal_slayer": "res://assets/art/items/item_abyssal_scythe.png",
	"boss_vanquisher": "res://assets/art/ui_shop/icon_gem.png",
	"floor_conqueror": "res://assets/art/ui_shop/icon_scroll_deals.png"
}

func _ready() -> void:
	_style_static_cards()
	_setup_toast_label()
	_refresh_all()
	var tower_button := get_node_or_null("ScrollContainer/Content/TowerCard/VBox/TowerButton") as Button
	if tower_button:
		tower_button.pressed.connect(func(): campaign_requested.emit())
	if patrol_button:
		patrol_button.pressed.connect(_claim_patrol)
	if SaveManager:
		SaveManager.shades_changed.connect(func(_s): _refresh_sanctuary_upgrades())
		SaveManager.profile_changed.connect(_refresh_all)
		SaveManager.daily_missions_changed.connect(_refresh_daily_missions)
		SaveManager.achievements_changed.connect(_refresh_achievements)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_refresh_all()
	)
	SafeAreaHelper.enable_touch_scroll_passthrough(self)

func _refresh_all() -> void:
	_refresh_tower_chip()
	_refresh_patrol()
	_refresh_daily_missions()
	_refresh_achievements()
	_refresh_sanctuary_upgrades()
	_update_daily_reset_label()

func focus_daily_missions() -> void:
	var scroll := get_node_or_null("ScrollContainer") as ScrollContainer
	var card := get_node_or_null("ScrollContainer/Content/DailyMissionsCard") as Control
	if not scroll or not card:
		return
	if is_inside_tree():
		await get_tree().process_frame
	scroll.scroll_vertical = maxi(0, int(card.position.y) - 6)

func _style_static_cards() -> void:
	var card_specs := [
		["DailyMissionsCard", Color(0.88, 0.68, 0.25, 0.9)],
		["PatrolCard", Color(0.82, 0.58, 0.24, 0.88)],
		["AchievementsCard", Color(0.45, 0.72, 0.96, 0.88)],
		["SanctuaryCard", Color(0.76, 0.42, 0.94, 0.92)]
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
		sb.set_content_margin_all(14.0)
		card.add_theme_stylebox_override("panel", sb)

	var tower_btn := get_node_or_null("ScrollContainer/Content/TowerCard/VBox/TowerButton") as Button
	if tower_btn:
		_apply_textured_cta_style(tower_btn, true)
	if patrol_button:
		_apply_textured_cta_style(patrol_button, true)

func _apply_textured_cta_style(btn: Button, gold_active: bool) -> void:
	var active_tex := TextureLoader.get_texture("res://assets/art/ui_shop/pill_gold_blank.png") if gold_active else TextureLoader.get_texture("res://assets/art/ui_shop/pill_blue_blank.png")
	var dis_tex := TextureLoader.get_texture("res://assets/art/ui_shop/pill_disabled_blank.png")
	btn.focus_mode = Control.FOCUS_NONE
	if active_tex:
		var sb := StyleBoxTexture.new()
		sb.texture = active_tex
		sb.texture_margin_left = 18.0
		sb.texture_margin_right = 18.0
		sb.texture_margin_top = 10.0
		sb.texture_margin_bottom = 10.0
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
	if dis_tex:
		var dsb := StyleBoxTexture.new()
		dsb.texture = dis_tex
		dsb.texture_margin_left = 18.0
		dsb.texture_margin_right = 18.0
		dsb.texture_margin_top = 10.0
		dsb.texture_margin_bottom = 10.0
		btn.add_theme_stylebox_override("disabled", dsb)
	btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.58, 0.62, 0.7, 0.92))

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

func _setup_toast_label() -> void:
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(300, 42)
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_label.offset_left = -170.0
	_toast_label.offset_right = 170.0
	_toast_label.offset_top = -104.0
	_toast_label.offset_bottom = -60.0
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label.add_theme_font_size_override("font_size", 14)
	_toast_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45, 1.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.14, 0.94)
	sb.border_color = Color(0.85, 0.72, 0.25, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	_toast_label.add_theme_stylebox_override("normal", sb)
	_toast_label.visible = false
	_toast_label.z_index = 50
	add_child(_toast_label)

func show_toast(text: String) -> void:
	if not _toast_label:
		return
	_toast_label.text = text
	_toast_label.visible = true
	_toast_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(_toast_label, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		if is_instance_valid(_toast_label):
			_toast_label.visible = false
	)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_patrol_refresh_elapsed += delta
	if _patrol_refresh_elapsed >= 1.0:
		_patrol_refresh_elapsed = 0.0
		_refresh_patrol()
		_update_daily_reset_label()

func _refresh_tower_chip() -> void:
	if not tower_progress_chip or not SaveManager:
		return
	tower_progress_chip.text = "Floor %d Unlocked · %s" % [
		maxi(1, SaveManager.highest_floor_unlocked),
		SaveManager.difficulty.capitalize()
	]

func _update_daily_reset_label() -> void:
	if not daily_reset_label or not SaveManager:
		return
	var sec := SaveManager.get_seconds_until_daily_reset()
	@warning_ignore("integer_division")
	var h := sec / 3600
	@warning_ignore("integer_division")
	var m := (sec % 3600) / 60
	var s := sec % 60
	daily_reset_label.text = "Resets %02d:%02d:%02d" % [h, m, s]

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
		patrol_status.text = "Bounty ready to collect: +%d Gold accumulated from your watch." % int(status.get("gold", 0))
		patrol_button.text = "CLAIM GOLD"
		patrol_button.disabled = false
	else:
		var remaining: int = int(status.get("seconds_remaining", 0))
		@warning_ignore("integer_division")
		var hours: int = remaining / 3600
		@warning_ignore("integer_division")
		var minutes: int = (remaining % 3600) / 60
		var seconds: int = remaining % 60
		patrol_status.text = "Scouts gathering spoils · Next reward in %02d:%02d:%02d" % [hours, minutes, seconds]
		patrol_button.text = "PATROL ACTIVE"
		patrol_button.disabled = true

func _claim_patrol() -> void:
	if not SaveManager or not patrol_button:
		return
	var result: Dictionary = SaveManager.claim_patrol_rewards()
	if bool(result.get("ready", false)):
		var reward_gold := int(result.get("gold", 0))
		patrol_status.text = "Patrol claimed · +%d Gold collected!" % reward_gold
		patrol_button.text = "CLAIMED"
		patrol_button.disabled = true
		if AudioManager:
			AudioManager.play_sfx("shop_buy")
		show_toast("Claimed +%d Patrol Gold!" % reward_gold)
		_patrol_refresh_elapsed = 0.0
		rewards_claimed.emit()
	else:
		_refresh_patrol()

func _refresh_daily_missions() -> void:
	if not SaveManager or not daily_mission_list:
		return
	SaveManager.refresh_daily_shop_state()
	_populate_progress_rows(daily_mission_list, SaveManager.get_daily_missions(), false)

func _refresh_achievements() -> void:
	if not SaveManager or not achievements_list:
		return
	var entries := SaveManager.get_achievements()
	var claimed_count := 0
	for entry in entries:
		if bool(entry.get("claimed", false)):
			claimed_count += 1
	if achievements_summary:
		achievements_summary.text = "%d / %d Claimed" % [claimed_count, entries.size()]
	_populate_progress_rows(achievements_list, entries, true)

func _populate_progress_rows(container: VBoxContainer, entries: Array[Dictionary], is_achievement: bool) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	var slot_frame_tex := TextureLoader.get_texture("res://assets/art/ui_gear/slot_empty_dark_rune.png")
	var gold_frame_tex := TextureLoader.get_texture("res://assets/art/ui_gear/slot_frame_gold.png")
	var coin_tex := TextureLoader.get_texture("res://assets/art/ui_header/icon_header_coin.png")
	var shade_tex := TextureLoader.get_texture("res://assets/art/ui/icon_shade.png")

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.11, 0.12, 0.16, 0.95)
	bar_bg.border_color = Color(0.45, 0.36, 0.2, 0.75)
	bar_bg.set_border_width_all(1)
	bar_bg.set_corner_radius_all(5)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.55, 0.78, 0.98, 0.96) if is_achievement else Color(0.92, 0.68, 0.22, 0.96)
	bar_fill.set_corner_radius_all(5)

	for entry in entries:
		var entry_id: String = str(entry.get("id", ""))
		var is_completed := bool(entry.get("completed", false))
		var is_claimed := bool(entry.get("claimed", false))

		var row_card := PanelContainer.new()
		var row_sb := StyleBoxFlat.new()
		row_sb.bg_color = Color(0.055, 0.065, 0.105, 0.94)
		row_sb.border_color = Color(0.9, 0.72, 0.26, 0.9) if (is_completed and not is_claimed) else Color(0.3, 0.32, 0.44, 0.65)
		row_sb.set_border_width_all(1)
		row_sb.set_corner_radius_all(10)
		row_sb.set_content_margin_all(10.0)
		row_card.add_theme_stylebox_override("panel", row_sb)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row_card.add_child(row)

		# Framed illustrated hunt badge
		var icon_holder := TextureRect.new()
		icon_holder.custom_minimum_size = Vector2(46, 46)
		icon_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_holder.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_holder.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_holder.texture = gold_frame_tex if (is_completed and not is_claimed) else slot_frame_tex
		var art_icon := TextureRect.new()
		art_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		art_icon.offset_left = 7.0
		art_icon.offset_top = 7.0
		art_icon.offset_right = -7.0
		art_icon.offset_bottom = -7.0
		art_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art_icon.texture = TextureLoader.get_texture(str(MISSION_ICON_MAP.get(entry_id, "res://assets/art/ui_shop/icon_scroll_hunts.png")))
		icon_holder.add_child(art_icon)
		row.add_child(icon_holder)

		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 4)
		row.add_child(details)

		var title_label := Label.new()
		title_label.text = str(entry.get("title", "Hunter Feat"))
		title_label.tooltip_text = str(entry.get("description", ""))
		title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_label.add_theme_font_size_override("font_size", 15)
		title_label.add_theme_color_override("font_color", Color(0.96, 0.93, 0.84, 1.0))
		details.add_child(title_label)

		var progress_bar := ProgressBar.new()
		progress_bar.custom_minimum_size = Vector2(0, 10)
		progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		progress_bar.show_percentage = false
		progress_bar.add_theme_stylebox_override("background", bar_bg)
		progress_bar.add_theme_stylebox_override("fill", bar_fill)
		progress_bar.max_value = maxi(1, int(entry.get("target", 1)))
		progress_bar.value = int(entry.get("progress", 0))
		details.add_child(progress_bar)

		var meta_row := HBoxContainer.new()
		meta_row.add_theme_constant_override("separation", 6)
		details.add_child(meta_row)

		var prog_lbl := Label.new()
		prog_lbl.text = "%d/%d" % [int(entry.get("progress", 0)), int(entry.get("target", 1))]
		prog_lbl.add_theme_font_size_override("font_size", 12)
		prog_lbl.add_theme_color_override("font_color", Color(0.76, 0.8, 0.88, 1.0))
		meta_row.add_child(prog_lbl)

		if coin_tex:
			var c_ic := TextureRect.new()
			c_ic.custom_minimum_size = Vector2(14, 14)
			c_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			c_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			c_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			c_ic.texture = coin_tex
			meta_row.add_child(c_ic)
		var gold_lbl := Label.new()
		gold_lbl.text = "+%d" % int(entry.get("reward_gold", 0))
		gold_lbl.add_theme_font_size_override("font_size", 12)
		gold_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4, 1.0))
		meta_row.add_child(gold_lbl)

		if shade_tex:
			var s_ic := TextureRect.new()
			s_ic.custom_minimum_size = Vector2(14, 14)
			s_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			s_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			s_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			s_ic.texture = shade_tex
			meta_row.add_child(s_ic)
		var shade_lbl := Label.new()
		shade_lbl.text = "+%d" % int(entry.get("reward_shades", 0))
		shade_lbl.add_theme_font_size_override("font_size", 12)
		shade_lbl.add_theme_color_override("font_color", Color(0.84, 0.72, 1.0, 1.0))
		meta_row.add_child(shade_lbl)

		var claim_button := Button.new()
		claim_button.custom_minimum_size = Vector2(114, 42)
		claim_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		claim_button.add_theme_font_size_override("font_size", 13)
		if is_claimed:
			claim_button.text = "CLAIMED"
			claim_button.disabled = true
			_apply_textured_cta_style(claim_button, false)
		elif is_completed:
			claim_button.text = "CLAIM"
			claim_button.disabled = false
			_apply_textured_cta_style(claim_button, true)
		else:
			claim_button.text = "HUNTING"
			claim_button.disabled = true
			_apply_textured_cta_style(claim_button, false)
		claim_button.pressed.connect(_on_progress_reward_claimed.bind(entry_id, is_achievement))
		row.add_child(claim_button)

		container.add_child(row_card)

	SafeAreaHelper.enable_touch_scroll_passthrough(self)

func _on_progress_reward_claimed(entry_id: String, is_achievement: bool) -> void:
	if not SaveManager:
		show_toast("Reward service is unavailable.")
		return

	var claimed := false
	if is_achievement:
		claimed = SaveManager.claim_achievement_reward(entry_id)
	else:
		claimed = SaveManager.claim_daily_mission_reward(entry_id)

	if claimed:
		if AudioManager:
			AudioManager.play_sfx("shop_buy")
		show_toast("Achievement reward claimed!" if is_achievement else "Daily hunt reward claimed!")
		rewards_claimed.emit()
	else:
		if AudioManager:
			AudioManager.play_sfx("ui_error")
		show_toast("Reward is not ready yet.")

	_refresh_daily_missions()
	_refresh_achievements()

func _refresh_sanctuary_upgrades() -> void:
	if shades_label and SaveManager:
		shades_label.text = "◆ %d Shades" % SaveManager.shades
	if not upgrades_list or not SaveManager:
		return
	for child in upgrades_list.get_children():
		upgrades_list.remove_child(child)
		child.queue_free()

	var slot_frame_tex := TextureLoader.get_texture("res://assets/art/ui_gear/slot_empty_dark_rune.png")
	for def in UPGRADE_DEFS:
		var upg_id: String = str(def["id"])
		var lvl: int = int(SaveManager.permanent_upgrades.get(upg_id, 0))
		var row_panel := PanelContainer.new()
		var row_sb := StyleBoxFlat.new()
		row_sb.bg_color = Color(0.055, 0.065, 0.105, 0.94)
		row_sb.border_color = Color(0.45, 0.36, 0.62, 0.78)
		row_sb.set_border_width_all(1)
		row_sb.set_corner_radius_all(10)
		row_sb.set_content_margin_all(10.0)
		row_panel.add_theme_stylebox_override("panel", row_sb)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row_panel.add_child(hbox)

		var left_group := HBoxContainer.new()
		left_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_group.add_theme_constant_override("separation", 10)
		hbox.add_child(left_group)

		var icon_frame := TextureRect.new()
		icon_frame.custom_minimum_size = Vector2(44, 44)
		icon_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_frame.texture = slot_frame_tex
		var upg_icon := TextureRect.new()
		upg_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		upg_icon.offset_left = 7.0
		upg_icon.offset_top = 7.0
		upg_icon.offset_right = -7.0
		upg_icon.offset_bottom = -7.0
		upg_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		upg_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		upg_icon.texture = TextureLoader.get_texture(str(def["icon"]))
		icon_frame.add_child(upg_icon)
		left_group.add_child(icon_frame)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		left_group.add_child(info_vb)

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
		btn.custom_minimum_size = Vector2(114, 42)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override("font_size", 12)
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
					if AudioManager:
						AudioManager.play_sfx("shop_buy")
					show_toast("%s upgraded!" % str(def["name"]))
					_refresh_sanctuary_upgrades()
					upgrades_changed.emit()
			)
		hbox.add_child(btn)
		upgrades_list.add_child(row_panel)

	SafeAreaHelper.enable_touch_scroll_passthrough(self)
