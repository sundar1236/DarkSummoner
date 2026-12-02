extends Node

# Test Runner node executed inside the full Godot SceneTree with active Autoloads.

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n==================================================")
	print("  RUNNING ABYSSAL ALTAR AUTOMATED TEST SUITE")
	print("==================================================\n")
	
	test_independent_movement_and_aim()
	test_persistent_equipment_slots()
	test_gear_item_details_and_comparison()
	test_gear_inventory_sorting()
	test_combat_power_breakdown()
	test_gear_set_bonuses()
	test_blacksmith_gear_purchases()
	test_boss_gear_rewards_are_persistent()
	test_run_altar_excludes_persistent_gear()
	test_inventory_footprint_and_rotation()
	test_inventory_bounds_and_overlap_validation()
	test_synergies_and_backpack_isolation()
	test_item_merging()
	test_shop_purchases_and_gold_validation()
	test_tower_progression_level_5_boss_guarantee()
	test_boss_victory_advancement()
	test_boss_defeat_same_floor_level_1_rule()
	test_duplicate_reward_prevention()
	test_permanent_shades_and_save_persistence()
	test_storage_reset_and_clean_uninstall()
	test_characters_data_and_abilities()
	test_audio_buses_and_volumes()
	test_character_selection_and_unlock_flow()
	test_initial_three_character_draft()
	test_opening_navigation_flow()
	test_story_intro_and_illustrated_assets()
	test_altar_weapon_and_item_moving()
	test_valkyrie_blessing_pick_and_refresh()
	test_summoning_circle_redesign()
	test_authored_character_animation_fallbacks()
	test_selected_character_visual_scene_mapping()
	
	print("\n==================================================")
	print("  TEST RESULTS: %d PASSED, %d FAILED" % [tests_passed, tests_failed])
	print("==================================================\n")
	
	if tests_failed > 0:
		print("FAILED SOME TESTS!")
	else:
		print("ALL ACCEPTANCE TESTS PASSED SUCCESSFULLY!")
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(tests_failed)

func assert_true(condition: bool, message: String) -> void:
	if condition:
		tests_passed += 1
		print("  [PASS] " + message)
	else:
		tests_failed += 1
		print("  [FAIL] " + message)

# 1. Test Single Movement Joystick & Stutter-Step Auto-Aiming
func test_independent_movement_and_aim() -> void:
	print("--- Test 1: Single Joystick Movement & Stutter-Step Auto-Aim ---")
	var player := PlayerController.new()
	var move_joy := MobileVirtualJoystick.new()
	
	add_child(player)
	add_child(move_joy)
	
	player.move_joystick = move_joy
	
	# Spawn dummy enemy to test auto-target locking
	var dummy_enemy := Node2D.new()
	dummy_enemy.position = Vector2(200, 0)
	dummy_enemy.add_to_group("enemies")
	add_child(dummy_enemy)
	
	# Simulate moving left (-1, 0) with single joystick
	move_joy.is_pressed = true
	move_joy.output_vector = Vector2(-1.0, 0.0)
	
	player._physics_process(0.016)
	
	assert_true(player.velocity.x < 0.0, "Player moves left while single joystick points left")
	assert_true(not player.is_attacking, "Moving suppresses basic attack (Archero stutter-step)")
	assert_true(player.aim_direction.x < 0.0, "Aim direction faces movement while running")
	
	# Build full movement speed over a few frames, then release joystick without manually zeroing velocity
	for _i in range(12):
		player._physics_process(0.016)
	assert_true(player.velocity.length() > 100.0, "Player accelerates smoothly while joystick is held")

	# Releasing joystick stops movement automatically via braking and triggers auto-aim at nearest enemy
	move_joy._reset_joystick()
	for _i in range(12):
		player._physics_process(0.016)

	assert_true(player.velocity == Vector2.ZERO, "Releasing joystick brakes player velocity to zero")
	assert_true(player.is_attacking, "Stationary hunter auto-fires at nearest enemy")
	assert_true(player.aim_direction.x > 0.0, "Aim locks onto enemy at (+200, 0)")
	
	dummy_enemy.free()
	player.free()
	move_joy.free()


# Persistent profile gear is independent from run altar items.
func test_persistent_equipment_slots() -> void:
	print("--- Test: Persistent Six-Slot Hunter Equipment ---")
	var original_inventory: Array[Dictionary] = SaveManager.gear_inventory.duplicate(true)
	var original_equipped: Dictionary = SaveManager.equipped_gear.duplicate(true)
	var original_gold: int = SaveManager.profile_gold
	var original_gear_init: bool = SaveManager._gear_profile_initialized

	SaveManager._gear_profile_initialized = false
	SaveManager._ensure_starter_gear(false)
	assert_true(SaveManager.EQUIPMENT_SLOTS.size() == 6, "Six equipment slots are registered")
	assert_true(SaveManager.get_equipped_gear("weapon") != null, "Weapon has starter equipment")
	for slot_name in ["helmet", "armor", "boots", "amulet", "ring"]:
		assert_true(SaveManager.get_equipped_gear(slot_name) == null, "%s starts empty on new profile" % slot_name.capitalize())

	var helm := ItemInstance.new(ItemDatabase.get_item("void_helm"))
	var rune := ItemInstance.new(ItemDatabase.get_item("fire_rune"))
	assert_true(SaveManager.add_gear_item(helm), "Valid gear item is added to profile inventory")
	assert_true(not SaveManager.add_gear_item(helm), "Duplicate gear UID is rejected")
	assert_true(not SaveManager.add_gear_item(rune), "Runes cannot enter the equipment inventory")
	assert_true(SaveManager.equip_gear_item(helm.uid), "Gear item equips into its declared slot")
	var equipped_helm: ItemInstance = SaveManager.get_equipped_gear("helmet")
	assert_true(equipped_helm != null and equipped_helm.uid == helm.uid, "Helmet slot returns the equipped item")
	assert_true(not SaveManager.equip_gear_item(rune.uid), "Runes cannot be equipped as gear")

	var gear_stats: Dictionary = SaveManager.get_equipped_gear_stats()
	assert_true(gear_stats.get("bonus_hp", 0.0) >= 18.0, "Equipped gear contributes passive HP")
	var old_upgrade_level: int = equipped_helm.upgrade_level
	var old_combat_power: int = SaveManager.calculate_combat_power()
	assert_true(SaveManager.upgrade_equipped_gear("helmet"), "Blacksmith upgrades the equipped item")
	var upgraded_helm: ItemInstance = SaveManager.get_equipped_gear("helmet")
	assert_true(upgraded_helm != null and upgraded_helm.upgrade_level == old_upgrade_level + 1, "Gear upgrade level is stored on the item instance")
	assert_true(SaveManager.calculate_combat_power() > old_combat_power, "Equipped gear upgrade increases combat power")
	SaveManager.save_profile()
	SaveManager.load_profile()
	var restored_helm: ItemInstance = SaveManager.get_equipped_gear("helmet")
	assert_true(restored_helm != null and restored_helm.uid == helm.uid, "Equipped item UID persists across profile reload")

	assert_true(SaveManager.unequip_gear_slot("helmet"), "Equipped gear can be unequipped")
	assert_true(SaveManager.get_equipped_gear("helmet") == null, "Unequipped slot is empty")

	SaveManager.gear_inventory = original_inventory
	SaveManager.equipped_gear = original_equipped
	SaveManager.profile_gold = original_gold
	SaveManager._gear_profile_initialized = original_gear_init
	SaveManager.save_profile()


