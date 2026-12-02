extends Node

# Phase 4 Navigation & Complete UI Redesign Automated Test Suite

var passed: int = 0
var failed: int = 0

func _ready() -> void:
	print("\n==================================================")
	print("  RUNNING PHASE 4 NAVIGATION & UI TEST SUITE")
	print("==================================================\n")
	
	await test_top_resource_bar_reactivity()
	await test_bottom_nav_dock_tabs_and_badges()
	await test_main_shell_orchestration()
	await test_campaign_screen_features()
	await test_hero_loadout_subtabs_and_progression()
	await test_shop_screen_atomic_purchases()
	await test_modals_functionality()
	await test_pause_inventory_interaction()
	await test_back_navigation_and_screen_leave_flows()
	await test_responsive_menu_navigation_and_name_setup()
	await test_adaptive_fullscreen_layout_matrix()
	await test_repeated_run_lifecycle_stability()
	await test_mobile_lifecycle_and_back_handling()
	await test_scroll_passthrough_hitboxes_and_hero_stage()
	await test_ui_wiring_and_redesign_fixes()
	
	print("\n==================================================")
	print("  PHASE 4 TEST RESULTS: %d PASSED, %d FAILED" % [passed, failed])
	print("==================================================\n")
	
	if failed == 0:
		print("SUCCESS: All Phase 4 Navigation & UI tests passed successfully!\n")
	else:
		printerr("FAILURE: %d Phase 4 tests failed!\n" % failed)
		
	await get_tree().process_frame
	get_tree().quit(0 if failed == 0 else 1)

func assert_test(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] " + msg)
	else:
		failed += 1
		printerr("  [FAIL] " + msg)

# ---------------------------------------------------------------------
# 1. TopResourceBar Reactivity & Signals
# ---------------------------------------------------------------------
func test_top_resource_bar_reactivity() -> void:
	print("--- 1. TopResourceBar Reactivity & Signals ---")
	var scene := load("res://scenes/ui/top_resource_bar.tscn") as PackedScene
	assert_test(scene != null, "TopResourceBar scene loads cleanly")
	var bar = scene.instantiate()
	add_child(bar)
	await get_tree().process_frame
	
	# Initial display check
	assert_test(bar.energy_label != null, "Energy label exists in top bar")
	assert_test(bar.gold_label != null, "Gold label exists in top bar")
	assert_test(bar.gems_label != null, "Gems label exists in top bar")
	
	# Reactive update test
	SaveManager.profile_gold = 12500
	SaveManager.gold_changed.emit(12500)
	bar.refresh_display()
	assert_test(bar.gold_label.text == "12,500", "Gold label reflects SaveManager change (12,500)")
	
	SaveManager.energy = 38
	SaveManager.max_energy = 50
	SaveManager.energy_changed.emit(38, 50)
	bar.refresh_display()
	assert_test(bar.energy_label.text == "38/50", "Energy label reflects SaveManager change (38/50)")
	
	# Click signals
	var avatar_res := {"fired": false}
	bar.avatar_clicked.connect(func(): avatar_res.fired = true)
	var avatar_btn := bar.get_node_or_null("HeaderContent/LeftCluster/AvatarAnchor/AvatarBtn") as Button
	if avatar_btn:
		avatar_btn.pressed.emit()
	assert_test(avatar_res.fired, "Avatar click signal fires cleanly")
	
	var energy_res := {"fired": false}
	bar.energy_clicked.connect(func(): energy_res.fired = true)
	var energy_btn := bar.get_node_or_null("HeaderContent/RightCluster/EnergyPill/HBox/PlusBtn") as Button
	if energy_btn:
		energy_btn.pressed.emit()
	assert_test(energy_res.fired, "Energy '+' click signal fires cleanly")
	
	bar.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 2. BottomNavDock Tabs & Badges
# ---------------------------------------------------------------------
func test_bottom_nav_dock_tabs_and_badges() -> void:
	print("--- 2. BottomNavDock Tabs & Badges ---")
	var scene := load("res://scenes/ui/bottom_nav_dock.tscn") as PackedScene
	var dock = scene.instantiate()
	add_child(dock)
	await get_tree().process_frame
	
	assert_test(dock.tab_buttons.size() == 5, "Dock defines exactly 5 tab buttons")
	assert_test(dock.current_tab == 2, "Default active tab is Campaign (Index 2)")
	
	var dock_res := {"tab": -1}
	dock.tab_changed.connect(func(idx): dock_res.tab = idx)
	dock.select_tab(0)
	assert_test(dock_res.tab == 0 and dock.current_tab == 0, "Switched to Shop tab (Index 0)")
	assert_test(dock.tab_labels[0].get_theme_font_size("font_size") == 20, "Active tab label size is 20px")
	assert_test(dock.tab_labels[2].get_theme_font_size("font_size") == 17, "Inactive tab label size is 17px")
	
	# Badge tests
	SaveManager.daily_mission_progress.clear()
	SaveManager.daily_mission_claimed.clear()
	SaveManager.daily_free_energy_claim_date = ""
	SaveManager.daily_free_energy_claimed = false
	dock.refresh_badges()
	assert_test(dock.badge_shop.visible, "Shop badge visible when free energy is unclaimed")
	
	SaveManager.daily_free_energy_claim_date = SaveManager._get_local_date_key()
	SaveManager.daily_free_energy_claimed = true
	dock.refresh_badges()
	assert_test(not dock.badge_shop.visible, "Shop badge hidden when free energy is claimed")
	
	dock.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 3. MainShell Orchestration & Transitions
# ---------------------------------------------------------------------
func test_main_shell_orchestration() -> void:
	print("--- 3. MainShell Orchestration & Modals ---")
	var scene := load("res://scenes/main/main_shell.tscn") as PackedScene
	var shell = scene.instantiate()
	add_child(shell)
	await get_tree().process_frame
	
	assert_test(shell.screen_campaign != null and shell.screen_campaign.visible, "MainShell defaults to Campaign screen visible")
	assert_test(shell.screen_shop != null and not shell.screen_shop.visible, "Shop screen hidden by default")
	assert_test(shell.screen_loadout != null and not shell.screen_loadout.visible, "Loadout screen hidden by default")
	assert_test(shell.screen_sanctuary != null and not shell.screen_sanctuary.visible, "Events screen exists and is hidden on Campaign")
	shell.nav_dock.select_tab(4)
	await get_tree().process_frame
	assert_test(shell.screen_sanctuary.visible, "Events tab opens dedicated Events page")
	assert_test(shell.screen_sanctuary.get_node("ScrollContainer/Content/EventsTitle").text == "ABYSSAL EVENTS", "Events page no longer displays champion selection")
	shell.nav_dock.select_tab(2)
	await get_tree().process_frame

	# Daily tasks shortcut opens the Daily Hunts panel inside EventsScreen (tab 4).
	shell.screen_campaign.btn_tasks.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_test(shell.current_tab == 4 and shell.screen_sanctuary.visible, "Campaign daily-tasks shortcut opens the Events screen")
	assert_test((shell.screen_sanctuary.get_node("ScrollContainer") as ScrollContainer).scroll_vertical > 0, "Daily-tasks shortcut scrolls to the Daily Hunts panel on EventsScreen")
	
	# Switch to tab 1 (HeroLoadout)
	shell.nav_dock.select_tab(1)
	await get_tree().process_frame
	assert_test(shell.screen_loadout.visible, "HeroLoadout screen visible after tab 1 select")
	assert_test(not shell.screen_campaign.visible, "Campaign screen hidden after tab 1 select")
	
	# Modals instantiation
	assert_test(shell.modal_energy != null, "EnergyReplenishModal instantiated under MainShell")
	assert_test(shell.modal_profile != null, "PlayerProfileModal instantiated under MainShell")
	assert_test(shell.modal_blacksmith != null, "BlacksmithModal instantiated under MainShell")
	
	# Modal triggers
	shell.open_energy_modal()
	assert_test(shell.modal_energy.visible, "EnergyReplenishModal opened via open_energy_modal()")
	shell.modal_energy.visible = false
	
	shell.open_profile_modal()
	assert_test(shell.modal_profile.visible, "PlayerProfileModal opened via open_profile_modal()")
	shell.modal_profile.visible = false
	
	shell.open_blacksmith_modal()
	assert_test(shell.modal_blacksmith.visible, "BlacksmithModal opened via open_blacksmith_modal()")
	assert_test(not shell.modal_energy.visible and not shell.modal_profile.visible, "Opening Blacksmith closes every other modal")

	# Every hub tab must expose one and only one root screen.
	var hub_screens: Array = [
		shell.screen_shop,
		shell.screen_loadout,
		shell.screen_campaign,
		shell.screen_collectible,
		shell.screen_sanctuary
	]
	for tab_index in range(hub_screens.size()):
		shell._switch_to_tab(tab_index)
		await get_tree().process_frame
		var visible_count := 0
		for screen in hub_screens:
			if is_instance_valid(screen) and screen.visible:
				visible_count += 1
		assert_test(visible_count == 1 and hub_screens[tab_index].visible, "Hub tab %d displays exactly one root screen" % tab_index)
		assert_test(not shell.modal_energy.visible and not shell.modal_profile.visible and not shell.modal_blacksmith.visible, "Changing to hub tab %d closes all modals" % tab_index)

	var active_tab_before_invalid: int = int(shell.current_tab)
	shell._switch_to_tab(99)
	assert_test(shell.current_tab == active_tab_before_invalid, "Invalid hub tab index leaves the active screen unchanged")
	
	shell.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 4. CampaignScreen Features & Difficulty
