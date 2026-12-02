class_name MainShellUI
extends Control

# Global Persistent HUD Chrome (Part 3.1)
# Manages TopResourceBar, BottomNavDock, and transitions between the 5 meta screens:
# Tab 0: ShopScreen (Screen D)
# Tab 1: HeroLoadoutScreen (Screen B: Characters | Gear | Runes)
# Tab 2: CampaignScreen (Screen A: Floating Diorama World Hub) [Default]
# Tab 3: CollectibleScreen (Screen C: Talent Cards & Artifacts)
# Tab 4: Events hub (dedicated event cards)

signal start_run_requested(floor_number: int)
signal screen_selected(tab_index: int)
signal settings_requested()

@onready var top_bar = $TopResourceBar
@onready var nav_dock = $BottomNavDock
@onready var screens_container = $ScreensContainer

@onready var screen_shop = $ScreensContainer/ShopScreen
@onready var screen_loadout = $ScreensContainer/HeroLoadoutScreen
@onready var screen_campaign = $ScreensContainer/CampaignScreen
@onready var screen_collectible = $ScreensContainer/CollectibleScreen
@onready var screen_sanctuary = $ScreensContainer.get_node_or_null("EventsScreen")

@onready var modal_energy: Control = get_node_or_null("EnergyReplenishModal")
@onready var modal_profile: Control = get_node_or_null("PlayerProfileModal")
@onready var modal_blacksmith: Control = get_node_or_null("BlacksmithModal")
@onready var modal_name_setup: PlayerNameSetupModal = get_node_or_null("PlayerNameSetupModal")

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

var current_tab: int = 2
var _tab_transition_tween: Tween = null

func _ready() -> void:
	_apply_safe_area()
	if not resized.is_connected(_apply_safe_area):
		resized.connect(_apply_safe_area)
	if not get_tree().root.size_changed.is_connected(_apply_safe_area):
		get_tree().root.size_changed.connect(_apply_safe_area)
	
	if nav_dock:
		nav_dock.tab_changed.connect(_on_tab_changed)
	if top_bar:
		top_bar.energy_clicked.connect(open_energy_modal)
		top_bar.avatar_clicked.connect(open_profile_modal)
		top_bar.gold_clicked.connect(func():
			if nav_dock: nav_dock.select_tab(0)
		)
		top_bar.gems_clicked.connect(func():
			if nav_dock: nav_dock.select_tab(0)
		)
	if screen_campaign:
		screen_campaign.start_run_requested.connect(func(floor_number: int):
			start_run_requested.emit(floor_number)
		)
		screen_campaign.camp_clicked.connect(func():
			if nav_dock: nav_dock.select_tab(1)
		)
		if screen_campaign.has_signal("daily_tasks_requested"):
			screen_campaign.daily_tasks_requested.connect(func():
				if nav_dock: nav_dock.select_tab(4)
				if screen_sanctuary and screen_sanctuary.has_method("focus_daily_missions"):
					screen_sanctuary.call_deferred("focus_daily_missions")
			)
		if screen_campaign.has_signal("insufficient_energy"):
			screen_campaign.insufficient_energy.connect(open_energy_modal)
		if screen_campaign.has_signal("settings_requested"):
			screen_campaign.settings_requested.connect(func(): settings_requested.emit())
	if screen_loadout:
		screen_loadout.character_changed.connect(func(_char_id):
			if top_bar: top_bar.refresh_display()
		)
		if screen_loadout.has_signal("blacksmith_requested"):
			screen_loadout.blacksmith_requested.connect(open_blacksmith_modal)
	if screen_shop:
		screen_shop.item_purchased.connect(func(_item_id):
			if top_bar: top_bar.refresh_display()
			if nav_dock: nav_dock.refresh_badges()
		)
	if modal_energy:
		modal_energy.energy_purchased.connect(func(_amount):
			if top_bar: top_bar.refresh_display()
			if nav_dock: nav_dock.refresh_badges()
		)
	if modal_profile:
		if modal_profile.has_signal("edit_name_requested"):
			modal_profile.edit_name_requested.connect(open_profile_name_editor)
		if modal_profile.has_signal("settings_requested"):
			modal_profile.settings_requested.connect(func():
				close_all_modals()
				settings_requested.emit()
			)
	if modal_name_setup:
		modal_name_setup.name_confirmed.connect(func(_name: String):
			open_profile_modal()
		)
		modal_name_setup.cancelled.connect(func():
			open_profile_modal()
		)
	if modal_blacksmith:
		modal_blacksmith.gear_upgraded.connect(func(_slot, _lvl):
			if top_bar: top_bar.refresh_display()
			if screen_loadout and screen_loadout.has_method("refresh_loadout"):
				screen_loadout.refresh_loadout()
		)
		if modal_blacksmith.has_signal("gear_purchased"):
			modal_blacksmith.gear_purchased.connect(func(_item_id):
				if top_bar: top_bar.refresh_display()
				if screen_loadout and screen_loadout.has_method("refresh_loadout"):
					screen_loadout.refresh_loadout()
			)
	if screen_sanctuary:
		SafeAreaHelperClass.enable_touch_scroll_passthrough(screen_sanctuary)
		if screen_sanctuary.has_signal("campaign_requested"):
			screen_sanctuary.campaign_requested.connect(func():
				if nav_dock: nav_dock.select_tab(2)
			)
		if screen_sanctuary.has_signal("missions_requested"):
			screen_sanctuary.missions_requested.connect(func():
				if nav_dock: nav_dock.select_tab(4)
				if screen_sanctuary.has_method("focus_daily_missions"):
					screen_sanctuary.call_deferred("focus_daily_missions")
			)
		if screen_sanctuary.has_signal("upgrades_changed"):
			screen_sanctuary.upgrades_changed.connect(func():
				if top_bar: top_bar.refresh_display()
				if nav_dock: nav_dock.refresh_badges()
			)
		if screen_sanctuary.has_signal("rewards_claimed"):
			screen_sanctuary.rewards_claimed.connect(func():
				if top_bar: top_bar.refresh_display()
				if nav_dock: nav_dock.refresh_badges()
			)
	if screen_collectible:
		SafeAreaHelperClass.enable_touch_scroll_passthrough(screen_collectible)
		var btn_art := screen_collectible.get_node_or_null("SubNav/PillToggle/HBox/BtnArtifact") as Button
		if btn_art and btn_art.disabled:
			btn_art.text = "Artifact · Soon"
	_switch_to_tab(current_tab)