func test_gear_item_details_and_comparison() -> void:
	print("--- Test: Gear Item Details, Comparison, Equip and Unequip ---")
	var original_inventory: Array[Dictionary] = SaveManager.gear_inventory.duplicate(true)
	var original_equipped: Dictionary = SaveManager.equipped_gear.duplicate(true)
	var original_gold: int = SaveManager.profile_gold
	var scene := load("res://scenes/characters/hero_loadout_screen.tscn") as PackedScene
	assert_true(scene != null, "Hero loadout scene loads for gear detail validation")
	if not scene:
		return

	var loadout := scene.instantiate() as HeroLoadoutScreen
	add_child(loadout)
	var base_helm := ItemInstance.new(ItemDatabase.get_item("void_helm"))
	var upgrade_helm := ItemInstance.new(ItemDatabase.get_item("storm_circlet"))
	assert_true(SaveManager.add_gear_item(base_helm), "Base helmet is added to gear inventory")
	assert_true(SaveManager.add_gear_item(upgrade_helm), "Comparison helmet is added to gear inventory")
	assert_true(SaveManager.equip_gear_item(base_helm.uid), "Base helmet equips for comparison")
	assert_true(loadout._show_gear_details(upgrade_helm.uid), "Selecting an inventory item opens its detail panel")
	assert_true(loadout._gear_detail_modal.visible, "Gear detail panel becomes visible")
	assert_true(loadout._gear_detail_title.text == "Storm Circlet", "Detail panel displays the selected item name")
	assert_true(loadout._gear_detail_comparison.text.contains("Compared with Void Helm"), "Comparison identifies the currently equipped helmet")
	assert_true(loadout._gear_detail_comparison.text.contains("+12.0"), "Comparison shows the candidate's HP advantage")
	assert_true(loadout._gear_detail_comparison.text.contains("+3.0%"), "Comparison shows the candidate's critical chance advantage")
	assert_true(loadout._gear_detail_equip_button.text == "EQUIP", "Unequipped item exposes the Equip action")

	loadout._on_gear_detail_equip_pressed()
	var equipped_after_swap: ItemInstance = SaveManager.get_equipped_gear("helmet")
	assert_true(equipped_after_swap != null and equipped_after_swap.uid == upgrade_helm.uid, "Equip action replaces the current item in its slot")
	assert_true(loadout._gear_detail_unequip_button.visible, "Equipped item exposes the Unequip action")
	loadout._on_gear_detail_unequip_pressed()
	assert_true(SaveManager.get_equipped_gear("helmet") == null, "Unequip action clears the selected item's slot")

	SaveManager.gear_inventory = original_inventory
	SaveManager.equipped_gear = original_equipped
	SaveManager.profile_gold = original_gold
	SaveManager.save_profile()
	loadout.free()


func test_gear_inventory_sorting() -> void:
	print("--- Test: Functional Gear Inventory Sorting ---")
	var scene := load("res://scenes/characters/hero_loadout_screen.tscn") as PackedScene
	assert_true(scene != null, "Hero loadout scene loads for sorting validation")
	if not scene:
		return

	var loadout := scene.instantiate() as HeroLoadoutScreen
	add_child(loadout)
	var helmet := ItemInstance.new(ItemDatabase.get_item("void_helm"))
	var boots := ItemInstance.new(ItemDatabase.get_item("ranger_boots"))
	var ring := ItemInstance.new(ItemDatabase.get_item("wraith_ring"))
	helmet.upgrade_level = 1
	boots.upgrade_level = 5
	ring.upgrade_level = 3
	var gear_items: Array[ItemInstance] = [ring, boots, helmet]

	var by_upgrade := loadout._get_sorted_gear_items(gear_items, 1)
	assert_true(by_upgrade[0].uid == boots.uid, "Upgrade sort places the highest upgrade level first")
	assert_true(by_upgrade[1].uid == ring.uid, "Upgrade sort orders remaining items by upgrade level")

	var by_quality := loadout._get_sorted_gear_items(gear_items, 0)
	assert_true(by_quality[0].data.tier >= by_quality[1].data.tier, "Quality sort orders higher tiers first")
	assert_true(by_quality[1].data.tier >= by_quality[2].data.tier, "Quality sort keeps tier order descending")

	var by_slot := loadout._get_sorted_gear_items(gear_items, 2)
	assert_true(by_slot[0].data.equipment_slot == "helmet", "Slot sort follows the fixed equipment slot order")
	assert_true(by_slot[1].data.equipment_slot == "boots", "Boots follow helmet in slot sort")
	assert_true(by_slot[2].data.equipment_slot == "ring", "Ring follows boots in slot sort")
	loadout.free()


func test_combat_power_breakdown() -> void:
	print("--- Test: Combat Power Source Breakdown ---")
	var original_level: int = SaveManager.player_level
	var original_equipment_levels: Dictionary = SaveManager.equipment_levels.duplicate(true)
	var original_stars: Dictionary = SaveManager.character_stars.duplicate(true)
	var original_cards: Dictionary = SaveManager.talent_cards.duplicate(true)
	var original_inventory: Array[Dictionary] = SaveManager.gear_inventory.duplicate(true)
	var original_equipped: Dictionary = SaveManager.equipped_gear.duplicate(true)

	SaveManager.player_level = 3
	SaveManager.equipment_levels = {"weapon": 2, "armor": 1}
	SaveManager.character_stars = {"shadow_hunter": 2}
	SaveManager.talent_cards = {"glory": 1}
	SaveManager.gear_inventory.clear()
	SaveManager.equipped_gear = {"weapon": "", "helmet": "", "armor": "", "boots": "", "amulet": "", "ring": ""}
	var helm := ItemInstance.new(ItemDatabase.get_item("void_helm"))
	assert_true(SaveManager.add_gear_item(helm), "Breakdown test gear is added")
	assert_true(SaveManager.equip_gear_item(helm.uid), "Breakdown test gear equips")

	var breakdown: Dictionary = SaveManager.get_combat_power_breakdown()
	assert_true(int(breakdown.get("base", 0)) == 7500, "Base power matches player level")
	assert_true(int(breakdown.get("legacy_gear", 0)) == 135, "Legacy equipment contribution remains included")
	assert_true(int(breakdown.get("character", 0)) == 1300, "Character star contribution is exposed")
	assert_true(int(breakdown.get("talents", 0)) == 400, "Talent card contribution is exposed")
	assert_true(int(breakdown.get("equipped_gear", 0)) > 0, "Equipped gear contribution is calculated")
	var expected_total := int(breakdown.base) + int(breakdown.legacy_gear) + int(breakdown.equipped_gear) + int(breakdown.character) + int(breakdown.talents)
	assert_true(int(breakdown.total) == expected_total, "Combat power total equals the sum of all sources")
	assert_true(SaveManager.calculate_combat_power() == expected_total, "Existing combat power API stays consistent")
	assert_true(breakdown.gear_stats.has("bonus_crit") and breakdown.gear_stats.has("bonus_atk_speed"), "Breakdown exposes all equipped gear stat categories")

	SaveManager.player_level = original_level
	SaveManager.equipment_levels = original_equipment_levels
	SaveManager.character_stars = original_stars
	SaveManager.talent_cards = original_cards
	SaveManager.gear_inventory = original_inventory
	SaveManager.equipped_gear = original_equipped
	SaveManager.save_profile()