# ---------------------------------------------------------------------
func test_campaign_screen_features() -> void:
	print("--- 4. CampaignScreen Features & Difficulty ---")
	var scene := load("res://scenes/campaign/campaign_screen.tscn") as PackedScene
	var camp = scene.instantiate()
	add_child(camp)
	await get_tree().process_frame
	
	# Campaign hub shows only real, implemented actions.
	assert_test(camp.banner_title.text.to_upper().begins_with("TOWER EXPEDITION"), "Campaign banner describes the actual tower progression")
	assert_test(not camp.banner_btn.visible, "Non-functional live-event carousel is not clickable")
	assert_test(not (camp.get_node("LeftSidebar") as Control).visible, "Unimplemented VIP, gift, and ranking shortcuts are hidden")
	assert_test(not camp.btn_friends.visible, "Unimplemented social shortcut is hidden")
	assert_test(not (camp.get_node("BottomControls/QuickAccessRow/ChestBtn") as Button).visible, "Repeatable placeholder chest reward is hidden")
	assert_test(not (camp.get_node("BottomControls/QuickAccessRow/GuildBtn") as Button).visible, "Unimplemented guild shortcut is hidden")
	assert_test(not (camp.get_node("BottomControls/ChatTicker") as Control).visible, "Fake online-player ticker is hidden")
	var tasks_requested := [false]
	camp.daily_tasks_requested.connect(func(): tasks_requested[0] = true)
	camp.btn_tasks.pressed.emit()
	assert_test(tasks_requested[0], "Daily tasks shortcut emits the real navigation signal")
	
	# Difficulty Selector
	camp._select_difficulty("torment")
	assert_test(SaveManager.difficulty == "torment", "Selected 'torment' difficulty persists to SaveManager")
	camp._select_difficulty("normal")
	assert_test(SaveManager.difficulty == "normal", "Selected 'normal' difficulty persists to SaveManager")
	
	# Start Button Energy Check
	SaveManager.energy = 2
	var camp_res := {"start": false, "energy_needed": false}
	camp.start_run_requested.connect(func(_floor: int = 1): camp_res.start = true)
	camp.insufficient_energy.connect(func(): camp_res.energy_needed = true)
	camp._on_start_pressed()
	assert_test(not camp_res.start and camp_res.energy_needed, "Start blocked when Energy < 5, emitting insufficient_energy")
	
	SaveManager.energy = 10
	camp_res.energy_needed = false
	camp._on_start_pressed()
	assert_test(camp_res.start and SaveManager.energy == 5, "Start allowed when Energy >= 5, deducting exactly 5 Energy")
	
	# Patrol rewards can be claimed once per eight-hour cycle.
	var old_patrol_claim: int = SaveManager.patrol_last_claim
	var old_profile_gold: int = SaveManager.profile_gold
	SaveManager.patrol_last_claim = 0
	camp._on_hunt_pressed()
	var claimed_profile_gold: int = SaveManager.profile_gold
	assert_test(claimed_profile_gold > old_profile_gold, "Ready Patrol Rewards add Gold to the persistent profile")
	camp._on_hunt_pressed()
	assert_test(SaveManager.profile_gold == claimed_profile_gold, "Patrol Rewards cannot be claimed repeatedly during cooldown")
	assert_test(int(SaveManager.get_patrol_reward_status().get("seconds_remaining", 0)) > 0, "Patrol claim starts the eight-hour cooldown")
	SaveManager.patrol_last_claim = old_patrol_claim
	SaveManager.profile_gold = old_profile_gold
	SaveManager.save_profile()
	
	camp.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 5. HeroLoadoutScreen Subtabs & Progression
# ---------------------------------------------------------------------
func test_hero_loadout_subtabs_and_progression() -> void:
	print("--- 5. HeroLoadoutScreen Subtabs & Progression ---")
	var scene := load("res://scenes/characters/hero_loadout_screen.tscn") as PackedScene
	var loadout = scene.instantiate()
	add_child(loadout)
	await get_tree().process_frame
	
	# Subtabs
	loadout._switch_subtab(0)
	assert_test(loadout.view_characters.visible, "Subtab 0: ViewCharacters is visible")
	loadout._switch_subtab(1)
	assert_test(loadout.view_gear.visible, "Subtab 1: ViewGear is visible")
	loadout._switch_subtab(2)
	assert_test(loadout.view_runes.visible, "Subtab 2: ViewRunes is visible")
	
	# Summoning Circle in subtab 2
	var circle = loadout.view_runes.get_node_or_null("TopHalf/SummoningCircle")
	assert_test(circle != null, "SummoningCircleView is embedded in ViewRunes")
	assert_test(circle.socket_positions.size() == 13, "SummoningCircle maintains 13 ritual sockets")
	
	# Character selection persistence (locked rejected; unlocked switches and persists)
	var saved_active_char := SaveManager.active_character_id
	var saved_unlocked_chars := SaveManager.unlocked_characters.duplicate()
	if not SaveManager.is_character_unlocked("storm_reaper"):
		loadout._select_character("storm_reaper")
		assert_test(SaveManager.active_character_id != "storm_reaper", "Locked storm_reaper cannot be equipped prematurely")
		SaveManager.unlocked_characters.append("storm_reaper")
	loadout._select_character("storm_reaper")
	assert_test(GameManager.current_character != null and GameManager.current_character.id == "storm_reaper", "GameManager switches to storm_reaper")
	assert_test(SaveManager.active_character_id == "storm_reaper", "SaveManager saves active_character_id")
	SaveManager.unlocked_characters = saved_unlocked_chars
	SaveManager.active_character_id = saved_active_char
	GameManager.set_character(saved_active_char)
	SaveManager.save_profile()
	
	# Blacksmith exposes all six persistent gear slots.
	var smith_scene := load("res://scenes/ui/blacksmith_modal.tscn") as PackedScene
	var smith := smith_scene.instantiate() as BlacksmithModal
	add_child(smith)
	await get_tree().process_frame
	assert_test(smith.btn_upgrade_weapon != null and smith.btn_upgrade_armor != null and smith.btn_upgrade_ring != null, "Blacksmith retains weapon, armor, and ring upgrade controls")
	assert_test(smith.btn_upgrade_helmet != null and smith.btn_upgrade_boots != null and smith.btn_upgrade_amulet != null, "Blacksmith exposes helmet, boots, and amulet upgrades")
	smith.queue_free()
	await get_tree().process_frame

	# Equipment upgrade
	var pre_weapon := SaveManager.get_equipped_gear("weapon")
	var pre_weap_lvl: int = pre_weapon.upgrade_level if pre_weapon else -1
	SaveManager.profile_gold = 10000
	assert_test(SaveManager.upgrade_equipped_gear("weapon"), "Equipment weapon slot upgraded successfully")
	var upgraded_weapon := SaveManager.get_equipped_gear("weapon")
	assert_test(upgraded_weapon != null and upgraded_weapon.upgrade_level == pre_weap_lvl + 1, "Equipment upgrade level stored on weapon item")
	
	loadout.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 6. ShopScreen Atomic Purchases