func close_all_modals() -> void:
	for modal in [modal_energy, modal_profile, modal_blacksmith, modal_name_setup]:
		if is_instance_valid(modal):
			modal.visible = false
	if is_instance_valid(screen_loadout):
		for submodal_name in ["_info_modal", "_gear_detail_modal"]:
			var submodal = screen_loadout.get(submodal_name)
			if is_instance_valid(submodal) and submodal is Control:
				submodal.visible = false
	if is_instance_valid(screen_collectible) and screen_collectible.has_method("close_detail_modal"):
		screen_collectible.close_detail_modal()


## Handles back navigation inside the hub: closes open modals first, then returns to Campaign tab.
func handle_back_navigation() -> bool:
	if is_instance_valid(modal_name_setup) and modal_name_setup.visible:
		modal_name_setup.cancel_modal()
		return true
	for modal in [modal_energy, modal_profile, modal_blacksmith]:
		if is_instance_valid(modal) and modal.visible:
			modal.visible = false
			return true
	if is_instance_valid(screen_loadout):
		for submodal_name in ["_gear_detail_modal", "_info_modal"]:
			var submodal = screen_loadout.get(submodal_name)
			if is_instance_valid(submodal) and submodal is Control and submodal.visible:
				submodal.visible = false
				return true
	if is_instance_valid(screen_collectible) and screen_collectible.has_method("has_open_detail_modal") and screen_collectible.has_open_detail_modal():
		screen_collectible.close_detail_modal()
		return true
	if current_tab != 2:
		_switch_to_tab(2)
		return true
	return false

func open_energy_modal() -> void:
	close_all_modals()
	if modal_energy and modal_energy.has_method("open_modal"):
		modal_energy.open_modal()
	elif modal_energy:
		modal_energy.visible = true

