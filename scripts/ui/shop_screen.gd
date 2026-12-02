class_name ShopScreen
extends Control

# Daily Shop Screen (Screen D - Ref Image 3)
# Daily rewards and purchasable run supplies. Real-money purchases remain disabled until billing is integrated.

signal item_purchased(item_id: String)
signal subtab_changed(tab_name: String)

@onready var timer_label: Label = $ScrollContainer/VBox/DailyShopSection/DailyHeader/TimerLabel
@onready var btn_chapter_pack: Button = $ScrollContainer/VBox/ChapterPackCard/Content/BuyBtn

# Daily Items
@onready var btn_item1: Button = $ScrollContainer/VBox/DailyShopSection/Grid3x2/Item1/VBox/Btn
@onready var btn_item2: Button = $ScrollContainer/VBox/DailyShopSection/Grid3x2/Item2/VBox/Btn
@onready var btn_item3: Button = $ScrollContainer/VBox/DailyShopSection/Grid3x2/Item3/VBox/Btn
@onready var btn_item4: Button = $ScrollContainer/VBox/DailyShopSection/Grid3x2/Item4/VBox/Btn
@onready var btn_item5: Button = $ScrollContainer/VBox/DailyShopSection/Grid3x2/Item5/VBox/Btn
@onready var btn_item6: Button = $ScrollContainer/VBox/DailyShopSection/Grid3x2/Item6/VBox/Btn
@onready var daily_mission_list: VBoxContainer = $ScrollContainer/VBox/DailyMissionsCard/Content/MissionList
@onready var achievements_list: VBoxContainer = $ScrollContainer/VBox/AchievementsCard/Content/AchievementsList

# Bottom Subtabs
@onready var btn_tab_daily: Button = $BottomSubTabs/HBox/Tab1
@onready var btn_tab_chest: Button = $BottomSubTabs/HBox/Tab2
@onready var btn_tab_wish: Button = $BottomSubTabs/HBox/Tab3
@onready var btn_tab_limited: Button = $BottomSubTabs/HBox/Tab4
@onready var btn_tab_topup: Button = $BottomSubTabs/HBox/Tab5

var remaining_seconds: int = 86400
var _daily_date_key: String = ""
var _elapsed: float = 0.0
var _toast_label: Label = null

func _ready() -> void:
	_reorder_shop_sections()
	_setup_daily_card_descriptions()
	_setup_buttons()
	_setup_toast_label()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_refresh_daily_offer_buttons()
			_refresh_daily_missions()
			_refresh_achievements()
	)
	if SaveManager:
		SaveManager.daily_missions_changed.connect(_refresh_daily_missions)
		SaveManager.achievements_changed.connect(_refresh_achievements)
		SaveManager.refresh_daily_shop_state()
		remaining_seconds = SaveManager.get_seconds_until_daily_reset()
		_daily_date_key = SaveManager.daily_shop_date_key
		if btn_chapter_pack:
			btn_chapter_pack.text = "CAMPAIGN REWARD ONLY"
			btn_chapter_pack.disabled = true
		_refresh_daily_offer_buttons()
		_refresh_daily_missions()
		_refresh_achievements()
	_update_timer_text()

func _reorder_shop_sections() -> void:
	var vbox := get_node_or_null("ScrollContainer/VBox") as VBoxContainer
	var daily_sec := get_node_or_null("ScrollContainer/VBox/DailyShopSection") as Control
	var pack_card := get_node_or_null("ScrollContainer/VBox/ChapterPackCard") as Control
	if vbox and daily_sec and pack_card:
		vbox.move_child(daily_sec, 0)
		vbox.move_child(pack_card, vbox.get_child_count() - 1)

func _setup_daily_card_descriptions() -> void:
	var specs := [
		["Item1", "+1 Rune next run"],
		["Item2", "+1 Core next run"],
		["Item3", "+5 Reaper Shards"],
		["Item4", "+300 Profile Gold"],
		["Item5", "Instant +20 Energy"],
		["Item6", "+2 Potions next run"]
	]
	for spec in specs:
		var vbox := get_node_or_null("ScrollContainer/VBox/DailyShopSection/Grid3x2/%s/VBox" % spec[0]) as VBoxContainer
		if not vbox or vbox.get_node_or_null("EffectHint"):
			continue
		var hint := Label.new()
		hint.name = "EffectHint"
		hint.text = spec[1]
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint.add_theme_font_size_override("font_size", 12)
		hint.add_theme_color_override("font_color", Color(0.68, 0.84, 0.96, 0.92))
		vbox.add_child(hint)
		var left_lbl := vbox.get_node_or_null("Left")
		if left_lbl:
			vbox.move_child(hint, left_lbl.get_index())