# ---------------------------------------------------------------------
func test_shop_screen_atomic_purchases() -> void:
	print("--- 6. ShopScreen Atomic Purchases ---")
	var scene := load("res://scenes/shops/shop_screen.tscn") as PackedScene
	var shop := scene.instantiate() as ShopScreen
	add_child(shop)
	await get_tree().process_frame
	assert_test(shop.get_node_or_null("ScrollContainer/VBox/DailyMissionsCard") == null, "ShopScreen no longer lists Daily Hunts")
	assert_test(shop.get_node_or_null("ScrollContainer/VBox/AchievementsCard") == null, "ShopScreen no longer lists Hunter Achievements")
	assert_test(shop.get_node_or_null("ScrollContainer/VBox/SupplyStashCard") != null, "ShopScreen displays Next-Run Supply Stash summary")
	var events := (load("res://scenes/events/events_screen.tscn") as PackedScene).instantiate() as EventsScreen
	add_child(events)
	await get_tree().process_frame
	assert_test(events.daily_mission_list.get_child_count() == 3, "EventsScreen Daily Hunts panel displays three missions")
	assert_test(events.achievements_list.get_child_count() == 3, "EventsScreen Hunter Achievements panel displays three milestones")
	events.queue_free()

	# Real-money offers must not mint resources without a billing provider.
	SaveManager.chapter_pack_purchased = false
	SaveManager.gems = 100
	SaveManager.energy = 20
	SaveManager.profile_gold = 500
	shop._on_buy_chapter_pack()
	assert_test(shop.btn_chapter_pack.disabled, "Chapter Pack is disabled without platform billing")
	assert_test(SaveManager.gems == 100 and SaveManager.energy == 20 and SaveManager.profile_gold == 500, "Unavailable paid offer grants no resources")

	# Buy a run item: currency is deducted and the actual item is stored for the next run.
	SaveManager.refresh_daily_shop_state()
	SaveManager.daily_shop_purchased_items.erase("fire_rune")
	SaveManager.shop_item_inventory.erase("fire_rune")
	SaveManager.profile_gold = 100
	var rune_btn := Button.new()
	shop.add_child(rune_btn)
	shop._buy_daily_item(rune_btn, "fire_rune", 80, false, "Fire Rune Acquired!")
	assert_test(SaveManager.profile_gold == 20, "Daily Fire Rune purchase deducts the correct gold")
	assert_test(SaveManager.get_shop_item_quantity("fire_rune") == 1, "Purchased Fire Rune is delivered to persistent run-item stash")
	assert_test(rune_btn.disabled and rune_btn.text == "SOLD OUT", "Purchased daily offer is marked sold out")
	SaveManager.save_profile()
	SaveManager.load_profile()
	assert_test(SaveManager.get_shop_item_quantity("fire_rune") == 1 and SaveManager.is_daily_offer_purchased("fire_rune"), "Purchased stock and daily limit persist after profile reload")
	shop._buy_daily_item(rune_btn, "fire_rune", 80, false, "Fire Rune Acquired!")
	assert_test(SaveManager.profile_gold == 20 and SaveManager.get_shop_item_quantity("fire_rune") == 1, "Daily offer cannot be purchased twice")

	# Premium shard offer grants the stated character shards, not an unrelated currency.
	SaveManager.daily_shop_purchased_items.erase("storm_shard")
	SaveManager.gems = 100
	var old_storm_shards: int = SaveManager.character_shards.get("storm_reaper", 0)
	var shard_btn := Button.new()
	shop.add_child(shard_btn)
	shop._buy_daily_item(shard_btn, "storm_shard", 50, true, "Storm shards acquired")
	assert_test(SaveManager.gems == 50, "Storm Shard offer deducts its gem price")
	assert_test(SaveManager.character_shards["storm_reaper"] == old_storm_shards + 5, "Storm Shard offer delivers five Storm Reaper shards")

	# Healing elixirs are carried into the next run as potion charges.
	SaveManager.daily_shop_purchased_items.erase("healing_elixir")
	SaveManager.shop_item_inventory.erase("healing_elixir")
	SaveManager.profile_gold = 100
	var elixir_btn := Button.new()
	shop.add_child(elixir_btn)
	shop._buy_daily_item(elixir_btn, "healing_elixir", 45, false, "Elixirs acquired")
	assert_test(SaveManager.get_shop_item_quantity("healing_elixir") == 2, "Healing Elixir offer stores two bonus potions")
	assert_test(SaveManager.consume_shop_item("healing_elixir", 2) == 2 and SaveManager.get_shop_item_quantity("healing_elixir") == 0, "Run startup can consume the purchased potion charges")

	# Daily missions and lifetime achievements have independent, claim-once rewards.
	SaveManager.daily_mission_progress.clear()
	SaveManager.daily_mission_claimed.clear()
	SaveManager.record_daily_mission_progress("enemy_slayer", 20)
	var slayer_mission: Dictionary = {}
	for mission in SaveManager.get_daily_missions():
		if str(mission.get("id", "")) == "enemy_slayer":
			slayer_mission = mission
	assert_test(bool(slayer_mission.get("completed", false)), "Defeating 20 enemies completes the daily slayer mission")
	var mission_gold_before: int = SaveManager.profile_gold
	var mission_shades_before: int = SaveManager.shades
	assert_test(SaveManager.claim_daily_mission_reward("enemy_slayer"), "Completed daily mission reward can be claimed")
	assert_test(SaveManager.profile_gold == mission_gold_before + 250 and SaveManager.shades == mission_shades_before + 5, "Daily mission grants its displayed Gold and Shades")
	assert_test(not SaveManager.claim_daily_mission_reward("enemy_slayer"), "Daily mission reward cannot be claimed twice")

	SaveManager.achievement_claimed.erase("abyssal_slayer")
	SaveManager.achievement_progress["abyssal_slayer"] = 99
	SaveManager.record_achievement_progress("abyssal_slayer", 1)
	var slayer_achievement: Dictionary = {}
	for achievement in SaveManager.get_achievements():
		if str(achievement.get("id", "")) == "abyssal_slayer":
			slayer_achievement = achievement
	assert_test(bool(slayer_achievement.get("completed", false)), "Lifetime slayer achievement completes at 100 kills")
	var achievement_gold_before: int = SaveManager.profile_gold
	var achievement_shades_before: int = SaveManager.shades
	assert_test(SaveManager.claim_achievement_reward("abyssal_slayer"), "Completed lifetime achievement reward can be claimed")
	assert_test(SaveManager.profile_gold == achievement_gold_before + 500 and SaveManager.shades == achievement_shades_before + 10, "Achievement grants its Gold and Shades rewards")
	assert_test(not SaveManager.claim_achievement_reward("abyssal_slayer"), "Lifetime achievement reward cannot be claimed twice")
	SaveManager.save_profile()
	SaveManager.load_profile()
	assert_test(bool(SaveManager.daily_mission_claimed.get("enemy_slayer", false)) and bool(SaveManager.achievement_claimed.get("abyssal_slayer", false)), "Daily and lifetime reward claims persist after profile reload")

	# Daily mission progress resets with the local shop date; lifetime achievements remain.
	SaveManager.daily_shop_date_key = "2000-01-01"
	SaveManager.daily_mission_progress["enemy_slayer"] = 12
	SaveManager.refresh_daily_shop_state()
	assert_test(SaveManager.daily_mission_progress.is_empty(), "Daily mission progress resets at the next local day")
	assert_test(int(SaveManager.achievement_progress.get("abyssal_slayer", 0)) == 100, "Lifetime achievement progress survives daily reset")

	# Free energy is limited by the local calendar date and has a real reset countdown.
	SaveManager.daily_free_energy_claim_date = ""
	SaveManager.daily_free_energy_claimed = false
	SaveManager.refresh_daily_shop_state()
	SaveManager.energy = 10
	assert_test(SaveManager.claim_daily_free_energy(20), "Daily free energy can be claimed once")
	assert_test(SaveManager.energy == 30 and SaveManager.daily_free_energy_claimed, "Daily claim grants +20 energy and persists claim state")
	assert_test(not SaveManager.claim_daily_free_energy(20), "Second free-energy claim on the same date is rejected")
	assert_test(SaveManager.get_seconds_until_daily_reset() > 0 and SaveManager.get_seconds_until_daily_reset() <= 86400, "Daily shop countdown is based on local midnight")

	assert_test(shop.btn_tab_chest.disabled and shop.btn_tab_wish.disabled and shop.btn_tab_limited.disabled and shop.btn_tab_topup.disabled, "Unimplemented store tabs are disabled rather than showing fake navigation")
	shop.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 7. Modals Functionality
