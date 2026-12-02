class_name CampaignScreen
extends Control

# Campaign World Hub (Screen A - Ref Image 2)
# Features 2.5D floating diorama island, chapter shield, difficulty selector,
# real daily-task navigation, patrol rewards, and primary Start (x5 Energy) CTA.

signal start_run_requested(floor_number: int)
signal insufficient_energy()
signal difficulty_changed(diff_name: String)
signal hunt_clicked()
signal camp_clicked()
signal daily_tasks_requested()
signal settings_requested()

@onready var island_container: Control = $IslandStage/DioramaIsland
@onready var chapter_label: Label = $IslandStage/ChapterHeader/FloorSelectorRow/ChapterShield/ChapterLabel
@onready var start_button: Button = $BottomControls/MainActionRow/StartButton
@onready var previous_floor_button: Button = $IslandStage/ChapterHeader/FloorSelectorRow/PreviousFloorButton
@onready var next_floor_button: Button = $IslandStage/ChapterHeader/FloorSelectorRow/NextFloorButton
@onready var floor_progress_label: Label = $IslandStage/ChapterHeader/FloorProgressLabel

# Event Carousel
@onready var banner_trophy: Label = $TopBannerSection/EventBanner/HBox/Trophy
@onready var banner_title: Label = $TopBannerSection/EventBanner/HBox/VBox/Title
@onready var banner_subtitle: Label = $TopBannerSection/EventBanner/HBox/VBox/Subtitle
@onready var banner_dots: Label = $TopBannerSection/EventBanner/HBox.get_node_or_null("Dots")
@onready var banner_btn: Button = $TopBannerSection/EventBanner.get_node_or_null("BannerBtn")

# Difficulty Selector
@onready var btn_diff_normal: Button = $IslandStage/ChapterHeader.get_node_or_null("DifficultyHBox/BtnNormal")
@onready var btn_diff_hard: Button = $IslandStage/ChapterHeader.get_node_or_null("DifficultyHBox/BtnHard")
@onready var btn_diff_torment: Button = $IslandStage/ChapterHeader.get_node_or_null("DifficultyHBox/BtnTorment")

# Sidebars
@onready var btn_privilege: Button = $LeftSidebar/PrivilegeBtn
@onready var btn_great_value: Button = $LeftSidebar/GreatValueBtn
@onready var btn_rankings: Button = $LeftSidebar/RankingsBtn
@onready var btn_tasks: Button = $RightSidebar/TasksBtn
@onready var btn_friends: Button = $RightSidebar/FriendsBtn
@onready var btn_topup: Button = $RightSidebar/TopUpBtn

var _t: float = 0.0
var _diorama_base_y: float = 152.0
const FLOOR_NAMES: Array[String] = [
	"Abyssal Ruins",
	"Ember Catacombs",
	"Frostbound Crypt",
	"Blighted Sanctum",
	"Crimson Throne"
]
var selected_floor: int = 1
var _toast_label: Label = null


func _ready() -> void:
	if start_button:
		start_button.pressed.connect(_on_start_pressed)
	if previous_floor_button:
		previous_floor_button.pressed.connect(func(): _select_floor(selected_floor - 1))
	if next_floor_button:
		next_floor_button.pressed.connect(func(): _select_floor(selected_floor + 1))
	if SaveManager and SaveManager.has_signal("profile_changed"):
		SaveManager.profile_changed.connect(_refresh_campaign_progress)
	visibility_changed.connect(func():
		if visible:
			_refresh_campaign_progress()
	)
	
	var btn_hunt := $BottomControls/QuickAccessRow/HuntBtn as Button
	if btn_hunt: btn_hunt.pressed.connect(_on_hunt_pressed)
	
	var btn_chest := $BottomControls/QuickAccessRow/ChestBtn as Button
	if btn_chest:
		btn_chest.visible = false
		btn_chest.disabled = true

	var btn_guild := $BottomControls/QuickAccessRow/GuildBtn as Button
	if btn_guild:
		btn_guild.visible = false
		btn_guild.disabled = true

	var hunt_button := $BottomControls/QuickAccessRow/HuntBtn as Button
	if hunt_button:
		hunt_button.text = "Patrol Rewards"

	var chat_ticker := get_node_or_null("BottomControls/ChatTicker") as Control
	if chat_ticker:
		chat_ticker.visible = false

	var rumble_button := get_node_or_null("BottomControls/MainActionRow/RumbleBtn") as Button
	if rumble_button:
		rumble_button.visible = false
		rumble_button.disabled = true
	
	var btn_camp := $BottomControls/MainActionRow/CampBtn as Button
	if btn_camp: btn_camp.pressed.connect(func():
		if AudioManager: AudioManager.play_sfx("ui_click")
		camp_clicked.emit()
	)
	
	_nest_difficulty_buttons_in_scroll()
	_style_floor_selector_buttons()
	selected_floor = _get_highest_unlocked_floor()
	_setup_difficulty_buttons()
	_setup_event_banner()
	_refresh_campaign_progress()
	_setup_sidebar_buttons()
	_setup_toast_label()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	visibility_changed.connect(func():
		if visible:
			_apply_responsive_layout()
	)