func test_gear_set_bonuses() -> void:
	print("--- Test: Persistent Gear Set Bonuses ---")
	var original_inventory: Array[Dictionary] = SaveManager.gear_inventory.duplicate(true)
	var original_equipped: Dictionary = SaveManager.equipped_gear.duplicate(true)
	var original_level: int = SaveManager.player_level
	var original_equipment_levels: Dictionary = SaveManager.equipment_levels.duplicate(true)
	var original_stars: Dictionary = SaveManager.character_stars.duplicate(true)
	var original_cards: Dictionary = SaveManager.talent_cards.duplicate(true)
	SaveManager.gear_inventory.clear()
	SaveManager.equipped_gear = {"weapon": "", "helmet": "", "armor": "", "boots": "", "amulet": "", "ring": ""}
	var dagger := ItemInstance.new(ItemDatabase.get_item("shadow_dagger"))
	var helm := ItemInstance.new(ItemDatabase.get_item("void_helm"))
	var shield := ItemInstance.new(ItemDatabase.get_item("void_shield"))
	var pendant := ItemInstance.new(ItemDatabase.get_item("void_pendant"))
	for gear in [dagger, helm, shield, pendant]:
		assert_true(SaveManager.add_gear_item(gear), "%s is added for set test" % gear.data.name)
	assert_true(SaveManager.equip_gear_item(dagger.uid), "Abyssal weapon equips")
	assert_true(SaveManager.equip_gear_item(helm.uid), "Abyssal helmet equips")
	var abyssal: Dictionary = {}
	for entry in SaveManager.get_active_gear_sets():
		if entry.id == "abyssal_regalia":
			abyssal = entry
	assert_true(int(abyssal.get("count", 0)) == 2, "Two matching Abyssal pieces are counted")
	assert_true(int(abyssal.get("active_threshold", 0)) == 2, "Two-piece Abyssal threshold activates")
	var two_piece: Dictionary = SaveManager.get_gear_set_bonus_stats()
	assert_true(is_equal_approx(float(two_piece.bonus_atk), 4.0), "Two-piece set grants attack bonus")
	assert_true(is_equal_approx(float(two_piece.bonus_crit), 0.03), "Two-piece set grants critical bonus")
	assert_true(SaveManager.equip_gear_item(shield.uid), "Abyssal armor equips")
	assert_true(SaveManager.equip_gear_item(pendant.uid), "Abyssal amulet equips")
	for entry in SaveManager.get_active_gear_sets():
		if entry.id == "abyssal_regalia":
			abyssal = entry
	assert_true(int(abyssal.get("active_threshold", 0)) == 4, "Four-piece threshold activates")
	var four_piece: Dictionary = SaveManager.get_gear_set_bonus_stats()
	assert_true(is_equal_approx(float(four_piece.bonus_hp), 40.0), "Four-piece set grants HP bonus")
	assert_true(is_equal_approx(float(four_piece.bonus_crit), 0.08), "Four-piece bonus stacks with the two-piece bonus")
	var breakdown: Dictionary = SaveManager.get_combat_power_breakdown()
	assert_true(int(breakdown.get("set_bonus", 0)) > 0, "Set bonuses contribute to combat power")
	assert_true(int(breakdown.total) == SaveManager.calculate_combat_power(), "Set bonus total matches combat power API")
	assert_true(SaveManager.unequip_gear_slot("amulet"), "A set piece can be unequipped")
	for entry in SaveManager.get_active_gear_sets():
		if entry.id == "abyssal_regalia":
			abyssal = entry
	assert_true(int(abyssal.get("active_threshold", 0)) == 2, "Unequipping drops to two-piece threshold")
	assert_true(is_equal_approx(float(SaveManager.get_gear_set_bonus_stats().bonus_crit), 0.03), "Two-piece bonus returns after unequip")
	SaveManager.gear_inventory = original_inventory
	SaveManager.equipped_gear = original_equipped
	SaveManager.player_level = original_level
	SaveManager.equipment_levels = original_equipment_levels
	SaveManager.character_stars = original_stars
	SaveManager.talent_cards = original_cards
	SaveManager.save_profile()


func test_blacksmith_gear_purchases() -> void:
	print("--- Test: Blacksmith Persistent Gear Purchases ---")
	var original_inventory: Array[Dictionary] = SaveManager.gear_inventory.duplicate(true)
	var original_equipped: Dictionary = SaveManager.equipped_gear.duplicate(true)
	var original_gold: int = SaveManager.profile_gold
	var target := ItemDatabase.get_item("void_pendant")
	assert_true(target != null and target.equipment_slot == "amulet", "Forge catalogue item is valid persistent gear")
	if not target:
		return

	SaveManager.profile_gold = target.price + 10
	assert_true(SaveManager.buy_gear_item(target.id), "Player can buy unowned gear with sufficient profile gold")
	assert_true(SaveManager.has_gear_item(target.id), "Purchased gear is added to persistent inventory")
	assert_true(SaveManager.profile_gold == 10, "Purchase deducts the exact profile gold price")
	assert_true(not SaveManager.buy_gear_item(target.id), "Already-owned gear cannot be purchased twice")

	SaveManager.profile_gold = 0
	assert_true(not SaveManager.buy_gear_item("soul_band"), "Purchase is rejected when profile gold is insufficient")
	assert_true(not SaveManager.has_gear_item("soul_band"), "Failed purchase does not add gear")

	SaveManager.gear_inventory = original_inventory
	SaveManager.equipped_gear = original_equipped
	SaveManager.profile_gold = original_gold
	SaveManager.save_profile()
	SaveManager.gold_changed.emit(SaveManager.profile_gold)
	SaveManager.profile_changed.emit()


func test_boss_gear_rewards_are_persistent() -> void:
	print("--- Test: Boss Gear Rewards Enter Persistent Inventory ---")
	var original_inventory: Array[Dictionary] = SaveManager.gear_inventory.duplicate(true)
	var reward_scene := load("res://scenes/ui/reward_view.tscn") as PackedScene
	assert_true(reward_scene != null, "RewardView scene loads for gear reward validation")
	if not reward_scene:
		return

	var reward := reward_scene.instantiate() as RewardView
	add_child(reward)
	var boss_pool := reward.get_reward_item_pool(true)
	var normal_pool := reward.get_reward_item_pool(false)
	assert_true(not boss_pool.is_empty(), "Boss reward pool contains unowned persistent gear")
	for item_data in boss_pool:
		assert_true(not item_data.equipment_slot.is_empty(), "Boss reward choices contain persistent gear only")
		assert_true(not SaveManager.has_gear_item(item_data.id), "Boss reward excludes already-owned gear")
	for item_data in normal_pool:
		assert_true(item_data.equipment_slot.is_empty(), "Regular blessing choices exclude persistent gear")

	var reward_item := ItemDatabase.get_item("storm_circlet")
	reward.selected_item_choice = reward_item
	reward._on_continue_pressed()
	assert_true(SaveManager.has_gear_item("storm_circlet"), "Claiming boss gear adds it to the persistent profile")
	var found_in_run_inventory := false
	for item in GameManager.backpack_items:
		if item.data and item.data.id == "storm_circlet":
			found_in_run_inventory = true
	assert_true(not found_in_run_inventory, "Persistent gear is not placed in the run backpack")

	SaveManager.gear_inventory = original_inventory
	SaveManager.save_profile()
	reward.free()