# ---------------------------------------------------------------------
func test_modals_functionality() -> void:
	print("--- 7. Modals Functionality ---")
	
	# EnergyReplenishModal
	var e_scene := load("res://scenes/ui/energy_replenish_modal.tscn") as PackedScene
	var e_modal = e_scene.instantiate()
	add_child(e_modal)
	await get_tree().process_frame
	
	SaveManager.energy = 10
	SaveManager.gems = 100
	e_modal._on_buy_gems()
	assert_test(SaveManager.gems == 50, "Gems replenishment spent 50 gems (100 -> 50)")
	assert_test(SaveManager.energy == 40, "Gems replenishment added 30 energy (10 -> 40)")
	e_modal.queue_free()
	
	# PlayerProfileModal
	var p_scene := load("res://scenes/ui/player_profile_modal.tscn") as PackedScene
	var p_modal = p_scene.instantiate()
	add_child(p_modal)
	await get_tree().process_frame
	
	var saved_player_name := SaveManager.player_name
	SaveManager.player_name = ""
	p_modal.refresh_modal()
	assert_test(p_modal.lbl_name.text == "WANDERER", "Profile modal uses WANDERER fallback when name is empty")
	SaveManager.player_name = "TestSummoner"
	p_modal.refresh_modal()
	assert_test(p_modal.lbl_name.text == "TestSummoner", "Profile modal displays correct player name")
	SaveManager.player_name = saved_player_name
	assert_test(p_modal.lbl_power.text.contains("Combat Power"), "Profile modal displays Combat Power")
	var saved_level := SaveManager.player_level
	var saved_floor := SaveManager.highest_floor_unlocked
	var saved_shades := SaveManager.shades
	SaveManager.player_level = 1
	SaveManager.highest_floor_unlocked = 1
	SaveManager.shades = 0
	p_modal.refresh_modal()
	assert_test(p_modal.lbl_level.text == "Account Level 1", "Profile displays the actual minimum account level")
	assert_test(p_modal.lbl_floor.text == "Deepest Floor Reached: Floor 1", "Profile does not inflate the first unlocked floor")
	assert_test(p_modal.lbl_shades.text == "Total Shades Harvested: 0", "Profile preserves a zero Shades balance")
	SaveManager.player_level = saved_level
	SaveManager.highest_floor_unlocked = saved_floor
	SaveManager.shades = saved_shades
	p_modal.refresh_modal()
	p_modal.queue_free()
	
	# BlacksmithModal
	var b_scene := load("res://scenes/ui/blacksmith_modal.tscn") as PackedScene
	var b_modal = b_scene.instantiate()
	add_child(b_modal)
	await get_tree().process_frame
	
	SaveManager.profile_gold = 5000
	var current_weapon := SaveManager.get_equipped_gear("weapon")
	var cur_w: int = current_weapon.upgrade_level if current_weapon else -1
	b_modal._upgrade_slot("weapon")
	var upgraded_weapon := SaveManager.get_equipped_gear("weapon")
	assert_test(upgraded_weapon != null and upgraded_weapon.upgrade_level == cur_w + 1, "Blacksmith modal upgraded weapon item")
	b_modal.queue_free()
	await get_tree().process_frame

	# Reduced motion is saved and applied to active arena backgrounds.
	var settings_scene := load("res://scenes/ui/settings_modal.tscn") as PackedScene
	var settings_modal := settings_scene.instantiate() as SettingsModal
	add_child(settings_modal)
	var arena_background := ArenaBackground.new()
	add_child(arena_background)
	await get_tree().process_frame
	SaveManager.settings_data["reduced_motion"] = false
	arena_background.set_reduced_motion(false)
	settings_modal.check_reduced_motion.toggled.emit(true)
	assert_test(bool(SaveManager.settings_data.get("reduced_motion", false)), "Reduced motion preference is saved")
	assert_test(arena_background.reduced_motion_enabled and not arena_background.is_processing(), "Reduced motion stops continuous arena flicker redraws")
	settings_modal.check_reduced_motion.toggled.emit(false)
	assert_test(not arena_background.reduced_motion_enabled and arena_background.is_processing(), "Full arena motion can be restored")
	settings_modal.queue_free()
	arena_background.queue_free()
	await get_tree().process_frame


# Pause-menu inventory must remain interactive without exposing two root screens.
func test_pause_inventory_interaction() -> void:
	print("--- 8. Pause Inventory Interaction & Screen Cleanup ---")
	var inventory_scene := load("res://scenes/inventory/inventory_view.tscn") as PackedScene
	var settings_scene := load("res://scenes/ui/settings_modal.tscn") as PackedScene
	assert_test(inventory_scene != null and settings_scene != null, "Pause inventory and settings scenes load")
	if not inventory_scene or not settings_scene:
		return

	var saved_onboard_char := SaveManager.has_completed_initial_character_selection
	var saved_onboard_name := SaveManager.has_set_player_name
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true
	var controller := MainController.new()
	var inventory := inventory_scene.instantiate() as InventoryView
	var settings := settings_scene.instantiate() as SettingsModal
	var shell_scene := load("res://scenes/main/main_shell.tscn") as PackedScene
	assert_test(shell_scene != null, "Main hub scene loads for root-screen transition checks")
	var shell: MainShellUI = null
	if shell_scene:
		shell = shell_scene.instantiate() as MainShellUI
	controller.main_shell = shell
	controller.inventory_view = inventory
	controller.settings_modal = settings
	add_child(controller)
	if shell:
		controller.add_child(shell)
	controller.add_child(inventory)
	controller.add_child(settings)
	await get_tree().process_frame

	controller._show_screen("shell")
	assert_test(shell != null and shell.visible and not inventory.visible, "Hub is the only active root screen after returning to shell")
	controller._show_screen("inventory")
	assert_test(inventory.visible and (shell == null or not shell.visible), "Opening inventory hides the previous hub root screen")

	var was_paused := get_tree().paused
	get_tree().paused = true
	controller.is_inventory_from_pause = true
	controller._show_screen("inventory")
	assert_test(inventory.visible, "Pause menu opens the inventory screen")
	assert_test(inventory.process_mode == Node.PROCESS_MODE_ALWAYS, "Inventory remains interactive while combat is paused")
	assert_test(not settings.visible, "Settings overlay hides while inventory is open")

	controller._on_inventory_closed()
	assert_test(not inventory.visible, "Closing pause inventory hides its root screen")
	assert_test(inventory.process_mode == Node.PROCESS_MODE_INHERIT, "Closed inventory returns to inherited processing")
	assert_test(settings.visible, "Closing pause inventory restores the settings overlay")
	assert_test(get_tree().paused, "Combat remains paused after returning to settings")

	get_tree().paused = was_paused
	controller.queue_free()
	SaveManager.has_completed_initial_character_selection = saved_onboard_char
	SaveManager.has_set_player_name = saved_onboard_name
	await get_tree().process_frame