func focus_daily_missions() -> void:
	var scroll_container := get_node_or_null("ScrollContainer") as ScrollContainer
	if not scroll_container or not daily_mission_list:
		return
	await get_tree().process_frame
	var mission_card := daily_mission_list.get_parent().get_parent() as Control
	if mission_card:
		scroll_container.scroll_vertical = maxi(0, int(mission_card.position.y))

func _setup_toast_label() -> void:
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(320, 44)
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_label.offset_left = -190.0
	_toast_label.offset_right = 190.0
	_toast_label.offset_top = -114.0
	_toast_label.offset_bottom = -68.0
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
	var avail_w := size.x if size.x > 0.0 else get_viewport_rect().size.x
	if avail_w <= 0.0:
		avail_w = 692.0
	var grid := get_node_or_null("ScrollContainer/VBox/DailyShopSection/Grid3x2") as GridContainer
	if grid:
		var cols := 2 if avail_w < 540.0 else (4 if avail_w >= 880.0 else 3)
		grid.columns = cols
		for child in grid.get_children():
			if child is Control:
				child.custom_minimum_size.x = 0.0
				var buy_btn := child.get_node_or_null("VBox/Btn") as Button
				if buy_btn:
					buy_btn.custom_minimum_size.x = 128.0 if cols == 2 or avail_w < 640.0 else 152.0
	var subtabs_hbox := get_node_or_null("BottomSubTabs/HBox") as HBoxContainer
	if subtabs_hbox:
		var compact := avail_w < 620.0
		subtabs_hbox.add_theme_constant_override("separation", 6 if compact else 12)
		for child in subtabs_hbox.get_children():
			if child is Button:
				child.add_theme_font_size_override("font_size", 13 if compact else 15)
	if _toast_label:
		var half_w := clampf((avail_w - 40.0) * 0.5, 130.0, 210.0)
		_toast_label.offset_left = -half_w
		_toast_label.offset_right = half_w

func show_toast(text: String) -> void:
	if not _toast_label: return
	_toast_label.text = text
	_toast_label.visible = true
	_toast_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(_toast_label, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): _toast_label.visible = false)

func _setup_buttons() -> void:
	var scroll := get_node_or_null("ScrollContainer")
	if scroll:
		SafeAreaHelper.enable_touch_scroll_passthrough(scroll)
	if btn_chapter_pack:
		btn_chapter_pack.pressed.connect(_on_buy_chapter_pack)
		
	if btn_item1:
		btn_item1.pressed.connect(func(): _buy_daily_item(btn_item1, "fire_rune", 80, false, "🔥 Fire Rune Acquired!"))
	if btn_item2:
		btn_item2.pressed.connect(func(): _buy_daily_item(btn_item2, "wolf_core", 100, false, "🐺 Wolf Core Acquired!"))
	if btn_item3:
		btn_item3.pressed.connect(func(): _buy_daily_item(btn_item3, "storm_shard", 50, true, "⚡ +5 Storm Reaper Shards"))
	if btn_item4:
		btn_item4.pressed.connect(func(): _buy_daily_item(btn_item4, "gold_cache", 120, true, "🪙 +300 Profile Gold"))
	if btn_item5:
		btn_item5.pressed.connect(func(): _claim_free_energy(btn_item5))
	if btn_item6:
		btn_item6.pressed.connect(func(): _buy_daily_item(btn_item6, "healing_elixir", 45, false, "🧪 +2 Healing Potions next run"))

	# Tabs without implemented backing systems are visibly unavailable, not fake navigation.
	var unavailable_tabs: Array[Button] = [btn_tab_chest, btn_tab_wish, btn_tab_limited, btn_tab_topup]
	for tab in unavailable_tabs:
		if tab:
			tab.disabled = true
			tab.tooltip_text = "Not available in this build"
	if btn_tab_daily:
		btn_tab_daily.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			subtab_changed.emit("Daily Deals")
		)

func _on_buy_chapter_pack() -> void:
	# Do not grant paid currency until a platform billing provider confirms a purchase.
	if btn_chapter_pack:
		btn_chapter_pack.disabled = true
		btn_chapter_pack.text = "CAMPAIGN REWARD ONLY"
	show_toast("Earn Conqueror Pack rewards through Campaign milestones.")