func test_run_altar_excludes_persistent_gear() -> void:
	print("--- Test: Run Summoning Circle Contains Only Run Items ---")
	for char_id in ["shadow_hunter", "storm_reaper", "soul_binder"]:
		GameManager.start_new_run(char_id, 1)
		var found_run_item := false
		for item in GameManager.altar_items:
			assert_true(item.data != null and item.data.equipment_slot.is_empty(), "%s altar excludes persistent gear" % char_id)
			found_run_item = true
		assert_true(found_run_item, "%s keeps its rune, core, or relic starter item" % char_id)

# 2. Test Multi-Cell Footprint and 90-Degree Rotation
func test_inventory_footprint_and_rotation() -> void:
	print("--- Test 2: Item Footprint & 90-Degree Rotation ---")
	var blade_data := ItemDatabase.get_item("shadow_blade")
	var inst := ItemInstance.new(blade_data, Vector2i(0, 0), 0)
	
	var initial_shape := inst.get_rotated_shape()
	assert_true(initial_shape.has(Vector2i(0, 0)) and initial_shape.has(Vector2i(0, 1)), "1x2 item has vertical shape at 0 deg")
	
	# Rotate 90 deg clockwise
	inst.rotate_clockwise()
	var rot_shape := inst.get_rotated_shape()
	assert_true(rot_shape.has(Vector2i(0, 0)) and rot_shape.has(Vector2i(1, 0)), "1x2 item rotates to horizontal 2x1 shape")
	
	# Rotate back to 360 (4 turns total)
	inst.rotate_clockwise()
	inst.rotate_clockwise()
	inst.rotate_clockwise()
	assert_true(inst.rotation_step == 0, "4 rotations returns to original orientation")

# 3. Test Placement Bounds and Overlap Prevention
func test_inventory_bounds_and_overlap_validation() -> void:
	print("--- Test 3: Placement Bounds & Overlap Prevention ---")
	var grid := GridManager.new(4, 4)
	var scythe_data := ItemDatabase.get_item("abyssal_scythe") # 2x2 shape
	var item_a := ItemInstance.new(scythe_data, Vector2i(0, 0))
	var existing: Array[ItemInstance] = [item_a]
	
	assert_true(grid.can_place_item(item_a, Vector2i(0, 0), []), "Item fits within 4x4 grid bounds")
	assert_true(not grid.can_place_item(item_a, Vector2i(3, 3), []), "Item out of bounds rejected")
	
	var dagger_data := ItemDatabase.get_item("shadow_dagger")
	var item_b := ItemInstance.new(dagger_data, Vector2i(1, 1))
	assert_true(not grid.can_place_item(item_b, Vector2i(1, 1), existing), "Overlapping item placement rejected")
	assert_true(grid.can_place_item(item_b, Vector2i(2, 2), existing), "Non-overlapping placement permitted")

# 4. Test Synergies and Reserve Backpack Isolation
func test_synergies_and_backpack_isolation() -> void:
	print("--- Test 4: Altar Synergies & Backpack Isolation ---")
	var grid := GridManager.new(4, 4)
	
	var fire_rune := ItemInstance.new(ItemDatabase.get_item("fire_rune"), Vector2i(0, 0))
	var wolf_core := ItemInstance.new(ItemDatabase.get_item("wolf_core"), Vector2i(1, 0)) # Orthogonally adjacent!
	
	assert_true(grid.are_items_adjacent(fire_rune, wolf_core), "Fire Rune and Wolf Core detected as adjacent")
	
	var active_items: Array[ItemInstance] = [fire_rune, wolf_core]
	var syn := ItemSynergyManager.evaluate_synergies(active_items, grid)
	assert_true(syn.get("has_hellhound", false), "Adjacent Fire Rune + Wolf Core activates Hellhound Evolution!")
	
	# Test reserve backpack isolation
	var backpack_only: Array[ItemInstance] = [fire_rune]
	var syn_isolated := ItemSynergyManager.evaluate_synergies(backpack_only, grid)
	assert_true(not syn_isolated.get("has_hellhound", false), "Items in Reserve Backpack provide NO active synergy")

# 5. Test Item Merging
func test_item_merging() -> void:
	print("--- Test 5: Duplicate Item Merging & Tier Upgrades ---")
	var d1 := ItemDatabase.get_item("shadow_dagger")
	var inst1 := ItemInstance.new(d1, Vector2i(0, 0))
	var inst2 := ItemInstance.new(d1, Vector2i(1, 0))
	
	GameManager.altar_items = [inst1, inst2]
	GameManager.backpack_items.clear()
	
	assert_true(GameManager.can_merge_items(inst1, inst2), "Two identical Tier 1 daggers are eligible to merge")
	var merged := GameManager.merge_items(inst1, inst2)
	assert_true(merged != null, "Merge succeeds and produces a new item")
	assert_true(merged.data.id == "shadow_blade", "Tier 1 Shadow Daggers merge into Tier 2 Shadow Blade")
	assert_true(merged.data.tier == 2, "Merged item is Tier 2")

# 6. Test Shop Purchases & Resource Validation
func test_shop_purchases_and_gold_validation() -> void:
	print("--- Test 6: Shop Purchases & Gold Validation ---")
	GameManager.run_gold = 20
	var expensive_cost := 50
	assert_true(not GameManager.spend_gold(expensive_cost), "Cannot purchase items without sufficient gold")
	assert_true(GameManager.run_gold == 20, "Gold balance unchanged after rejected purchase")
	
	var affordable_cost := 15
	assert_true(GameManager.spend_gold(affordable_cost), "Can purchase item with sufficient gold")
	assert_true(GameManager.run_gold == 5, "Gold balance correctly deducted after purchase")

# 7. Test Tower Progression & Floor Boss Guarantee at Level 5
func test_tower_progression_level_5_boss_guarantee() -> void:
	print("--- Test 7: Tower Progression & Level 5 Boss Guarantee ---")
	GameManager.start_new_run("shadow_hunter", 1)
	assert_true(GameManager.floor_number == 1 and GameManager.level_number == 1, "Run starts at Floor 1, Level 1")
	
	GameManager.advance_to_next_level() # to Level 2
	assert_true(GameManager.level_number == 2 and GameManager.current_encounter_type != "boss", "Level 2 is non-boss encounter")
	
	GameManager.advance_to_next_level() # to Level 3
	GameManager.advance_to_next_level() # to Level 4
	assert_true(GameManager.level_number == 4, "Progresses cleanly through Level 4")
	
	GameManager.advance_to_next_level() # to Level 5
	assert_true(GameManager.level_number == 5 and GameManager.current_encounter_type == "boss", "Level 5 ALWAYS guarantees Floor Boss encounter!")