func test_back_navigation_and_screen_leave_flows() -> void:
	print("--- 9. Back Navigation, Leave Flows & UI Fixes ---")
	var saved_onboard_char := SaveManager.has_completed_initial_character_selection
	var saved_onboard_name := SaveManager.has_set_player_name
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true
	var controller := MainController.new()
	var shell_scene := load("res://scenes/main/main_shell.tscn") as PackedScene
	var menu_scene := load("res://scenes/menus/main_menu.tscn") as PackedScene
	var settings_scene := load("res://scenes/ui/settings_modal.tscn") as PackedScene
	var inventory_scene := load("res://scenes/inventory/inventory_view.tscn") as PackedScene
	var reward_scene := load("res://scenes/ui/reward_view.tscn") as PackedScene
	assert_test(shell_scene != null and menu_scene != null and settings_scene != null and inventory_scene != null and reward_scene != null, "Navigation scenes load cleanly")

	var shell := shell_scene.instantiate() as MainShellUI
	var menu := menu_scene.instantiate() as MainMenu
	var settings := settings_scene.instantiate() as SettingsModal
	var inventory := inventory_scene.instantiate() as InventoryView
	var reward := reward_scene.instantiate() as RewardView
	controller.main_shell = shell
	controller.main_menu = menu
	controller.settings_modal = settings
	controller.inventory_view = inventory
	controller.reward_view = reward
	add_child(controller)
	controller.add_child(shell)
	controller.add_child(menu)
	controller.add_child(inventory)
	controller.add_child(reward)
	controller.add_child(settings)
	await get_tree().process_frame

	GameManager.abandon_run()
	controller._show_screen("shell")
	shell.open_energy_modal()
	assert_test(shell.modal_energy != null and shell.modal_energy.visible, "Hub modal opens before back navigation test")
	assert_test(controller.handle_back_navigation(), "Back navigation handles open hub modal")
	assert_test(not shell.modal_energy.visible, "Back navigation closes open hub modal first")

	shell._switch_to_tab(1)
	assert_test(shell.current_tab == 1, "Hub switched to Hero Loadout tab")
	assert_test(controller.handle_back_navigation(), "Back navigation handles non-campaign hub tab")
	assert_test(shell.current_tab == 2, "Back navigation returns from non-campaign tab to Campaign hub")

	assert_test(controller.handle_back_navigation(), "Back navigation on Campaign opens SettingsModal")
	assert_test(settings.visible, "SettingsModal opens on Campaign back request")
	assert_test(settings.btn_main_menu != null and settings.btn_main_menu.visible, "SettingsModal exposes Return to Main Menu outside runs")
	settings.btn_main_menu.pressed.emit()
	assert_test(menu.visible and not shell.visible, "Return to Main Menu navigates cleanly from Hub settings to MainMenu")

	# Active run Inventory & Reward leave/menu flows
	GameManager.start_new_run("kael_varyn", 1)
	controller._show_screen("inventory")
	assert_test(inventory.btn_menu != null and inventory.btn_menu.visible, "InventoryView shows Menu button during active run")
	assert_test(inventory.btn_close.text == "DONE", "Between-levels inventory uses DONE close label")
	inventory.btn_menu.pressed.emit()
	assert_test(settings.visible, "Inventory Menu button opens SettingsModal")
	assert_test(controller.handle_back_navigation(), "Back navigation closes open SettingsModal")
	assert_test(not settings.visible, "SettingsModal closes cleanly on back navigation")

	controller.is_inventory_from_pause = true
	controller._show_screen("inventory")
	assert_test(inventory.btn_close.text == "BACK TO PAUSE", "Pause inventory uses BACK TO PAUSE label")
	controller.is_inventory_from_pause = false

	controller._show_screen("reward")
	reward.setup(false)
	assert_test(reward.btn_menu != null and reward.btn_menu.visible, "RewardView exposes Menu button")
	reward.btn_menu.pressed.emit()
	assert_test(settings.visible, "Reward Menu button opens SettingsModal to allow leaving run")

	Engine.time_scale = 2.0
	settings.abandon_run_requested.emit()
	assert_test(not GameManager.is_in_run, "Abandoning run clears GameManager.is_in_run")
	assert_test(is_equal_approx(Engine.time_scale, 1.0), "Abandoning run resets Engine.time_scale to 1.0")

	# Regression checks: Blacksmith _format_num and Collectible int-value handling
	var bs_scene := load("res://scenes/ui/blacksmith_modal.tscn") as PackedScene
	var bs := bs_scene.instantiate() as BlacksmithModal
	assert_test(bs._format_num(450) == "450" and bs._format_num(1250) == "1,250", "BlacksmithModal formats sub-1000 and >=1000 values cleanly")
	bs.free()

	controller.queue_free()
	SaveManager.has_completed_initial_character_selection = saved_onboard_char
	SaveManager.has_set_player_name = saved_onboard_name
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 10. Responsive Main Menu, Hub Navigation and First-Run Name Setup
# ---------------------------------------------------------------------
func test_responsive_menu_navigation_and_name_setup() -> void:
	print("--- 10. Responsive Menu, Navigation & Name Setup ---")
	var menu_scene := load("res://scenes/menus/main_menu.tscn") as PackedScene
	assert_test(menu_scene != null, "Main menu scene loads for responsive layout")
	if menu_scene:
		var menu := menu_scene.instantiate() as MainMenu
		add_child(menu)
		await get_tree().process_frame
		menu._apply_responsive_layout()
		assert_test(menu.btn_play.custom_minimum_size.y >= 43.0, "Primary menu action retains a usable touch target")
		assert_test(menu.hero_pedestal.custom_minimum_size.y >= 112.0, "Hero showcase keeps a visible minimum height")
		assert_test(menu.lbl_player_name.text.contains("Lv."), "Menu profile badge always displays a safe profile fallback")
		menu.queue_free()
		await get_tree().process_frame

	var shell_scene := load("res://scenes/main/main_shell.tscn") as PackedScene
	var shell := shell_scene.instantiate() as MainShellUI
	add_child(shell)
	await get_tree().process_frame
	for tab_index in range(5):
		shell._switch_to_tab(tab_index)
		await get_tree().process_frame
		var visible_screens := 0
		for screen in [shell.screen_shop, shell.screen_loadout, shell.screen_campaign, shell.screen_collectible, shell.screen_sanctuary]:
			if is_instance_valid(screen) and screen.visible:
				visible_screens += 1
		assert_test(visible_screens == 1, "Navigation transition keeps exactly one visible tab (%d)" % tab_index)
	assert_test(shell.handle_back_navigation() and shell.current_tab == 2, "Back navigation returns a hub tab to Campaign")
	var touch_targets_valid := true
	for nav_button in shell.nav_dock.tab_buttons:
		if nav_button.custom_minimum_size.y < 56.0:
			touch_targets_valid = false
	assert_test(touch_targets_valid, "Every bottom navigation target meets the 56px touch height")
	shell.queue_free()
	await get_tree().process_frame

	var name_scene := load("res://scenes/ui/player_name_setup_modal.tscn") as PackedScene
	var name_modal := name_scene.instantiate() as PlayerNameSetupModal
	add_child(name_modal)
	await get_tree().process_frame
	name_modal._apply_responsive_layout()
	var name_card := name_modal.get_node("CenterContainer/Card") as PanelContainer
	assert_test(name_card.custom_minimum_size.x >= 240.0, "Name setup card preserves a readable minimum width")
	assert_test(name_modal.btn_confirm != null and name_modal.name_input.max_length == 16, "First-run name setup retains validation and a clear confirm action")
	name_modal.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 11. Adaptive Full-Screen Layout & Safe-Area Validation Matrix (Task 22)