func _style_floor_selector_buttons() -> void:
	var norm_sb := StyleBoxFlat.new()
	norm_sb.bg_color = Color(0.09, 0.11, 0.18, 0.94)
	norm_sb.border_color = Color(0.76, 0.62, 0.28, 0.9)
	norm_sb.set_border_width_all(2)
	norm_sb.set_corner_radius_all(10)
	var dis_sb := StyleBoxFlat.new()
	dis_sb.bg_color = Color(0.06, 0.07, 0.11, 0.65)
	dis_sb.border_color = Color(0.25, 0.28, 0.36, 0.45)
	dis_sb.set_border_width_all(1)
	dis_sb.set_corner_radius_all(10)
	for btn in [previous_floor_button, next_floor_button]:
		if btn:
			btn.add_theme_stylebox_override("normal", norm_sb)
			btn.add_theme_stylebox_override("hover", norm_sb)
			btn.add_theme_stylebox_override("pressed", norm_sb)
			btn.add_theme_stylebox_override("disabled", dis_sb)
			btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.48, 1.0))
			btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.45, 0.55, 0.5))

func _nest_difficulty_buttons_in_scroll() -> void:
	var scroll_bg := get_node_or_null("IslandStage/ChapterHeader/DifficultyScrollBg") as PanelContainer
	var diff_hbox := get_node_or_null("IslandStage/ChapterHeader/DifficultyHBox") as HBoxContainer
	if scroll_bg and diff_hbox and diff_hbox.get_parent() != scroll_bg:
		diff_hbox.get_parent().remove_child(diff_hbox)
		scroll_bg.add_child(diff_hbox)

func _get_highest_unlocked_floor() -> int:
	return maxi(1, int(SaveManager.highest_floor_unlocked)) if SaveManager else 1


func _select_floor(floor_number: int) -> void:
	var next_floor := clampi(floor_number, 1, _get_highest_unlocked_floor())
	if next_floor == selected_floor:
		return
	selected_floor = next_floor
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	_refresh_campaign_progress()


func _refresh_campaign_progress() -> void:
	selected_floor = clampi(selected_floor, 1, _get_highest_unlocked_floor())
	var floor_index := posmod(selected_floor - 1, FLOOR_NAMES.size())
	var floor_name := FLOOR_NAMES[floor_index]
	if chapter_label:
		chapter_label.text = "FLOOR %02d  •  %s" % [selected_floor, floor_name.to_upper()]
	if floor_progress_label:
		floor_progress_label.text = "5 STAGES  •  BOSS AT FINAL GATE  •  COST: 5 ⚡"
	if banner_title:
		banner_title.text = "TOWER EXPEDITION  •  FLOOR %02d" % selected_floor
	if banner_subtitle:
		banner_subtitle.text = "Ascend %s. Clear four encounters and defeat the floor guardian." % floor_name
	if start_button:
		start_button.text = "START  •  FLOOR %02d" % selected_floor
	if previous_floor_button:
		previous_floor_button.disabled = selected_floor <= 1
	if next_floor_button:
		next_floor_button.disabled = selected_floor >= _get_highest_unlocked_floor()
	_refresh_stars_display()