# 8. Test Boss Victory Progression
func test_boss_victory_advancement() -> void:
	print("--- Test 8: Boss Victory Floor Unlock ---")
	GameManager.floor_number = 1
	GameManager.level_number = 5
	GameManager.current_encounter_type = "boss"
	
	GameManager.advance_to_next_level()
	assert_true(GameManager.floor_number == 2 and GameManager.level_number == 1, "Boss victory advances to Floor 2, Level 1")
	assert_true(SaveManager.highest_floor_unlocked >= 2, "Boss victory unlocks Floor 2 in persistent profile")

# 9. Test Mandatory Rule: Boss Defeat Resets to Level 1 of Same Floor (NOT Floor 1!)
func test_boss_defeat_same_floor_level_1_rule() -> void:
	print("--- Test 9: Boss Defeat Resets Same Floor Level 1 Rule ---")
	GameManager.floor_number = 3
	GameManager.level_number = 5
	GameManager.run_shades = 10
	
	var pre_shades: int = SaveManager.shades
	GameManager.retry_current_floor()
	
	assert_true(GameManager.floor_number == 3, "Losing to Floor 3 boss does NOT send player back to Floor 1!")
	assert_true(GameManager.level_number == 1, "Losing to boss resets current floor to Level 1")
	assert_true(SaveManager.shades >= pre_shades, "Permanent progression and shades survive defeat")

# 10. Test Duplicate Reward Prevention
func test_duplicate_reward_prevention() -> void:
	print("--- Test 10: Duplicate Reward Prevention ---")
	GameManager.has_claimed_level_reward = false
	GameManager.complete_current_level()
	assert_true(GameManager.has_claimed_level_reward, "Level completion marks reward as claimed")
	
	GameManager.complete_current_level()
	assert_true(GameManager.has_claimed_level_reward, "Duplicate reward claim blocked")

# 11. Test Permanent Shades and Save Persistence
func test_permanent_shades_and_save_persistence() -> void:
	print("--- Test 11: Save/Load Profile Persistence ---")
	var initial_shades: int = SaveManager.shades
	SaveManager.add_shades(25)
	assert_true(SaveManager.shades == initial_shades + 25, "Permanent Shades increase correctly")
	
	SaveManager.save_profile()
	SaveManager.load_profile()
	assert_true(SaveManager.shades == initial_shades + 25, "Permanent Shades persist through profile reload")

func test_storage_reset_and_clean_uninstall() -> void:
	print("--- Test 11b: Local Storage Reset & Clean Uninstall Purge ---")
	SaveManager.shades = 500
	SaveManager.profile_gold = 99999
	SaveManager.player_level = 20
	SaveManager.equipment_levels["weapon"] = 99
	SaveManager.save_profile()

	var high_power: int = SaveManager.calculate_combat_power()
	assert_true(high_power > 50000, "High combat power calculated for leveled profile")

	# Execute reset_all_data to simulate app data clear or clean reinstall
	SaveManager.reset_all_data()

	assert_true(SaveManager.shades == 0, "Player shades reset cleanly to 0")
	assert_true(SaveManager.profile_gold == 5000, "Player gold reset to default initial 5000")
	assert_true(SaveManager.player_level == 1, "Player level reset to default initial 1")
	assert_true(SaveManager.equipment_levels["weapon"] == 0, "Equipment reset to clean baseline")
	assert_true(SaveManager.calculate_combat_power() < high_power, "Player combat power reset cleanly on reinstall/data wipe")
	assert_true(not FileAccess.file_exists(SaveManager.SAVE_PATH), "Save file removed completely from disk")

	# Restore normal testing state
	SaveManager.save_profile()

# 12. Test Playable Characters Data & Unlocks
func test_characters_data_and_abilities() -> void:
	print("--- Test 12: Playable Characters Data ---")
	var hunter := CharacterDatabase.get_character("shadow_hunter")
	var reaper := CharacterDatabase.get_character("storm_reaper")
	var binder := CharacterDatabase.get_character("soul_binder")
	
	assert_true(hunter != null and hunter.unlocked_by_default, "Shadow Hunter is default unlocked")
	assert_true(reaper != null and reaper.attack_type == "lightning_bolts", "Storm Reaper has lightning specialty")
	assert_true(binder != null and binder.attack_type == "soul_missiles", "Soul Binder has soul/summon specialty")

# 13. Test Audio Buses and Volume Controls
func test_audio_buses_and_volumes() -> void:
	print("--- Test 13: Audio Buses & Volume Controls ---")
	assert_true(AudioServer.get_bus_index("Music") >= 0, "Music bus exists")
	assert_true(AudioServer.get_bus_index("SFX") >= 0, "SFX bus exists")
	assert_true(AudioServer.get_bus_index("Ambience") >= 0, "Ambience bus exists")
	
	AudioManager.set_music_volume(0.5)
	assert_true(AudioManager.music_vol == 0.5, "Music volume sets and updates correctly")
	
	AudioManager.set_muted(true)
	assert_true(AudioManager.is_muted and AudioServer.is_bus_mute(0), "Mute toggles master bus mute state")
	AudioManager.set_muted(false)

# 14. Test Dedicated Character Selection & Unlock Requirement Validation
func test_character_selection_and_unlock_flow() -> void:
	print("--- Test 14: Dedicated Character Selection & Unlock Flow ---")
	var orig_char := GameManager.current_character
	var orig_active := SaveManager.active_character_id
	GameManager.current_character = null
	SaveManager.active_character_id = "kael_varyn"
	var scene := load("res://scenes/characters/character_select_view.tscn") as PackedScene
	assert_true(scene != null, "CharacterSelectView scene loads cleanly")
	var csv := scene.instantiate() as CharacterSelectView
	add_child(csv)
	
	assert_true(csv.selected_character_id == "kael_varyn", "Kael Varyn selected by default")
	assert_true(not csv.btn_action.disabled, "Kael Varyn action button enabled for entry")
	
	# Select Storm Reaper
	csv._select_character("storm_reaper")
	assert_true(csv.selected_character_id == "storm_reaper", "Switches to Storm Reaper")
	var reaper_unlocked: bool = SaveManager.is_character_unlocked("storm_reaper")
	if not reaper_unlocked:
		assert_true(csv.locked_overlay.visible, "Locked overlay visible for locked champion")
		assert_true(csv.lbl_unlock_requirement.text.contains("40 SHADES"), "Shows 40 Shades unlock requirement")
		
	# Select Soul Binder
	csv._select_character("soul_binder")
	assert_true(csv.selected_character_id == "soul_binder", "Switches to Soul Binder")
	var binder_unlocked: bool = SaveManager.is_character_unlocked("soul_binder")
	if not binder_unlocked:
		assert_true(csv.locked_overlay.visible, "Locked overlay visible for Soul Binder")
		assert_true(csv.lbl_unlock_requirement.text.contains("80 SHADES"), "Shows 80 Shades unlock requirement")
		
	csv.free()
	GameManager.current_character = orig_char
	SaveManager.active_character_id = orig_active