func _buy_daily_item(btn: Button, item_id: String, cost: int, is_gems: bool, success_msg: String) -> void:
	if not SaveManager:
		show_toast("Shop inventory is unavailable.")
		return
	if SaveManager.is_daily_offer_purchased(item_id):
		btn.text = "SOLD OUT"
		btn.disabled = true
		return

	var result: Dictionary = SaveManager.purchase_daily_offer(item_id, cost, is_gems)
	if not bool(result.get("success", false)):
		if AudioManager: AudioManager.play_sfx("ui_error")
		match str(result.get("reason", "unavailable")):
			"insufficient_gems":
				show_toast("Not enough Gems! (Need %d)" % cost)
			"insufficient_gold":
				show_toast("Not enough Gold! (Need %d)" % cost)
			"sold_out":
				btn.text = "SOLD OUT"
				btn.disabled = true
			"unavailable":
				show_toast("This offer is unavailable.")
		return
	if AudioManager: AudioManager.play_sfx("shop_buy")
	btn.text = "SOLD OUT"
	btn.disabled = true
	_update_offer_left_label(btn, 0)
	show_toast(success_msg)
	item_purchased.emit(item_id)

func _claim_free_energy(btn: Button) -> void:
	if not SaveManager:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Energy service is unavailable. Please try again.")
		return

	if SaveManager.daily_free_energy_claimed:
		btn.text = "CLAIMED"
		btn.disabled = true
		_update_offer_left_label(btn, 0)
		show_toast("Free energy has already been claimed today.")
		return

	if not SaveManager.claim_daily_free_energy(20):
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Could not claim free energy. Please try again.")
		return

	if AudioManager: AudioManager.play_sfx("shop_buy")
	btn.text = "CLAIMED"
	btn.disabled = true
	_update_offer_left_label(btn, 0)
	show_toast("⚡ Claimed +20 Free Energy!")
	item_purchased.emit("free_energy")

func _update_offer_left_label(btn: Button, remaining: int) -> void:
	if not btn or not btn.get_parent():
		return
	var left_lbl := btn.get_parent().get_node_or_null("Left") as Label
	if left_lbl:
		left_lbl.text = "Purchases left: %d" % maxi(0, remaining)

func _refresh_daily_offer_buttons() -> void:
	if not SaveManager:
		return
	var offers: Array[Dictionary] = [
		{"button": btn_item1, "id": "fire_rune"},
		{"button": btn_item2, "id": "wolf_core"},
		{"button": btn_item3, "id": "storm_shard"},
		{"button": btn_item4, "id": "gold_cache"},
		{"button": btn_item6, "id": "healing_elixir"}
	]
	for offer in offers:
		var offer_button: Button = offer["button"]
		if not offer_button:
			continue
		if not offer_button.has_meta("default_daily_text"):
			offer_button.set_meta("default_daily_text", offer_button.text)
		if SaveManager.is_daily_offer_purchased(str(offer["id"])):
			offer_button.text = "SOLD OUT"
			offer_button.disabled = true
			_update_offer_left_label(offer_button, 0)
		else:
			offer_button.text = str(offer_button.get_meta("default_daily_text"))
			offer_button.disabled = false
			_update_offer_left_label(offer_button, 1)
	if btn_item5:
		if not btn_item5.has_meta("default_daily_text"):
			btn_item5.set_meta("default_daily_text", btn_item5.text)
		if SaveManager.daily_free_energy_claimed:
			btn_item5.text = "CLAIMED"
			btn_item5.disabled = true
			_update_offer_left_label(btn_item5, 0)
		else:
			btn_item5.text = str(btn_item5.get_meta("default_daily_text"))
			btn_item5.disabled = false
			_update_offer_left_label(btn_item5, 1)


func _refresh_daily_missions() -> void:
	if not is_visible_in_tree() or not SaveManager or not daily_mission_list:
		return
	_populate_progress_rows(daily_mission_list, SaveManager.get_daily_missions(), false)

func _refresh_achievements() -> void:
	if not is_visible_in_tree() or not SaveManager or not achievements_list:
		return
	_populate_progress_rows(achievements_list, SaveManager.get_achievements(), true)