func _refresh_stars_display() -> void:
	var stars_count: int = int(SaveManager.chapter_stars.get(selected_floor, 0)) if SaveManager else 0
	var gold_star := TextureLoader.get_texture("res://assets/art/ui_campaign/star_gold_single.png")
	if not gold_star:
		gold_star = TextureLoader.get_texture("res://assets/art/ui_campaign/star_gold.png")
	for i in range(1, 4):
		var star_node := get_node_or_null("IslandStage/ChapterHeader/StarsIcons/Star%d" % i) as TextureRect
		if star_node:
			var earned := i <= stars_count
			star_node.texture = gold_star
			star_node.modulate = Color(1.0, 1.0, 1.0, 1.0) if earned else Color(0.42, 0.45, 0.54, 0.65)

func _setup_difficulty_buttons() -> void:
	if btn_diff_normal:
		btn_diff_normal.pressed.connect(func(): _select_difficulty("normal"))
	if btn_diff_hard:
		btn_diff_hard.pressed.connect(func(): _select_difficulty("hard"))
	if btn_diff_torment:
		btn_diff_torment.pressed.connect(func(): _select_difficulty("torment"))
		
	var active_diff := SaveManager.difficulty if SaveManager else "normal"
	_update_difficulty_visuals(active_diff)

func _select_difficulty(diff: String) -> void:
	if AudioManager: AudioManager.play_sfx("ui_click")
	if SaveManager:
		SaveManager.set_difficulty(diff)
	_update_difficulty_visuals(diff)
	
	var enemy_hp_mult := 1.0
	var enemy_damage_mult := 1.0
	if diff == "hard":
		enemy_hp_mult = 1.5
		enemy_damage_mult = 1.25
	elif diff == "torment":
		enemy_hp_mult = 2.0
		enemy_damage_mult = 1.5
	show_toast("⚔ %s — Enemy HP x%.1f · Damage x%.2f" % [diff.capitalize(), enemy_hp_mult, enemy_damage_mult])
	difficulty_changed.emit(diff)

func _update_difficulty_visuals(active_diff: String) -> void:
	var active_col := Color(1.0, 0.94, 0.65, 1.0)
	var inactive_col := Color(0.75, 0.78, 0.85, 0.85)
	var diff_active_tex := TextureLoader.get_texture("res://assets/art/ui_campaign/diff_pill_active.png")
	var diff_idle_tex := TextureLoader.get_texture("res://assets/art/ui_campaign/diff_pill_idle.png")
	var active_sb: StyleBox
	if diff_active_tex:
		var sbt := StyleBoxTexture.new()
		sbt.texture = diff_active_tex
		sbt.texture_margin_left = 14.0
		sbt.texture_margin_right = 14.0
		sbt.texture_margin_top = 8.0
		sbt.texture_margin_bottom = 8.0
		active_sb = sbt
	else:
		var sbf := StyleBoxFlat.new()
		sbf.bg_color = Color(0.45, 0.34, 0.14, 0.92)
		sbf.border_color = Color(0.92, 0.76, 0.36, 0.98)
		sbf.set_border_width_all(2)
		sbf.set_corner_radius_all(18)
		active_sb = sbf
	var inactive_sb: StyleBox
	if diff_idle_tex:
		var sbi := StyleBoxTexture.new()
		sbi.texture = diff_idle_tex
		sbi.texture_margin_left = 14.0
		sbi.texture_margin_right = 14.0
		sbi.texture_margin_top = 8.0
		sbi.texture_margin_bottom = 8.0
		inactive_sb = sbi
	else:
		inactive_sb = StyleBoxEmpty.new()

	var pairs := [
		[btn_diff_normal, "normal"],
		[btn_diff_hard, "hard"],
		[btn_diff_torment, "torment"]
	]
	for pair in pairs:
		var btn: Button = pair[0]
		var diff_id: String = pair[1]
		if not btn:
			continue
		var is_act := (active_diff == diff_id)
		btn.add_theme_color_override("font_color", active_col if is_act else inactive_col)
		btn.add_theme_color_override("font_hover_color", active_col)
		var sb: StyleBox = active_sb if is_act else inactive_sb
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)