# ---------------------------------------------------------------------
func test_adaptive_fullscreen_layout_matrix() -> void:
	print("--- 11. Adaptive Full-Screen Layout & Safe-Area Matrix ---")
	assert_test(
		ProjectSettings.get_setting("display/window/stretch/aspect", "") == "expand",
		"Stretch aspect is set to expand so mobile aspect ratios fill the screen"
	)

	var safe_script := load("res://scripts/ui/safe_area_helper.gd")
	var notched: Dictionary = safe_script.compute_safe_margins(
		Vector2i(1080, 2400),
		Rect2i(0, 96, 1080, 2244),
		Vector2(720.0, 1600.0),
		true
	)
	assert_test(absf(float(notched.get("top", 0.0)) - 64.0) < 1.0, "Notch cutout scales accurately into viewport top margin")
	assert_test(absf(float(notched.get("bottom", 0.0)) - 40.0) < 1.0, "Gesture bar cutout scales accurately into viewport bottom margin")

	var sv := SubViewport.new()
	sv.size = Vector2i(720, 1600)
	add_child(sv)
	var shell_scene := load("res://scenes/main/main_shell.tscn") as PackedScene
	var shell := shell_scene.instantiate() as MainShellUI
	sv.add_child(shell)
	await get_tree().process_frame

	var matrix := [
		Vector2i(720, 1280),
		Vector2i(720, 1560),
		Vector2i(720, 1600),
		Vector2i(720, 1680),
		Vector2i(960, 1280),
		Vector2i(720, 960),
		Vector2i(1080, 960),
	]
	var all_matrix_ok := true
	for vp_i in matrix:
		sv.size = vp_i
		shell.size = Vector2(vp_i)
		shell._apply_safe_area()
		await get_tree().process_frame
		await get_tree().process_frame
		var top_r: Rect2 = (shell.get_node("TopResourceBar") as Control).get_rect()
		var scr_r: Rect2 = (shell.get_node("ScreensContainer") as Control).get_rect()
		var nav_r: Rect2 = (shell.get_node("BottomNavDock") as Control).get_rect()
		if top_r.end.y > scr_r.position.y + 0.5 or scr_r.end.y > nav_r.position.y + 0.5:
			all_matrix_ok = false
		var gems_pill := shell.get_node("TopResourceBar/HeaderContent/RightCluster/GemsPill") as Control
		if gems_pill.global_position.x + gems_pill.size.x > top_r.end.x + 1.0:
			all_matrix_ok = false
		shell._switch_to_tab(2)
		await get_tree().process_frame
		var camp := shell.get_node("ScreensContainer/CampaignScreen") as Control
		var chap_hdr := camp.get_node("IslandStage/ChapterHeader") as Control
		var right_sb := camp.get_node("RightSidebar") as Control
		var start_btn := camp.get_node("BottomControls/MainActionRow/StartButton") as Control
		if chap_hdr.get_global_rect().intersects(right_sb.get_global_rect()):
			all_matrix_ok = false
		if start_btn.get_global_rect().end.y > scr_r.end.y + 1.0:
			all_matrix_ok = false
		shell._switch_to_tab(3)
		await get_tree().process_frame
		var col_grid := shell.get_node("ScreensContainer/CollectibleScreen/ScrollContainer/CardGrid") as Control
		if col_grid.get_global_rect().end.x > scr_r.end.x + 2.0:
			all_matrix_ok = false

	assert_test(all_matrix_ok, "MainShell, TopResourceBar, Campaign, Collectible, and BottomNav fit cleanly across 7 aspect ratios")
	sv.queue_free()
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 12. Repeated Run Lifecycle, Pause, Death & Retry Stability (Task 25)
# ---------------------------------------------------------------------
func test_repeated_run_lifecycle_stability() -> void:
	print("--- 12. Repeated Run Lifecycle & Screen Cleanup Stability ---")
	var saved_onboard_char := SaveManager.has_completed_initial_character_selection
	var saved_onboard_name := SaveManager.has_set_player_name
	var saved_energy := SaveManager.energy
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true
	SaveManager.energy = 20

	var main_scene := load("res://scenes/main/main.tscn") as PackedScene
	assert_test(main_scene != null, "Main root scene loads cleanly")
	var app := main_scene.instantiate() as MainController
	add_child(app)
	await get_tree().process_frame

	var cycles_clean := true
	for cycle in range(2):
		app._on_start_run_requested("kael_varyn", 1)
		await get_tree().process_frame
		if not is_instance_valid(app.current_arena) or app.combat_container.get_child_count() != 1:
			cycles_clean = false
			break
		app._pause_combat()
		await get_tree().process_frame
		if not get_tree().paused or not app.settings_modal.visible:
			cycles_clean = false
			break
		app._on_settings_resumed()
		await get_tree().process_frame
		if get_tree().paused:
			cycles_clean = false
			break
		# Simulate defeat -> retry same floor -> abandon cleanly
		GameManager.on_player_death()
		await get_tree().process_frame
		if is_instance_valid(app.current_arena) or not app.game_over_view.visible:
			cycles_clean = false
			break
		GameManager.retry_current_floor()
		await get_tree().process_frame
		if not is_instance_valid(app.current_arena) or app.combat_container.get_child_count() != 1:
			cycles_clean = false
			break
		app._abandon_active_run_and_return("shell")
		await get_tree().process_frame
		if is_instance_valid(app.current_arena) or GameManager.is_in_run or not app.main_shell.visible:
			cycles_clean = false
			break

	assert_test(cycles_clean, "Repeated start/pause/resume/death/retry/abandon cycles leave zero stale arenas or paused states")

	app._clear_arena()
	GameManager.abandon_run()
	get_tree().paused = false
	Engine.time_scale = 1.0
	app.queue_free()
	SaveManager.has_completed_initial_character_selection = saved_onboard_char
	SaveManager.has_set_player_name = saved_onboard_name
	SaveManager.energy = saved_energy
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 13. Android / Mobile Lifecycle, Back Button & Audio Focus (Task 27)
# ---------------------------------------------------------------------
func test_mobile_lifecycle_and_back_handling() -> void:
	print("--- 13. Android Back Navigation, Background Pause & Audio Focus ---")
	var saved_onboard_char := SaveManager.has_completed_initial_character_selection
	var saved_onboard_name := SaveManager.has_set_player_name
	var saved_muted := AudioManager.is_muted if AudioManager else false
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true

	var main_scene := load("res://scenes/main/main.tscn") as PackedScene
	var app := main_scene.instantiate() as MainController
	add_child(app)
	await get_tree().process_frame

	assert_test(not get_tree().is_quit_on_go_back(), "MainController disables automatic Android quit-on-back so back routes in-app")

	app._on_start_run_requested("kael_varyn", 1)
	await get_tree().process_frame
	if AudioManager:
		AudioManager.set_muted(false)
	app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_test(get_tree().paused and app.settings_modal.visible, "Backgrounding active combat auto-pauses with SettingsModal")
	assert_test(AudioServer.is_bus_mute(0), "Backgrounding suspends master audio output cleanly")
	assert_test(AudioManager != null and not AudioManager.is_muted, "Backgrounding does not alter user's persistent mute preference")

	app.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_test(not AudioServer.is_bus_mute(0), "Resuming foreground restores active audio volume")

	app._abandon_active_run_and_return("shell")
	app._clear_arena()
	get_tree().paused = false
	Engine.time_scale = 1.0
	if AudioManager:
		AudioManager.set_muted(saved_muted)
	app.queue_free()
	SaveManager.has_completed_initial_character_selection = saved_onboard_char
	SaveManager.has_set_player_name = saved_onboard_name
	await get_tree().process_frame