func open_profile_modal() -> void:
	close_all_modals()
	if modal_profile and modal_profile.has_method("open_modal"):
		modal_profile.open_modal()
	elif modal_profile:
		modal_profile.visible = true

func open_profile_name_editor() -> void:
	close_all_modals()
	if not modal_name_setup:
		return
	var champion_name := ""
	if SaveManager:
		var champion = CharacterDatabase.get_character(SaveManager.active_character_id)
		if champion:
			champion_name = str(champion.name)
	modal_name_setup.open_modal(champion_name, true)

func open_blacksmith_modal() -> void:
	close_all_modals()
	if modal_blacksmith and modal_blacksmith.has_method("open_modal"):
		modal_blacksmith.open_modal()
	elif modal_blacksmith:
		modal_blacksmith.visible = true

func _on_tab_changed(tab_idx: int) -> void:
	_switch_to_tab(tab_idx)

func _switch_to_tab(tab_idx: int) -> void:
	if tab_idx < 0 or tab_idx > 4:
		push_warning("MainShellUI ignored invalid tab index: %d" % tab_idx)
		return
	close_all_modals()
	current_tab = tab_idx
	if nav_dock:
		nav_dock.set_selected_tab(tab_idx)
	_set_active_tab_screen(tab_idx)
	if top_bar:
		top_bar.refresh_display()
	screen_selected.emit(tab_idx)

# Keep hub navigation mutually exclusive: exactly one registered tab screen is visible.
func _set_active_tab_screen(tab_idx: int) -> void:
	var tab_screens: Array = [
		screen_shop,
		screen_loadout,
		screen_campaign,
		screen_collectible,
		screen_sanctuary
	]
	if is_instance_valid(_tab_transition_tween) and _tab_transition_tween.is_running():
		_tab_transition_tween.kill()
	var incoming: Control = null
	for index in range(tab_screens.size()):
		var screen := tab_screens[index] as Control
		if not is_instance_valid(screen):
			continue
		if index == tab_idx:
			incoming = screen
			screen.visible = true
			screen.modulate.a = 0.0
		else:
			screen.visible = false
			screen.modulate.a = 1.0
	if incoming:
		_tab_transition_tween = create_tween()
		_tab_transition_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tab_transition_tween.tween_property(incoming, "modulate:a", 1.0, 0.14)

func _apply_safe_area() -> void:
	var viewport_size := size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = Vector2(720.0, 1280.0)
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(viewport_size)
	var top_inset: float = float(safe.get("top", 44.0))
	var bot_inset: float = float(safe.get("bottom", 24.0))
	var left_inset: float = float(safe.get("left", 12.0))
	var right_inset: float = float(safe.get("right", 12.0))
	var chrome_scale := clampf(minf(viewport_size.x / 720.0, viewport_size.y / 1280.0), 0.74, 1.04)
	var top_bar_height := clampf(106.0 * chrome_scale, 82.0, 112.0)
	var nav_height := clampf(102.0 * chrome_scale, 76.0, 108.0)

	var top_safe_bg := get_node_or_null("TopSafeBackdrop") as Control
	if top_safe_bg:
		top_safe_bg.offset_top = 0.0
		top_safe_bg.offset_bottom = top_inset + top_bar_height
	var bot_safe_bg := get_node_or_null("BottomSafeBackdrop") as Control
	if bot_safe_bg:
		bot_safe_bg.offset_top = -(bot_inset + nav_height)
		bot_safe_bg.offset_bottom = 0.0

	if top_bar:
		top_bar.custom_minimum_size.y = top_bar_height
		top_bar.offset_top = top_inset
		top_bar.offset_bottom = top_inset + top_bar_height
		top_bar.offset_left = left_inset
		top_bar.offset_right = -right_inset

	if nav_dock:
		nav_dock.custom_minimum_size.y = nav_height
		nav_dock.offset_bottom = -bot_inset
		nav_dock.offset_top = -bot_inset - nav_height
		nav_dock.offset_left = left_inset
		nav_dock.offset_right = -right_inset

	if screens_container:
		screens_container.offset_top = top_inset + top_bar_height
		screens_container.offset_bottom = -(bot_inset + nav_height)
		screens_container.offset_left = left_inset
		screens_container.offset_right = -right_inset