func _setup_event_banner() -> void:
	if banner_trophy:
		banner_trophy.text = "🏰"
	if banner_title:
		banner_title.text = "Tower Expedition"
	if banner_subtitle:
		banner_subtitle.text = "Clear five levels, defeat Lord Malakar, and unlock the next floor."
	if banner_dots:
		banner_dots.visible = false
	if banner_btn:
		banner_btn.visible = false

func _setup_sidebar_buttons() -> void:
	var left_sidebar := get_node_or_null("LeftSidebar") as Control
	if left_sidebar:
		left_sidebar.visible = false
	for placeholder in [btn_privilege, btn_great_value, btn_rankings, btn_friends]:
		if placeholder:
			placeholder.visible = false
			placeholder.disabled = true
	if btn_tasks:
		btn_tasks.tooltip_text = "Open daily missions and achievements"
		_ensure_sidebar_caption(btn_tasks, "HUNTS")
		btn_tasks.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			daily_tasks_requested.emit()
		)
	if btn_topup:
		btn_topup.tooltip_text = "Open Shop Treasury and Daily Deals"
		_ensure_sidebar_caption(btn_topup, "SHOP")
		btn_topup.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			var shell = get_parent().get_parent() if get_parent() else null
			if shell and "nav_dock" in shell and shell.nav_dock:
				shell.nav_dock.select_tab(0)
			else:
				show_toast("💎 Opening Shop Treasury...")
		)
	var right_sidebar := get_node_or_null("RightSidebar") as Control
	if right_sidebar and not right_sidebar.get_node_or_null("SettingsBtn"):
		var settings_btn := Button.new()
		settings_btn.name = "SettingsBtn"
		settings_btn.text = "⚙ MENU"
		settings_btn.tooltip_text = "Audio settings and Main Menu"
		settings_btn.custom_minimum_size = Vector2(96, 48)
		settings_btn.add_theme_font_size_override("font_size", 14)
		settings_btn.add_theme_color_override("font_color", Color(0.95, 0.9, 0.72, 1.0))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.12, 0.20, 0.92)
		sb.border_color = Color(0.55, 0.50, 0.72, 0.85)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(10)
		settings_btn.add_theme_stylebox_override("normal", sb)
		settings_btn.add_theme_stylebox_override("hover", sb)
		settings_btn.add_theme_stylebox_override("pressed", sb)
		settings_btn.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			settings_requested.emit()
		)
		right_sidebar.add_child(settings_btn)