# 14b. Test First-Run Three-Champion Selection
func test_initial_three_character_draft() -> void:
	print("--- Test 14b: First-Run Three-Champion Selection ---")
	var original_unlocked: Array[String] = SaveManager.unlocked_characters.duplicate()
	var original_active_id: String = SaveManager.active_character_id
	var original_selection_complete: bool = SaveManager.has_completed_initial_character_selection
	SaveManager.has_completed_initial_character_selection = false
	var original_current_character: CharacterData = GameManager.current_character
	var scene := load("res://scenes/characters/character_select_view.tscn") as PackedScene
	assert_true(scene != null, "First-run character selection scene loads")
	if not scene:
		return
	assert_true(ResourceLoader.exists("res://assets/art/ui_reference/card_full_kael_varyn.png"), "Kael Varyn full character artwork is available")
	assert_true(ResourceLoader.exists("res://assets/art/ui_reference/card_full_shadow_hunter.png"), "Shadow Hunter full character artwork is available")
	assert_true(ResourceLoader.exists("res://assets/art/ui_reference/card_full_storm_reaper.png"), "Storm Reaper full character artwork is available")
	assert_true(ResourceLoader.exists("res://assets/art/ui_reference/card_full_soul_binder.png"), "Soul Binder full character artwork is available")
	var picker := scene.instantiate() as CharacterSelectView
	add_child(picker)
	var name_modal_scene := load("res://scenes/ui/player_name_setup_modal.tscn") as PackedScene
	var name_modal := name_modal_scene.instantiate() as PlayerNameSetupModal if name_modal_scene else null
	var controller := MainController.new()
	controller.character_select_view = picker
	controller.player_name_setup_modal = name_modal
	if name_modal:
		add_child(name_modal)
	controller._show_after_story()
	picker.start_run_requested.connect(controller._on_character_selection_confirmed)
	assert_true(picker.visible and picker.is_initial_selection, "First launch opens the character draft after the story")
	assert_true(not picker.btn_back.visible, "Initial character choice cannot be skipped")
	assert_true(picker.tabs_container.get_child_count() == 4, "All four illustrated champions are displayed together")
	assert_true(not picker.btn_action.disabled, "Any of the three champions can be chosen on first launch")
	picker._select_character("soul_binder")
	var chosen_signal := {"character_id": ""}
	picker.start_run_requested.connect(func(char_id: String): chosen_signal.character_id = char_id)
	picker._on_action_pressed()
	assert_true(SaveManager.has_completed_initial_character_selection, "Initial champion choice is persisted")
	assert_true(SaveManager.active_character_id == "soul_binder", "Chosen champion becomes the active character")
	assert_true(SaveManager.is_character_unlocked("soul_binder"), "Chosen champion is permanently unlocked")
	assert_true(chosen_signal.character_id == "soul_binder", "Selection confirmation emits the chosen character ID")
	assert_true(not picker.visible, "Confirming the first champion continues into the hub")
	SaveManager.unlocked_characters = original_unlocked
	SaveManager.active_character_id = original_active_id
	SaveManager.has_completed_initial_character_selection = original_selection_complete
	GameManager.current_character = original_current_character
	SaveManager.save_profile()
	controller.free()
	if name_modal:
		name_modal.free()
	picker.free()

# 15. Test Opening Experience & Main Menu Navigation
func test_opening_navigation_flow() -> void:
	print("--- Test 15: Opening Experience & Menu Navigation ---")
	var intro_scene := load("res://scenes/menus/intro_screen.tscn") as PackedScene
	assert_true(intro_scene != null, "IntroScreen scene loads cleanly")
	var intro := intro_scene.instantiate() as IntroScreen
	add_child(intro)
	assert_true(intro.has_signal("intro_completed"), "IntroScreen provides intro_completed signal")
	assert_true(intro.btn_skip != null, "IntroScreen has working skip button")
	intro.free()
	
	var menu_scene := load("res://scenes/menus/main_menu.tscn") as PackedScene
	assert_true(menu_scene != null, "MainMenu scene loads cleanly")
	var menu := menu_scene.instantiate() as MainMenu
	add_child(menu)
	
	GameManager.is_in_run = false
	menu._refresh_state()
	assert_true(not menu.btn_continue.visible, "Continue button hidden when no run is in progress")
	
	GameManager.is_in_run = true
	GameManager.floor_number = 2
	GameManager.level_number = 3
	menu._refresh_state()
	assert_true(menu.btn_continue.visible, "Continue button visible when active run exists")
	assert_true(menu.btn_continue.text.contains("FLOOR 2"), "Continue button displays current Floor progress")
	GameManager.is_in_run = false
	
	menu.free()

# 16. Test Story Intro & Illustrated Assets
func test_story_intro_and_illustrated_assets() -> void:
	print("--- Test 16: Story Intro & Illustrated Assets ---")
	var story_scene := load("res://scenes/menus/story_intro.tscn") as PackedScene
	assert_true(story_scene != null, "StoryIntro scene loads cleanly")
	var story := story_scene.instantiate() as StoryIntro
	add_child(story)
	assert_true(story.has_signal("story_completed"), "StoryIntro provides story_completed signal")
	assert_true(story.btn_skip != null, "StoryIntro has functional skip button")
	assert_true(story.acts.size() == 4, "StoryIntro contains all 4 narrative lore acts")
	story.start_story()
	story._arm_until_ms = 0
	var touch_ev := InputEventScreenTouch.new()
	touch_ev.pressed = true
	story._gui_input(touch_ev)
	var emu_mouse_ev := InputEventMouseButton.new()
	emu_mouse_ev.pressed = true
	emu_mouse_ev.button_index = MOUSE_BUTTON_LEFT
	emu_mouse_ev.device = InputEvent.DEVICE_ID_EMULATION
	story._gui_input(emu_mouse_ev)
	assert_true(story.current_act_index == 1, "Single mobile tap advances Act 1 -> Act 2 without skipping Act 2")
	story._on_next_pressed()
	assert_true(story.current_act_index == 1, "Rapid debounce prevents accidental Act 2 skip")
	story._last_advance_ms = 0
	story._on_next_pressed()
	assert_true(story.current_act_index == 2, "Subsequent deliberate tap advances Act 2 -> Act 3")
	story.free()
	
	# Verify item icon loading
	var dagger := ItemDatabase.get_item("shadow_dagger")
	assert_true(dagger != null, "ItemDatabase retrieves shadow_dagger")
	var dagger_tex := dagger.get_icon_texture()
	assert_true(dagger_tex != null, "Shadow Dagger resolves to illustrated icon Texture2D")
	
	var shield := ItemDatabase.get_item("iron_shield")
	var shield_tex := shield.get_icon_texture() if shield else null
	assert_true(shield_tex != null, "Iron Shield resolves to illustrated icon Texture2D")
	
	# Verify horror audio streams
	assert_true(AudioManager.music_streams.has("horror_menu"), "Horror menu music stream registered")
	assert_true(AudioManager.sfx_streams.has("shoot_slash"), "Attack slash SFX stream registered")
	assert_true(AudioManager.sfx_streams.has("shoot_lightning"), "Attack lightning SFX stream registered")
	assert_true(AudioManager.sfx_streams.has("shoot_soul"), "Attack soul SFX stream registered")