func _populate_progress_rows(container: VBoxContainer, entries: Array[Dictionary], is_achievement: bool) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	var pill_gold_tex := TextureLoader.get_texture("res://assets/art/ui_shop/pill_gold_blank.png")
	var pill_dis_tex := TextureLoader.get_texture("res://assets/art/ui_shop/pill_disabled_blank.png")
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.11, 0.12, 0.16, 0.95)
	bar_bg.border_color = Color(0.45, 0.36, 0.2, 0.75)
	bar_bg.set_border_width_all(1)
	bar_bg.set_corner_radius_all(5)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.88, 0.64, 0.2, 0.96)
	bar_fill.set_corner_radius_all(5)

	for entry in entries:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 64)
		row.add_theme_constant_override("separation", 10)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 3)

		var title_label := Label.new()
		title_label.text = str(entry.get("title", "Hunter Feat"))
		title_label.tooltip_text = str(entry.get("description", ""))
		title_label.add_theme_font_size_override("font_size", 15)
		title_label.add_theme_color_override("font_color", Color(0.94, 0.92, 0.84, 1.0))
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

		var reward_label := Label.new()
		reward_label.text = "%d/%d   ·   +%d Gold   ·   +%d Shades" % [
			int(entry.get("progress", 0)),
			int(entry.get("target", 1)),
			int(entry.get("reward_gold", 0)),
			int(entry.get("reward_shades", 0))
		]
		reward_label.add_theme_font_size_override("font_size", 12)
		reward_label.add_theme_color_override("font_color", Color(0.72, 0.74, 0.82, 1.0))
		details.add_child(reward_label)
		row.add_child(details)

		var claim_button := Button.new()
		claim_button.custom_minimum_size = Vector2(138, 42)
		claim_button.add_theme_font_size_override("font_size", 13)
		var btn_tex: Texture2D = pill_dis_tex
		if bool(entry.get("claimed", false)):
			claim_button.text = "CLAIMED"
			claim_button.disabled = true
			claim_button.add_theme_color_override("font_disabled_color", Color(0.6, 0.64, 0.7, 1.0))
		elif bool(entry.get("completed", false)):
			claim_button.text = "CLAIM"
			claim_button.disabled = false
			btn_tex = pill_gold_tex
			claim_button.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
		else:
			claim_button.text = "IN PROGRESS"
			claim_button.disabled = true
			claim_button.add_theme_color_override("font_disabled_color", Color(0.65, 0.68, 0.74, 1.0))
		if btn_tex:
			var c_sb := StyleBoxTexture.new()
			c_sb.texture = btn_tex
			c_sb.texture_margin_left = 18.0
			c_sb.texture_margin_right = 18.0
			c_sb.texture_margin_top = 10.0
			c_sb.texture_margin_bottom = 10.0
			claim_button.add_theme_stylebox_override("normal", c_sb)
			claim_button.add_theme_stylebox_override("hover", c_sb)
			claim_button.add_theme_stylebox_override("pressed", c_sb)
			claim_button.add_theme_stylebox_override("disabled", c_sb)
		var entry_id: String = str(entry.get("id", ""))
		claim_button.pressed.connect(_on_progress_reward_claimed.bind(entry_id, is_achievement))
		row.add_child(claim_button)
		container.add_child(row)
	SafeAreaHelper.enable_touch_scroll_passthrough(container)

func _on_progress_reward_claimed(entry_id: String, is_achievement: bool) -> void:
	if not SaveManager:
		show_toast("Reward service is unavailable.")
		return

	# SaveManager is the authority: never show a success state unless its
	# guarded claim transaction confirms that the reward was granted.
	var claimed := false
	if is_achievement:
		claimed = SaveManager.claim_achievement_reward(entry_id)
	else:
		claimed = SaveManager.claim_daily_mission_reward(entry_id)

	if claimed:
		show_toast("Achievement reward claimed!" if is_achievement else "Daily mission reward claimed!")
	else:
		if AudioManager:
			AudioManager.play_sfx("ui_error")
		show_toast("Reward is no longer available. Refresh and try again.")

	_refresh_daily_missions()
	_refresh_achievements()

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= 1.0:
		_elapsed -= 1.0
		if SaveManager:
			SaveManager.refresh_daily_shop_state()
			remaining_seconds = SaveManager.get_seconds_until_daily_reset()
			if _daily_date_key != SaveManager.daily_shop_date_key:
				_daily_date_key = SaveManager.daily_shop_date_key
				_refresh_daily_offer_buttons()
				_refresh_daily_missions()
		else:
			remaining_seconds = maxi(0, remaining_seconds - 1)
		_update_timer_text()

func _update_timer_text() -> void:
	@warning_ignore("integer_division")
	var h := remaining_seconds / 3600
	@warning_ignore("integer_division")
	var m := (remaining_seconds % 3600) / 60
	var s := remaining_seconds % 60
	if timer_label:
		timer_label.text = "Refresh in %02d:%02d:%02d" % [h, m, s]