func _setup_toast_label() -> void:
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(320, 44)
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_label.offset_left = -200.0
	_toast_label.offset_right = 200.0
	_toast_label.offset_top = -188.0
	_toast_label.offset_bottom = -142.0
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
	var avail_h := avail.y
	var compact_h := avail_h < 760.0
	var compact_w := avail_w < 600.0

	var gap := clampf(avail_h * 0.012, 6.0, 14.0)
	var banner_h := clampf(avail_h * 0.11, 74.0, 108.0)
	var bottom_h := clampf(avail_h * 0.145, 108.0, 140.0)

	var top_banner := get_node_or_null("TopBannerSection") as Control
	if top_banner:
		var side_pad := clampf(avail_w * 0.015, 8.0, 24.0)
		var max_banner_w := minf(avail_w - side_pad * 2.0, 780.0)
		var margin_x := (avail_w - max_banner_w) * 0.5
		top_banner.custom_minimum_size.y = banner_h
		top_banner.offset_left = margin_x
		top_banner.offset_right = -margin_x
		top_banner.offset_top = 4.0
		top_banner.offset_bottom = 4.0 + banner_h
	if banner_title:
		banner_title.add_theme_font_size_override("font_size", 18 if (compact_h or compact_w) else 21)
	if banner_subtitle:
		banner_subtitle.add_theme_font_size_override("font_size", 12 if (compact_h or compact_w) else 14)

	var bottom_controls := get_node_or_null("BottomControls") as Control
	if bottom_controls:
		bottom_controls.offset_left = 12.0
		bottom_controls.offset_right = -12.0
		bottom_controls.offset_bottom = -6.0
		bottom_controls.offset_top = -6.0 - bottom_h
		bottom_controls.add_theme_constant_override("separation", 6 if compact_h else 10)

	var btn_hunt := get_node_or_null("BottomControls/QuickAccessRow/HuntBtn") as Button
	if btn_hunt:
		btn_hunt.custom_minimum_size = Vector2(clampf(avail_w * 0.34, 170.0, 240.0), 40.0 if compact_h else 46.0)
		btn_hunt.add_theme_font_size_override("font_size", 15 if compact_h else 17)

	var btn_camp := get_node_or_null("BottomControls/MainActionRow/CampBtn") as Button
	if btn_camp:
		btn_camp.custom_minimum_size = Vector2(clampf(avail_w * 0.26, 120.0, 190.0), 52.0 if compact_h else 62.0)
		btn_camp.add_theme_font_size_override("font_size", 18 if compact_h else 20)
	if start_button:
		start_button.custom_minimum_size = Vector2(clampf(avail_w * 0.45, 200.0, 320.0), 54.0 if compact_h else 64.0)
		start_button.add_theme_font_size_override("font_size", 21 if (compact_h or compact_w) else 24)

	var stage_top := 4.0 + banner_h + gap
	var stage_bottom_margin := bottom_h + gap + 6.0
	var stage_h := maxf(240.0, avail_h - stage_top - stage_bottom_margin)
	var header_h := clampf(stage_h * 0.25, 132.0, 174.0)

	var island_stage := get_node_or_null("IslandStage") as Control
	if island_stage:
		island_stage.offset_top = stage_top
		island_stage.offset_bottom = -stage_bottom_margin

	var chapter_header := get_node_or_null("IslandStage/ChapterHeader") as Control
	var actual_header_h := header_h
	if chapter_header:
		chapter_header.offset_top = 0.0
		chapter_header.offset_bottom = header_h

	var shield := get_node_or_null("IslandStage/ChapterHeader/FloorSelectorRow/ChapterShield") as Control
	if shield:
		shield.custom_minimum_size = Vector2(clampf(avail_w - 136.0, 230.0, 500.0), 48.0 if compact_h else 56.0)
	if chapter_label:
		chapter_label.add_theme_font_size_override("font_size", 16 if (compact_w or compact_h) else 19)

	var diff_bg := get_node_or_null("IslandStage/ChapterHeader/DifficultyScrollBg") as Control
	var diff_w := clampf(avail_w - 40.0, 290.0, 460.0)
	if diff_bg:
		diff_bg.custom_minimum_size = Vector2(diff_w, 42.0 if compact_h else 46.0)
	var diff_hbox := get_node_or_null("IslandStage/ChapterHeader/DifficultyScrollBg/DifficultyHBox") as Control
	if not diff_hbox:
		diff_hbox = get_node_or_null("IslandStage/ChapterHeader/DifficultyHBox") as Control
	if diff_hbox:
		diff_hbox.custom_minimum_size = Vector2(diff_w - 20.0, 38.0 if compact_h else 42.0)
	for diff_btn in [btn_diff_normal, btn_diff_hard, btn_diff_torment]:
		if diff_btn:
			diff_btn.custom_minimum_size = Vector2(0, 34.0 if compact_h else 38.0)
			diff_btn.add_theme_font_size_override("font_size", 14 if compact_w else 16)

	if chapter_header:
		actual_header_h = maxf(header_h, chapter_header.get_combined_minimum_size().y)
		chapter_header.offset_bottom = actual_header_h

	var right_sidebar := get_node_or_null("RightSidebar") as Control
	var sidebar_btn_sz := 58.0 if (compact_h or compact_w) else 70.0
	if right_sidebar:
		right_sidebar.offset_top = stage_top + actual_header_h + 8.0
		right_sidebar.offset_bottom = -stage_bottom_margin
		right_sidebar.offset_right = -10.0
		right_sidebar.offset_left = -(10.0 + maxf(sidebar_btn_sz, 88.0))
	for sbtn in [btn_tasks, btn_topup]:
		if sbtn:
			sbtn.custom_minimum_size = Vector2(sidebar_btn_sz, sidebar_btn_sz)
	var settings_btn := get_node_or_null("RightSidebar/SettingsBtn") as Button
	if settings_btn:
		settings_btn.custom_minimum_size = Vector2(maxf(sidebar_btn_sz, 82.0), 42.0 if compact_h else 46.0)

	if island_container:
		_diorama_base_y = actual_header_h + 6.0
		var sidebar_reserve := maxf(sidebar_btn_sz, 88.0) + 18.0
		island_container.offset_top = _diorama_base_y
		island_container.offset_bottom = -4.0
		island_container.offset_left = clampf(sidebar_reserve * 0.45, 16.0, 48.0) if avail_w >= 620.0 else 10.0
		island_container.offset_right = -sidebar_reserve

	if _toast_label:
		var toast_half := clampf((avail_w - 40.0) * 0.5, 130.0, 230.0)
		_toast_label.offset_left = -toast_half
		_toast_label.offset_right = toast_half
		_toast_label.offset_bottom = -(bottom_h + 12.0)
		_toast_label.offset_top = -(bottom_h + 58.0)