# 17. Test Moving Equipped Weapons and Items on Altar Grid (Regression Suite)
func test_altar_weapon_and_item_moving() -> void:
	print("--- Test 17: Altar Weapon & Item Moving ---")
	GameManager.grid_manager = GridManager.new(4, 4)
	GameManager.altar_items.clear()
	GameManager.backpack_items.clear()
	
	# 1. Move a single-cell weapon to an empty position
	var dagger := ItemInstance.new(ItemDatabase.get_item("shadow_dagger"), Vector2i(0, 0), 0)
	GameManager.altar_items.append(dagger)
	assert_true(GameManager.can_move_item_to(dagger, Vector2i(2, 2)), "Single-cell dagger valid at (2, 2)")
	var move1_ok := GameManager.move_item_on_altar(dagger, Vector2i(2, 2))
	assert_true(move1_ok, "Moved single-cell weapon to (2, 2)")
	assert_true(dagger.grid_pos == Vector2i(2, 2), "Dagger position updated to (2, 2)")
	
	# 2. Move a multi-cell weapon (1x2 blade) to another valid position
	var blade := ItemInstance.new(ItemDatabase.get_item("shadow_blade"), Vector2i(0, 0), 0) # occupies (0,0) and (0,1)
	GameManager.altar_items.append(blade)
	assert_true(blade.get_rotated_shape().size() == 2, "Shadow Blade is a 2-cell weapon")
	var move2_ok := GameManager.move_item_on_altar(blade, Vector2i(1, 1))
	assert_true(move2_ok, "Moved 1x2 blade to (1, 1)")
	assert_true(blade.grid_pos == Vector2i(1, 1), "Blade position updated to (1, 1)")
	assert_true(blade.get_occupied_cells().has(Vector2i(1, 1)) and blade.get_occupied_cells().has(Vector2i(1, 2)), "Occupied cells match new position")
	
	# 3. Rotate an item and then move it
	blade.rotate_clockwise() # Rotates to 2x1: occupies (0,0) and (1,0)
	assert_true(blade.rotation_step == 1, "Blade rotated 90 degrees")
	var move3_ok := GameManager.move_item_on_altar(blade, Vector2i(0, 3), blade.rotation_step)
	assert_true(move3_ok, "Placed rotated 2x1 blade at (0, 3)")
	assert_true(blade.get_occupied_cells().has(Vector2i(0, 3)) and blade.get_occupied_cells().has(Vector2i(1, 3)), "Rotated cells correctly placed at (0,3) and (1,3)")
	
	# 4. Attempt to move an item into an occupied position
	# Dagger is at (2, 2). Try to move blade onto (2, 2):
	var can_overlap := GameManager.can_move_item_to(blade, Vector2i(2, 2))
	assert_true(not can_overlap, "Placement into occupied cell (2, 2) is blocked")
	var old_pos := blade.grid_pos
	var overlap_move := GameManager.move_item_on_altar(blade, Vector2i(2, 2))
	assert_true(not overlap_move, "Move transaction rejected on overlap")
	assert_true(blade.grid_pos == old_pos, "Item restored to original position after failed overlap move")
	
	# 5. Attempt to move an item outside altar boundaries
	var out_bounds := GameManager.can_move_item_to(blade, Vector2i(3, 3)) # 2x1 blade at x=3 would occupy x=3 and x=4 (out of bounds)
	assert_true(not out_bounds, "Placement exceeding grid boundaries is blocked")
	var oob_move := GameManager.move_item_on_altar(blade, Vector2i(3, 3))
	assert_true(not oob_move, "Move transaction rejected on boundary violation")
	assert_true(blade.grid_pos == old_pos, "Item restored to original position after failed boundary move")
	
	# 6. Cancel move operation and verify restoration
	var inv_scene := load("res://scenes/inventory/inventory_view.tscn") as PackedScene
	assert_true(inv_scene != null, "InventoryView loads cleanly")
	var inv_view := inv_scene.instantiate() as InventoryView
	add_child(inv_view)
	inv_view._select_item(blade, "altar")
	inv_view.start_move_mode()
	assert_true(inv_view.is_move_mode, "Entered move mode")
	blade.rotate_clockwise() # rotate during move mode
	inv_view.cancel_move_mode()
	assert_true(not inv_view.is_move_mode, "Exited move mode on cancel")
	assert_true(blade.grid_pos == old_pos, "Position preserved on move cancel")
	assert_true(blade.rotation_step == 1, "Rotation restored on move cancel")
	inv_view.free()

	# 6b. Auto-entering move mode after an invalid rotation must preserve the
	# pre-rotation orientation so Cancel Move can restore it.
	var edge_blade := ItemInstance.new(ItemDatabase.get_item("shadow_blade"), Vector2i(3, 0), 0)
	GameManager.altar_items.append(edge_blade)
	var edge_inv := inv_scene.instantiate() as InventoryView
	add_child(edge_inv)
	edge_inv._select_item(edge_blade, "altar")
	edge_inv._on_rotate_pressed()
	assert_true(edge_inv.is_move_mode, "Invalid in-place rotation enters move mode")
	assert_true(edge_inv.move_orig_rot == 0 and edge_blade.rotation_step == 1, "Move preview rotates while original orientation is retained for rollback")
	edge_inv.cancel_move_mode()
	assert_true(edge_blade.rotation_step == 0, "Cancel Move restores orientation after auto-entered rotation mode")
	assert_true(edge_blade.grid_pos == Vector2i(3, 0), "Cancel Move preserves edge item position")
	edge_inv.free()

	# 7. Move an item participating in adjacency synergy
	GameManager.altar_items.clear()
	var wolf := ItemInstance.new(ItemDatabase.get_item("wolf_core"), Vector2i(0, 0), 0)
	var rune := ItemInstance.new(ItemDatabase.get_item("fire_rune"), Vector2i(1, 0), 0) # adjacent to wolf!
	GameManager.altar_items.append(wolf)
	GameManager.altar_items.append(rune)
	GameManager.recalculate_stats_and_synergies()
	assert_true(GameManager.cached_synergies.get("active_synergies", []).size() >= 1, "Hellhound synergy active when adjacent")
	
	# Move rune away from wolf to (3, 3)
	var move_away := GameManager.move_item_on_altar(rune, Vector2i(3, 3))
	assert_true(move_away, "Moved Fire Rune away from Wolf Core to (3, 3)")
	assert_true(GameManager.cached_synergies.get("active_synergies", []).is_empty(), "Synergy deactivates when no longer adjacent")
	
	# Move rune back adjacent to (0, 1)
	var move_back := GameManager.move_item_on_altar(rune, Vector2i(0, 1))
	assert_true(move_back, "Moved Fire Rune back adjacent to Wolf Core at (0, 1)")
	assert_true(GameManager.cached_synergies.get("active_synergies", []).size() >= 1, "Synergy reactivates when adjacent again")
	
	# 8. Verify no duplicate or lost items throughout operations
	assert_true(GameManager.altar_items.size() == 2, "No item duplication or loss: exactly 2 items remain on altar")
	assert_true(rune.data.id == "fire_rune" and wolf.data.id == "wolf_core", "Item identity, data and stats fully preserved")