# ---------------------------------------------------------------------
# 14. Device-Verified Fixes: Scroll Passthrough, + Hitboxes & Hero Stage
# ---------------------------------------------------------------------
func test_scroll_passthrough_hitboxes_and_hero_stage() -> void:
	print("--- 14. Touch Scroll Passthrough, + Hitboxes & Hero Stage ---")
	var saved_active := SaveManager.active_character_id
	var saved_onboard_char := SaveManager.has_completed_initial_character_selection
	var saved_onboard_name := SaveManager.has_set_player_name
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true

	var shell := (load("res://scenes/main/main_shell.tscn") as PackedScene).instantiate() as MainShellUI
	add_child(shell)
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.size = Vector2(720.0, 1600.0)
	await get_tree().process_frame
	await get_tree().process_frame

	# 1. TopResourceBar '+' hitboxes must align over the visual '+' badge on the right of each pill
	var top_bar := shell.top_bar as Control
	var hitboxes_ok := true
	for pill_name in ["EnergyPill", "GoldPill", "GemsPill"]:
		var pill := top_bar.get_node_or_null("HeaderContent/RightCluster/" + pill_name) as Control
		var plus_btn := top_bar.get_node_or_null("HeaderContent/RightCluster/" + pill_name + "/HBox/PlusBtn") as Button
		if not pill or not plus_btn:
			hitboxes_ok = false
			continue
		var pr := pill.get_global_rect()
		var br := plus_btn.get_global_rect()
		var plus_visual_pt := Vector2(pr.end.x - 14.0, pr.get_center().y)
		if not br.has_point(plus_visual_pt):
			hitboxes_ok = false
	assert_test(hitboxes_ok, "TopResourceBar Energy/Gold/Gems '+' hitboxes align with visual '+' badges")

	# 2. ShopScreen, CollectibleScreen, EventsScreen non-button ScrollContainer descendants must not STOP drags
	shell.nav_dock.select_tab(0)
	await get_tree().process_frame
	var shop_scroll := shell.screen_shop.get_node_or_null("ScrollContainer") as Control
	assert_test(_all_non_buttons_pass_mouse(shop_scroll), "ShopScreen cards/containers pass touch drags to ScrollContainer")

	shell.nav_dock.select_tab(3)
	await get_tree().process_frame
	var col_scroll := shell.screen_collectible.get_node_or_null("ScrollContainer") as Control
	var lock7 := shell.screen_collectible.get_node_or_null("ScrollContainer/CardGrid/Card7Locked/LockOverlay") as Control
	var art_btn := shell.screen_collectible.get_node_or_null("SubNav/PillToggle/HBox/BtnArtifact") as Button
	assert_test(_all_non_buttons_pass_mouse(col_scroll), "CollectibleScreen cards/overlays pass touch drags to ScrollContainer")
	assert_test(lock7 != null and lock7.mouse_filter == Control.MOUSE_FILTER_IGNORE, "CollectibleScreen LockOverlay ignores input so locked card taps work")
	assert_test(art_btn != null and art_btn.disabled and art_btn.text.contains("Soon"), "CollectibleScreen disabled Artifact tab clearly states Soon")

	shell.nav_dock.select_tab(4)
	await get_tree().process_frame
	var evt_scroll := shell.screen_sanctuary.get_node_or_null("ScrollContainer") as Control
	assert_test(_all_non_buttons_pass_mouse(evt_scroll), "EventsScreen cards pass touch drags to ScrollContainer")

	# 3. HeroLoadoutScreen ViewCharacters shows live hero stage (no MasterStageTex overlay) and Runes fills vertical space
	shell.nav_dock.select_tab(1)
	await get_tree().process_frame
	var loadout := shell.screen_loadout as HeroLoadoutScreen
	loadout._switch_subtab(0)
	await get_tree().process_frame
	var master_tex := loadout.get_node_or_null("ContentContainer/ViewCharacters/MasterStageTex") as Control
	var card_kael := loadout.get_node_or_null("ContentContainer/ViewCharacters/BottomRoster/Grid/CardKael") as Control
	assert_test(master_tex != null and not master_tex.visible, "ViewCharacters hides static Storm Reaper mockup overlay")
	assert_test(loadout.char_pedestal.visible and loadout.char_name_badge.visible, "ViewCharacters displays live HeroPedestal and hero nameplate")
	assert_test(card_kael != null, "ViewCharacters includes selectable Kael Varyn roster card")

	loadout._select_character("kael_varyn")
	assert_test(SaveManager.active_character_id == "kael_varyn", "ViewCharacters switches active champion to Kael Varyn")
	var hunter_card := loadout.get_node_or_null("ContentContainer/ViewCharacters/BottomRoster/Grid/CardHunter") as Control
	if hunter_card:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		hunter_card.gui_input.emit(ev)
	assert_test(SaveManager.active_character_id == "shadow_hunter", "Tapping CardHunter switches active champion back to Shadow Hunter")

	loadout._switch_subtab(2)
	await get_tree().process_frame
	var runes_top := loadout.get_node_or_null("ContentContainer/ViewRunes/TopHalf") as Control
	assert_test(runes_top != null and runes_top.size.y >= 640.0, "ViewRunes expands vertically to eliminate dead space")

	# 4. CharacterSelectView mounts live animated HeroPedestal and syncs unlocked selection
	var csv := (load("res://scenes/characters/character_select_view.tscn") as PackedScene).instantiate() as CharacterSelectView
	add_child(csv)
	csv.set_initial_selection_mode(false)
	csv._select_character("kael_varyn")
	assert_test(SaveManager.active_character_id == "kael_varyn", "CharacterSelectView syncs unlocked selection immediately on tap")
	var csv_pedestal := csv.get_node_or_null("VBoxMain/ShowcasePanel/StageControl/HeroPedestal") as HeroPedestalView
	assert_test(csv_pedestal != null and csv_pedestal.visible and csv_pedestal._model_preview_loaded, "CharacterSelectView renders live animated 8-dir HeroPedestal showcase")
	assert_test(csv.portrait_rect != null and not csv.portrait_rect.visible, "CharacterSelectView hides static portrait image when live 8-dir hero is loaded")
	if csv_pedestal:
		var dir_before := csv_pedestal._dir_cycle_index
		csv_pedestal.rotate_preview_step(1)
		assert_test(csv_pedestal._dir_cycle_index != dir_before, "HeroPedestal rotates 8-dir angle on tap")
	csv.queue_free()

	# 5. Play Store label hygiene across entry, menu, shop, and energy replenish screens
	var banned_terms := ["Online: Realm Abyss-1", "Godot 4.3 Mobile", "v1.2.0", "STORE OFFLINE", "Billing integration pending", "STORE UNAVAILABLE", "ORACLE VISION"]
	var check_nodes := [
		(load("res://scenes/menus/intro_screen.tscn") as PackedScene).instantiate(),
		(load("res://scenes/menus/main_menu.tscn") as PackedScene).instantiate(),
		(load("res://scenes/shops/shop_screen.tscn") as PackedScene).instantiate(),
		(load("res://scenes/ui/energy_replenish_modal.tscn") as PackedScene).instantiate()
	]
	for scr in check_nodes:
		add_child(scr)
	await get_tree().process_frame
	for scr in check_nodes:
		var found_banned := _find_banned_label_text(scr, banned_terms)
		assert_test(found_banned.is_empty(), "%s contains no dev/offline placeholder copy (%s)" % [scr.name, found_banned])
		scr.queue_free()

	shell.queue_free()
	SaveManager.active_character_id = saved_active
	if GameManager:
		GameManager.set_character(saved_active)
	SaveManager.has_completed_initial_character_selection = saved_onboard_char
	SaveManager.has_set_player_name = saved_onboard_name
	SaveManager.save_profile()
	await get_tree().process_frame

func _all_non_buttons_pass_mouse(root: Node) -> bool:
	if root == null:
		return false
	for child in root.get_children():
		if child is Control:
			var ctrl := child as Control
			if not (ctrl is BaseButton or ctrl is LineEdit or ctrl is TextEdit or (ctrl is Range and not (ctrl is ProgressBar)) or ctrl is ScrollBar):
				if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
					return false
		if not _all_non_buttons_pass_mouse(child):
			return false
	return true

func _find_banned_label_text(root: Node, banned: Array) -> String:
	if root == null:
		return ""
	var txt := ""
	if root is Label:
		txt = (root as Label).text
	elif root is Button:
		txt = (root as Button).text
	if not txt.is_empty():
		for term in banned:
			if txt.contains(str(term)):
				return "%s='%s'" % [root.name, txt]
	for child in root.get_children():
		var nested := _find_banned_label_text(child, banned)
		if not nested.is_empty():
			return nested
	return ""