func _ensure_sidebar_caption(btn: Button, caption_text: String) -> void:
	if not btn or btn.get_node_or_null("CaptionTag"):
		return
	var lbl := Label.new()
	lbl.name = "CaptionTag"
	lbl.text = caption_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	lbl.offset_top = -18.0
	lbl.offset_bottom = 0.0
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56, 1.0))
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	lbl.add_theme_constant_override("shadow_outline_size", 2)
	btn.add_child(lbl)

func show_toast(text: String) -> void:
	if not _toast_label: return
	_toast_label.text = text
	_toast_label.visible = true
	_toast_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(_toast_label, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): _toast_label.visible = false)

func _on_start_pressed() -> void:
	# A run must never launch for free when the profile service is unavailable.
	if not SaveManager:
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Profile unavailable. Please try again.")
		return

	# Revalidate progression at the point of launch; the selected floor can become
	# locked if profile state changes while this screen remains open.
	var highest_unlocked := _get_highest_unlocked_floor()
	if selected_floor < 1 or selected_floor > highest_unlocked:
		selected_floor = clampi(selected_floor, 1, highest_unlocked)
		_refresh_campaign_progress()
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("That floor is still sealed.")
		return

	# spend_energy performs the authoritative balance check and deduction.
	# Do not emit the launch request unless the transaction succeeds.
	if not SaveManager.spend_energy(5):
		if AudioManager: AudioManager.play_sfx("ui_error")
		show_toast("Not enough Energy! Need 5 ⚡ (Have %d)" % SaveManager.energy)
		insufficient_energy.emit()
		return

	if AudioManager: AudioManager.play_sfx("ui_click")
	start_run_requested.emit(selected_floor)

func _on_hunt_pressed() -> void:
	if not SaveManager:
		show_toast("Patrol rewards are unavailable.")
		return
	var claimed: Dictionary = SaveManager.claim_patrol_rewards()
	if not bool(claimed.get("ready", false)):
		var remaining: int = int(claimed.get("seconds_remaining", 0))
		@warning_ignore("integer_division")
		var hours: int = remaining / 3600
		@warning_ignore("integer_division")
		var minutes: int = (remaining % 3600) / 60
		show_toast("Patrol rewards ready in %02d:%02d" % [hours, minutes])
		return
	if AudioManager: AudioManager.play_sfx("shop_buy")
	show_toast("🏆 Patrol Rewards Claimed! +%d Gold" % int(claimed.get("gold", 0)))
	hunt_clicked.emit()

func _process(delta: float) -> void:
	_t += delta
	if island_container:
		island_container.position.y = _diorama_base_y + sin(_t * 1.5) * 5.0