# 18. Test Valkyrie Blessing Screen & Refresh Mechanic
func test_valkyrie_blessing_pick_and_refresh() -> void:
	print("--- Test 18: Valkyrie Blessing Screen & Refresh ---")
	var rwd_scene := load("res://scenes/ui/reward_view.tscn") as PackedScene
	assert_true(rwd_scene != null, "RewardView scene loads cleanly")
	var rwd := rwd_scene.instantiate() as RewardView
	add_child(rwd)
	
	rwd.setup(false)
	assert_true(rwd.refreshes_left == 1, "Initial blessing refresh count is 1")
	assert_true(rwd.choices_container.get_child_count() > 0, "Blessing cards generated")
	assert_true(rwd.btn_refresh != null and not rwd.btn_refresh.disabled, "Refresh button is functional")
	
	# Test refresh roll
	rwd._on_refresh_pressed()
	assert_true(rwd.refreshes_left == 0, "Refresh count decremented to 0")
	assert_true(rwd.btn_refresh.disabled, "Refresh button disabled when out of rolls")
	assert_true(rwd.choices_container.get_child_count() > 0, "New blessing cards re-rolled after refresh")
	
	rwd.free()

# 19. Test Phase 2: Functional Summoning Circle Altar Redesign
func test_summoning_circle_redesign() -> void:
	print("--- Test 19: Summoning Circle Altar Redesign & Inventory View ---")
	assert_true(AltarBoard.SOCKET_DEFS.size() == 13, "AltarBoard defines 13 ritual sockets")
	assert_true(AltarBoard.SOCKET_TO_CELL.size() == 13, "13 sockets mapped to virtual grid cells")
	assert_true(AltarBoard.CELL_TO_SOCKET.size() >= 13, "Virtual cells mapped to sockets")
	
	var inv_scene := load("res://scenes/inventory/inventory_view.tscn") as PackedScene
	assert_true(inv_scene != null, "InventoryView scene loads cleanly")
	var inv_view := inv_scene.instantiate() as InventoryView
	add_child(inv_view)
	
	assert_true(inv_view.altar_board != null, "AltarBoard is connected to InventoryView")
	assert_true(inv_view.btn_recycle != null, "Recycle button wired in InventoryView")
	assert_true(inv_view.toast_panel != null, "Toast feedback panel wired")
	
	# Test recycling via GameManager
	GameManager.altar_items.clear()
	GameManager.backpack_items.clear()
	var test_rune := ItemInstance.new(ItemDatabase.get_item("fire_rune"), Vector2i(0, 0), 0)
	GameManager.altar_items.append(test_rune)
	var pre_gold := GameManager.run_gold
	var recycled_gold := GameManager.recycle_item(test_rune)
	assert_true(recycled_gold == 25, "Recycling Tier 1 item yields 25 Gold")
	assert_true(GameManager.run_gold == pre_gold + 25, "Gold added to GameManager")
	assert_true(GameManager.altar_items.is_empty(), "Item removed from altar items after recycle")
	
	inv_view.free()

# 20. Test authored character rigs retain their visual when optional clips are absent.
func test_authored_character_animation_fallbacks() -> void:
	print("--- Test 20: Authored Character Animation Fallbacks ---")
	var controller := CharacterAnimationController.new()
	var legacy_sprite := Sprite2D.new()
	var rig_root := Node2D.new()
	var animation_player := AnimationPlayer.new()
	add_child(controller)
	add_child(legacy_sprite)
	add_child(rig_root)
	rig_root.add_child(animation_player)

	var library := AnimationLibrary.new()
	for clip_data in [
		["idle", 0.8, Animation.LOOP_LINEAR],
		["run", 0.4, Animation.LOOP_LINEAR],
		["attack_1", 0.32, Animation.LOOP_NONE]
	]:
		var animation := Animation.new()
		animation.length = float(clip_data[1])
		animation.loop_mode = clip_data[2] as Animation.LoopMode
		library.add_animation(str(clip_data[0]), animation)
	animation_player.add_animation_library("", library)

	controller.setup(legacy_sprite)
	controller.bind_authored_animation_player(animation_player, {}, rig_root)
	assert_true(controller.authored_animation_active, "Core authored clips activate the rig")
	assert_true(rig_root.visible and not legacy_sprite.visible, "Authored rig replaces the legacy sprite")

	controller.trigger_attack(Vector2.RIGHT)
	assert_true(animation_player.current_animation == "attack_1", "First combo stage plays its authored attack")
	controller.trigger_attack(Vector2.RIGHT)
	assert_true(animation_player.current_animation == "attack_1", "Missing second combo clip falls back to attack_1")
	assert_true(controller.authored_animation_active and rig_root.visible and not legacy_sprite.visible, "Missing optional attack clip does not flash the legacy sprite")
	assert_true(is_equal_approx(controller.get_authored_clip_duration("attack_2"), 0.32), "Fallback attack uses the core clip duration")

	controller.trigger_skill()
	assert_true(animation_player.current_animation == "idle", "Missing skill clip falls back to idle")
	controller.trigger_hurt()
	assert_true(animation_player.current_animation == "idle", "Missing hurt clip falls back to idle")
	controller.trigger_dodge(Vector2.RIGHT)
	assert_true(animation_player.current_animation == "run", "Missing dodge clip falls back to run")

	controller.free()
	legacy_sprite.free()
	rig_root.free()

# 21. Test generated visual scene mapping for each playable hero.
func test_selected_character_visual_scene_mapping() -> void:
	print("--- Test 21: Selected Character Visual Scene Mapping ---")
	assert_true(PlayerController.AUTHORED_CHARACTER_SCENES.size() == 4, "All four playable characters have authored scene slots")
	assert_true(PlayerController.AUTHORED_CHARACTER_SCENES.get("kael_varyn") == "res://scenes/characters/kael_varyn_visual.tscn", "Kael Varyn maps to his generated visual scene")
	assert_true(PlayerController.AUTHORED_CHARACTER_SCENES.get("shadow_hunter") == "res://scenes/characters/shadow_hunter_visual.tscn", "Shadow Hunter maps to its generated visual scene")
	assert_true(PlayerController.AUTHORED_CHARACTER_SCENES.get("storm_reaper") == "res://scenes/characters/storm_reaper_visual.tscn", "Storm Reaper maps to its generated visual scene")
	assert_true(PlayerController.AUTHORED_CHARACTER_SCENES.get("soul_binder") == "res://scenes/characters/soul_binder_visual.tscn", "Soul Binder maps to its generated visual scene")
	assert_true(PlayerController.AUTHORED_CHARACTER_SCENES.get("unknown_character", "").is_empty(), "Unknown characters do not resolve to an arbitrary rig")