func test_ui_wiring_and_redesign_fixes() -> void:
	print("\n--- 15. UI Wiring & Redesign Regression Fixes ---")
	var snap_shades := SaveManager.shades
	var snap_energy := SaveManager.energy
	var snap_gold := SaveManager.profile_gold
	var snap_unlocked := SaveManager.unlocked_characters.duplicate()
	var snap_active := SaveManager.active_character_id
	var snap_stars := SaveManager.chapter_stars.duplicate(true)
	var snap_upgrades := SaveManager.permanent_upgrades.duplicate(true)
	var snap_daily := SaveManager.daily_shop_purchased_items.duplicate(true)
	var snap_shop_inv := SaveManager.shop_item_inventory.duplicate(true)
	var snap_talents := SaveManager.talent_cards.duplicate(true)
	var snap_onboard_char := SaveManager.has_completed_initial_character_selection
	var snap_onboard_name := SaveManager.has_set_player_name

	# A. Chapter stars start un-earned on fresh reset and record best difficulty stars
	SaveManager.reset_all_data()
	assert_test(SaveManager.chapter_stars.is_empty(), "Fresh profile starts with zero forged chapter stars")
	SaveManager.record_floor_stars(1, "normal")
	assert_test(int(SaveManager.chapter_stars.get(1, 0)) == 1, "Floor 1 Normal win awards 1 chapter star")
	SaveManager.record_floor_stars(1, "torment")
	assert_test(int(SaveManager.chapter_stars.get(1, 0)) == 3, "Floor 1 Torment win upgrades chapter stars to 3")
	SaveManager.record_floor_stars(1, "hard")
	assert_test(int(SaveManager.chapter_stars.get(1, 0)) == 3, "Lower difficulty win never downgrades chapter stars")

	# B. EventsScreen Sanctuary Soul Altar upgrades inside Hub
	SaveManager.shades = 100
	var events := (load("res://scenes/events/events_screen.tscn") as PackedScene).instantiate() as EventsScreen
	add_child(events)
	await get_tree().process_frame
	var sanctuary_up_count := [0]
	events.upgrades_changed.connect(func(): sanctuary_up_count[0] += 1)
	var hp_btn: Button = null
	if events.upgrades_list and events.upgrades_list.get_child_count() > 0:
		var first_row := events.upgrades_list.get_child(0)
		if first_row.get_child_count() > 0 and first_row.get_child(0).get_child_count() > 1:
			hp_btn = first_row.get_child(0).get_child(1) as Button
	assert_test(hp_btn != null, "EventsScreen mounts in-hub Sanctuary Soul Altar upgrade rows")
	if hp_btn:
		hp_btn.pressed.emit()
		await get_tree().process_frame
		var first_upg_id := str(events.UPGRADE_DEFS[0]["id"])
		assert_test(int(SaveManager.permanent_upgrades.get(first_upg_id, 0)) == 1, "Sanctuary Soul Altar upgrades first attribute rank via Shades")
		assert_test(sanctuary_up_count[0] >= 1, "EventsScreen emits upgrades_changed after Sanctuary purchase")
	events.queue_free()

	# C. HeroLoadoutScreen roster button unlocks storm_reaper when player holds enough Shades
	SaveManager.shades = 100
	var loadout := (load("res://scenes/characters/hero_loadout_screen.tscn") as PackedScene).instantiate() as HeroLoadoutScreen
	add_child(loadout)
	await get_tree().process_frame
	loadout._switch_subtab(1)
	await get_tree().process_frame
	loadout._on_roster_card_button_pressed("storm_reaper")
	await get_tree().process_frame
	assert_test("storm_reaper" in SaveManager.unlocked_characters, "HeroLoadoutScreen roster action unlocks Storm Reaper with Shades")
	assert_test(SaveManager.active_character_id == "storm_reaper", "Newly unlocked Storm Reaper is selected automatically")
	loadout.queue_free()

	# D. ShopScreen Item3/Item6 stock limits sync accurately to 1 -> 0
	SaveManager.profile_gold = 5000
	SaveManager.refresh_daily_shop_state()
	SaveManager.daily_shop_purchased_items.clear()
	var shop := (load("res://scenes/shops/shop_screen.tscn") as PackedScene).instantiate() as ShopScreen
	add_child(shop)
	await get_tree().process_frame
	var item3_left := shop.get_node_or_null("ScrollContainer/VBox/DailyShopSection/Grid3x2/Item3/VBox/Left") as Label
	var item6_left := shop.get_node_or_null("ScrollContainer/VBox/DailyShopSection/Grid3x2/Item6/VBox/Left") as Label
	assert_test(item3_left != null and item3_left.text == "Purchases left: 1", "Shop Item3 shows accurate initial stock limit (1)")
	assert_test(item6_left != null and item6_left.text == "Purchases left: 1", "Shop Item6 shows accurate initial stock limit (1)")
	if shop.btn_item3:
		shop.btn_item3.pressed.emit()
		await get_tree().process_frame
		assert_test(item3_left != null and item3_left.text == "Purchases left: 0", "Shop Item3 updates to Purchases left: 0 once bought")
	shop.queue_free()

	# E. CollectibleScreen detail modal opens on card tap and closes cleanly
	var coll := (load("res://scenes/collectibles/collectible_screen.tscn") as PackedScene).instantiate() as CollectibleScreen
	add_child(coll)
	await get_tree().process_frame
	var card1: Control = coll.grid_container.get_child(0) as Control if (coll.grid_container and coll.grid_container.get_child_count() > 0) else null
	assert_test(card1 != null, "CollectibleScreen renders Card1")
	if card1:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		card1.gui_input.emit(ev)
		await get_tree().process_frame
		assert_test(coll.has_open_detail_modal(), "Tapping a talent card opens CardDetailModal")
		coll.close_detail_modal()
		await get_tree().process_frame
		assert_test(not coll.has_open_detail_modal(), "close_detail_modal closes CardDetailModal")
	coll.queue_free()

	# F. EnergyReplenishModal Sanctuary Rest caps at max_energy and disables when full
	SaveManager.energy = SaveManager.max_energy
	var erm := (load("res://scenes/ui/energy_replenish_modal.tscn") as PackedScene).instantiate() as EnergyReplenishModal
	add_child(erm)
	await get_tree().process_frame
	assert_test(erm.btn_ad != null and erm.btn_ad.disabled, "Sanctuary Rest disables when energy is already full")
	SaveManager.energy = maxi(0, SaveManager.max_energy - 2)
	erm.refresh_modal()
	erm._on_watch_ad()
	assert_test(SaveManager.energy == SaveManager.max_energy, "Sanctuary Rest caps energy at max_energy instead of overflowing")
	erm.queue_free()

	# G. PlayerProfileModal settings button routes through MainShell settings_requested
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true
	var shell := (load("res://scenes/main/main_shell.tscn") as PackedScene).instantiate()
	add_child(shell)
	await get_tree().process_frame
	var shell_settings_count := [0]
	shell.settings_requested.connect(func(): shell_settings_count[0] += 1)
	shell.top_bar.avatar_clicked.emit()
	await get_tree().process_frame
	assert_test(shell.modal_profile != null and shell.modal_profile.visible, "Avatar tap opens PlayerProfileModal")
	if shell.modal_profile and shell.modal_profile.btn_settings:
		shell.modal_profile.btn_settings.pressed.emit()
		await get_tree().process_frame
		assert_test(not shell.modal_profile.visible and shell_settings_count[0] == 1, "Profile Settings button closes modal and emits settings_requested")
	shell.queue_free()

	# H. GameOverView Card container & accurate Campaign destination label
	var gov := (load("res://scenes/ui/game_over_view.tscn") as PackedScene).instantiate() as GameOverView
	add_child(gov)
	await get_tree().process_frame
	assert_test(gov.get_node_or_null("Card") != null, "GameOverView uses styled Card panel")
	assert_test(gov.btn_sanctuary != null and gov.btn_sanctuary.text == "RETURN TO CAMPAIGN", "GameOverView exit button accurately says RETURN TO CAMPAIGN")
	gov.queue_free()

	# I. SummoningCircleView lock parity with AltarBoard (10 & 11 locked by default, 12 unlocked)
	var scv := SummoningCircleView.new()
	add_child(scv)
	await get_tree().process_frame
	assert_test(scv._is_socket_locked(10) and scv._is_socket_locked(11), "SummoningCircleView locks Core 10 and 11 before Altar Expand")
	assert_test(not scv._is_socket_locked(12), "SummoningCircleView keeps Prime Apex Core (socket 12) unlocked")
	scv.queue_free()

	# J. InventoryView requires 2-tap recycle confirmation
	var inv_v := (load("res://scenes/inventory/inventory_view.tscn") as PackedScene).instantiate() as InventoryView
	add_child(inv_v)
	await get_tree().process_frame
	var temp_rune := ItemInstance.new(ItemDatabase.get_item("fire_rune"))
	GameManager.backpack_items.append(temp_rune)
	inv_v._select_item(temp_rune, "backpack")
	inv_v._on_recycle_pressed()
	assert_test(GameManager.backpack_items.has(temp_rune), "First recycle tap arms confirmation instead of deleting item")
	inv_v._on_recycle_pressed()
	assert_test(not GameManager.backpack_items.has(temp_rune), "Second recycle tap completes item salvage")
	inv_v.queue_free()

	# K. RewardView Floor 5 Boss presents Victory return CTA
	var old_floor := GameManager.floor_number
	GameManager.floor_number = 5
	var rwd5 := (load("res://scenes/ui/reward_view.tscn") as PackedScene).instantiate() as RewardView
	add_child(rwd5)
	await get_tree().process_frame
	rwd5.setup(true)
	assert_test(rwd5.btn_victory_return != null and rwd5.btn_victory_return.visible, "Floor 5 Boss victory exposes Claim Victory & Return to Campaign button")
	GameManager.floor_number = old_floor
	rwd5.queue_free()

	# Restore snapshot cleanly
	SaveManager.shades = snap_shades
	SaveManager.energy = snap_energy
	SaveManager.profile_gold = snap_gold
	SaveManager.unlocked_characters = snap_unlocked
	SaveManager.active_character_id = snap_active
	SaveManager.chapter_stars = snap_stars
	SaveManager.permanent_upgrades = snap_upgrades
	SaveManager.daily_shop_purchased_items = snap_daily
	SaveManager.shop_item_inventory = snap_shop_inv
	SaveManager.talent_cards = snap_talents
	SaveManager.has_completed_initial_character_selection = snap_onboard_char
	SaveManager.has_set_player_name = snap_onboard_name
	SaveManager.save_profile()
	await get_tree().process_frame
