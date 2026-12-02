extends Node

const FloorOneEncounterDirectorClass = preload("res://scripts/combat/floor_one_encounter_director.gd")
const FloorOneLootDirectorClass = preload("res://scripts/combat/floor_one_loot_director.gd")

# Automated Regression & Feature Test Suite for Phase 5:
# BattleArena HUD, Single-Stick Controls, In-Run XP, Soul Echo Draft Modal,
# Skill Progression & Stat Application, Feedback, and Combat Lifecycle.

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n==================================================")
	print("  RUNNING PHASE 5 COMBAT, HUD & SKILLS TEST SUITE")
	print("==================================================\n")
	
	test_single_stick_and_touch_safety()
	test_player_hit_grace_window()
	test_projectile_collision_roles_and_homing_filter()
	test_floor_theme_selection()
	test_floor_one_encounter_director()
	test_floor_one_room_collision_and_navigation()
	test_floor_one_gear_drop_rules()
	test_floor_one_combat_telemetry()
	test_floor_one_starting_damage_budget()
	test_floor_one_memory_trial_contract()
	test_dominion_room_layout()
	test_floor_enemy_composition()
	test_difficulty_scaling_and_mini_boss()
	test_boss_final_phase_thresholds()
	test_hud_reactivity_and_game_speed()
	test_combat_wave_progression()
	test_xp_progression_and_level_up()
	test_soul_echo_draft_modal_and_offers()
	test_skill_evolution_combinations()
	test_skill_stat_application_and_progression()
	test_learned_skills_drawer()
	test_combat_feedback_announcements()
	test_hero_active_skill_identity_feedback()
	test_pause_confirmation_and_defeat_revive()
	await test_revive_respawn_and_skill_accumulation()
	test_hero_and_floor_balance_parity()
	test_early_balance_and_xp_pacing()
	
	print("\n==================================================")
	print("  PHASE 5 TEST RESULTS: %d PASSED, %d FAILED" % [tests_passed, tests_failed])
	print("==================================================\n")
	
	if tests_failed > 0:
		print("FAILED SOME PHASE 5 TESTS!")
	else:
		print("SUCCESS: All Phase 5 assertions passed successfully!")
		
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

# 1. Test Dual-Stick Independent Controls & Input Safety
func test_boss_final_phase_thresholds() -> void:
	print("--- Boss Final Phase Escalation ---")
	var source := (load("res://scripts/combat/boss_controller.gd") as Script).get_source_code()
	assert_true(source.contains("is_final_phase = true"), "Boss enters final phase once")
	assert_true(source.contains("(hp / max_hp) <= 0.25"), "Final phase triggers at quarter health")
	assert_true(source.contains("attack_cooldown = 1.15"), "Final phase increases attack cadence")
	assert_true(source.contains("move_speed *= 1.18"), "Final phase increases movement pressure")
	assert_true(source.contains("18 if is_final_phase"), "Final phase adds nova projectiles")

func test_single_stick_and_touch_safety() -> void:
	print("--- 1. Single-Stick Archero Controls & Input Safety ---")
	var player := PlayerController.new()
	var move_joy := MobileVirtualJoystick.new()

	add_child(player)
	add_child(move_joy)
	player.move_joystick = move_joy

	# Moving left moves the hunter and suppresses the basic attack.
	move_joy.touch_index = 0
	move_joy.is_pressed = true
	move_joy.output_vector = Vector2(-1.0, 0.0)
	player._physics_process(0.016)

	assert_true(player.velocity.x < 0.0, "Single joystick moves the player left")
	assert_true(player.aim_direction.x < 0.0, "While moving, the hunter faces the movement direction")
	assert_true(not player.is_attacking, "Movement suppresses basic attacks")

	# Releasing the joystick brakes cleanly to zero instead of drifting across the arena.
	move_joy.touch_index = 0
	move_joy.is_pressed = true
	move_joy.output_vector = Vector2(1.0, 0.0)
	for _i in range(10):
		player._physics_process(0.016)
	var peak_right_vel: float = player.velocity.x
	assert_true(peak_right_vel > 10.0, "Holding right accelerates the player rightward")
	move_joy._reset_joystick()
	for _i in range(25):
		player._physics_process(0.016)
	assert_true(player.velocity.length() < 0.01, "Releasing the joystick brakes cleanly to rest instead of drifting")

	# Releasing the only stick allows stationary auto-targeting.
	move_joy._reset_joystick()
	player.velocity = Vector2.ZERO
	var enemy := Node2D.new()
	enemy.add_to_group("enemies")
	enemy.global_position = Vector2(120.0, 0.0)
	add_child(enemy)
	player._physics_process(0.016)

	assert_true(player.is_attacking, "Hunter automatically attacks a nearby enemy while stationary")
	assert_true(player.aim_direction.x > 0.0, "Hunter automatically aims toward the nearest enemy")

	# A touch release over any UI control still resets the movement joystick via _input.
	move_joy.touch_index = 2
	move_joy.is_pressed = true
	var release_ev := InputEventScreenTouch.new()
	release_ev.index = 2
	release_ev.pressed = false
	move_joy._input(release_ev)
	assert_true(not move_joy.is_pressed and move_joy.touch_index == -1, "Touch release cancels a stuck movement joystick")

	player.free()
	move_joy.free()
	enemy.free()

# 2. Test projectile collision roles and living homing targets.

func test_player_hit_grace_window() -> void:
	print("--- Player Multi-Hit Protection ---")
	var original_hp: float = GameManager.player_hp
	var original_max_hp: float = GameManager.player_max_hp
	GameManager.start_new_run("kael_varyn", 1)
	var player := PlayerController.new()
	add_child(player)
	var hp_before: float = GameManager.player_hp
	player.take_player_damage(14.0)
	var hp_after_first: float = GameManager.player_hp
	player.take_player_damage(14.0)
	assert_true(is_equal_approx(hp_before - hp_after_first, 14.0), "First accepted hit applies the expected damage on an unarmoured baseline")
	assert_true(is_equal_approx(GameManager.player_hp, hp_after_first), "Follow-up projectile in the same burst is ignored during hit grace")
	player.hit_grace_timer = 0.0
	player.take_player_damage(14.0)
	assert_true(is_equal_approx(GameManager.player_hp, hp_after_first - 14.0), "A new hit applies after the short grace window expires")
	player.free()
	GameManager.player_hp = original_hp
	GameManager.player_max_hp = original_max_hp
	GameManager.player_hp_changed.emit(GameManager.player_hp, GameManager.player_max_hp)

func test_projectile_collision_roles_and_homing_filter() -> void:
	print("--- 2. Projectile Collision Roles & Homing Target Validation ---")
	var projectile := ProjectileController.new()
	add_child(projectile)
	projectile.setup(12.0, false, Vector2.LEFT, 320.0, "enemy", false)

	assert_true(not projectile.is_player_projectile, "Enemy projectile keeps its enemy role after setup")
	assert_true(projectile.collision_layer == 8, "Enemy projectile uses the EnemyProjectile collision layer")
	assert_true(projectile.collision_mask == (1 | 16), "Enemy projectile only detects player and arena walls")

	var player_projectile := ProjectileController.new()
	add_child(player_projectile)
	player_projectile.setup(12.0, false, Vector2.RIGHT, 600.0, "soul", true)
	assert_true(player_projectile.collision_layer == 4, "Player projectile uses the PlayerProjectile collision layer")
	assert_true(player_projectile.collision_mask == (2 | 16), "Player projectile detects enemies and arena walls")

	var dead_enemy := EnemyController.new()
	dead_enemy.is_dead = true
	dead_enemy.hp = 0.0
	var living_enemy := EnemyController.new()
	living_enemy.is_dead = false
	living_enemy.hp = 10.0
	var dead_boss := BossController.new()
	dead_boss.is_dead = true
	dead_boss.hp = 0.0

	assert_true(not player_projectile._is_valid_enemy_target(dead_enemy), "Homing ignores enemies already marked dead")
	assert_true(not player_projectile._is_valid_enemy_target(dead_boss), "Homing ignores defeated bosses")
	assert_true(player_projectile._is_valid_enemy_target(living_enemy), "Homing accepts a living enemy")

	projectile.free()
	player_projectile.free()
	dead_enemy.free()
	living_enemy.free()
	dead_boss.free()

# 3. Test floor-specific arena palettes.
func test_floor_theme_selection() -> void:
	print("--- 3. Floor Theme Selection ---")
	var background := ArenaBackground.new()
	background.set_floor_theme(1)
	var first_theme_name: String = background.floor_theme_name
	var first_rune_color: Color = background.rune_color

	background.set_floor_theme(2)
	assert_true(background.floor_theme_name == "Ember Catacombs", "Floor 2 selects the Ember Catacombs theme")
	assert_true(background.rune_color != first_rune_color, "Floor 2 uses a distinct rune palette")

	background.set_floor_theme(3)
	assert_true(background.floor_theme_name == "Frostbound Crypt", "Floor 3 selects the Frostbound Crypt theme")
	background.set_floor_theme(4)
	assert_true(background.floor_theme_name == "Blighted Sanctum", "Floor 4 selects the Blighted Sanctum theme")
	background.set_floor_theme(5)
	assert_true(background.floor_theme_name == "Crimson Throne", "Floor 5 selects the Crimson Throne theme")
	background.set_floor_theme(6)
	assert_true(background.floor_theme_name == first_theme_name, "Floor themes cycle predictably after the fifth floor")
	background.free()

# 4. Test floor-specific enemy group composition.

func test_floor_one_room_collision_and_navigation() -> void:
	print("--- Floor 1 Physical Room and Navigation ---")
	var room_script := load("res://scripts/combat/arena_room_layout.gd")
	var room = room_script.new()
	add_child(room)
	room.set_room_context(1, 1, "combat")
	assert_true(room.obstacle_rects.size() == 2, "Threshold room has two authored collision obstacles")
	assert_true(room.is_position_blocked(Vector2(174, 437), 18.0), "Pillar footprint blocks movement with a safe collision margin")
	assert_true(not room.is_position_blocked(Vector2(360, 780), 18.0), "Player starting position remains clear")
	var safe_spawn: Vector2 = room.get_safe_spawn_position(Vector2(174, 437))
	assert_true(not room.is_position_blocked(safe_spawn), "Enemy spawn resolver never returns an obstacle position")
	var steered: Vector2 = room.get_steered_velocity(Vector2(115, 437), Vector2.RIGHT * 150.0)
	assert_true(steered.length() > 0.0 and absf(steered.normalized().y) > 0.9, "Enemy steering chooses a clear route around a pillar")
	room.set_room_context(1, 5, "boss")
	assert_true(room.obstacle_rects.size() == 2, "Guardian arena keeps side pillars and a central lane")
	room.free()

func test_floor_one_gear_drop_rules() -> void:
	print("--- Floor 1 Gear Drop Economy ---")
	assert_true(is_equal_approx(FloorOneLootDirectorClass.get_drop_chance("swarmer"), 0.035), "Swarmer gear drop chance stays low")
	assert_true(is_equal_approx(FloorOneLootDirectorClass.get_drop_chance("charger"), 0.085), "Charger reward chance reflects its higher threat")
	assert_true(FloorOneLootDirectorClass.roll_enemy_drop("swarmer", 0.99).is_empty(), "High roll does not grant an ordinary enemy gear drop")
	assert_true(not FloorOneLootDirectorClass.roll_enemy_drop("mini_boss", 0.99).is_empty(), "Abyssal Champion guarantees a common gear drop")
	assert_true(FloorOneLootDirectorClass.roll_guardian_drop(0) == "shadow_blade", "Hollow Sentinel reward table begins with a tier-two weapon")
	assert_true(FloorOneLootDirectorClass.GUARDIAN_REWARDS.size() == 6, "Guardian reward table covers multiple equipment slots")
	assert_true(ItemDatabase.get_item("shadow_blade").tier == 2, "Guardian weapon reward is a real tier-two equipment item")

func test_floor_one_combat_telemetry() -> void:
	print("--- Floor 1 Damage Telemetry ---")
	var original_hp := GameManager.player_hp
	var original_max_hp := GameManager.player_max_hp
	var old_dealt := GameManager.run_damage_dealt
	var old_received := GameManager.run_damage_received
	var old_crits := GameManager.run_critical_hits
	var old_hits := GameManager.run_hits_received
	GameManager.player_max_hp = 100.0
	GameManager.player_hp = 100.0
	GameManager.run_damage_dealt = 0.0
	GameManager.run_damage_received = 0.0
	GameManager.run_critical_hits = 0
	GameManager.run_hits_received = 0
	GameManager.record_damage_dealt(18.0, true)
	GameManager.damage_player(10.0)
	var report := GameManager.get_run_combat_report()
	assert_true(is_equal_approx(float(report.damage_dealt), 18.0), "Combat report records outgoing damage")
	assert_true(is_equal_approx(float(report.damage_received), 10.0), "Combat report records mitigated incoming damage")
	assert_true(int(report.critical_hits) == 1 and int(report.hits_received) == 1, "Combat report tracks criticals and incoming hit count")
	GameManager.player_hp = original_hp
	GameManager.player_max_hp = original_max_hp
	GameManager.run_damage_dealt = old_dealt
	GameManager.run_damage_received = old_received
	GameManager.run_critical_hits = old_crits
	GameManager.run_hits_received = old_hits
	GameManager.player_hp_changed.emit(GameManager.player_hp, GameManager.player_max_hp)


func test_floor_one_starting_damage_budget() -> void:
	print("--- Floor 1 Starting Damage Budget ---")
	var original_difficulty := SaveManager.difficulty
	SaveManager.difficulty = "normal"
	var swarmer := EnemyController.new()
	var cultist := EnemyController.new()
	var charger := EnemyController.new()
	var champion := EnemyController.new()
	swarmer.setup("swarmer", 1)
	cultist.setup("cultist", 1)
	charger.setup("charger", 1)
	champion.setup("mini_boss", 1)
	assert_true(is_equal_approx(swarmer.contact_damage, 10.0), "Opening Swarmer contact damage stays at 10")
	assert_true(is_equal_approx(cultist.contact_damage, 8.0) and is_equal_approx(cultist.ranged_damage, 14.0), "Cultist contact and ranged damage stay within early pressure targets")
	assert_true(is_equal_approx(charger.contact_damage, 20.0), "Charger heavy hit stays telegraphed and below a quarter of starter HP")
	assert_true(is_equal_approx(champion.contact_damage, 26.0), "Mini-boss hit remains below a quarter of the lowest starting HP")
	var original_character = GameManager.current_character
	for hero_id in ["kael_varyn", "shadow_hunter", "storm_reaper", "soul_binder"]:
		GameManager.current_character = CharacterDatabase.get_character(hero_id)
		var stats: Dictionary = GameManager.get_player_effective_stats()
		var max_crit_hit := float(stats.get("atk", 0.0)) * 2.0
		assert_true(max_crit_hit < swarmer.max_hp, "%s cannot one-shot a fresh Swarmer with one critical basic hit" % hero_id)
		assert_true(GameManager.current_character.base_hp >= 115.0, "%s starts with the expected survivability baseline" % hero_id)
	GameManager.current_character = original_character
	GameManager.recalculate_stats_and_synergies()
	SaveManager.difficulty = original_difficulty
	swarmer.free()
	cultist.free()
	charger.free()
	champion.free()

func test_floor_one_memory_trial_contract() -> void:
	print("--- Floor 1 Valkyrie Memory Trial ---")
	var source := (load("res://scripts/combat/combat_manager.gd") as Script).get_source_code()
	assert_true(source.contains("FROST VALKYRIE — MEMORY TRIAL"), "Optional trial identifies Frost Valkyrie as a story character")
	assert_true(source.contains("_accept_memory_trial") and source.contains("_decline_memory_trial"), "Player can accept or decline the optional trial")
	assert_true(source.contains("WARD +4%, VITALITY +8"), "Trial reward is a defensive Soul Echo, not a generic level-up blessing")
	assert_true(source.contains("memory_trial_active"), "Trial combat has its own encounter state")
	var reward_source := (load("res://scripts/ui/reward_view.gd") as Script).get_source_code()
	var defeat_source := (load("res://scripts/ui/game_over_view.gd") as Script).get_source_code()
	assert_true(reward_source.contains("ABYSSAL ALTAR RESONANCE") and not reward_source.contains("VALKYRIE OF THE ABYSS"), "Post-encounter rewards belong to the Altar, not Valkyrie")
	assert_true(reward_source.contains("HOLLOW SENTINEL FALLS") and defeat_source.contains("BROKEN BY THE HOLLOW SENTINEL"), "Floor 1 victory and defeat screens name its guardian")
	assert_true(reward_source.contains("RUN DAMAGE DEALT") and reward_source.contains("DAMAGE TAKEN"), "Post-encounter screen exposes run damage telemetry for balancing")
	assert_true(GameManager.floor_one_memory_trial_resolved == false or GameManager.floor_number != 1, "Memory trial state is reset when a new run begins")

func test_dominion_room_layout() -> void:
	print("--- Dominion Room Layout ---")
	var room_script := load("res://scripts/combat/arena_room_layout.gd")
	assert_true(room_script != null, "Dominion room layout script loads")
	var room := room_script.new()
	room.set_room_context(1, 1, "normal")
	var abyss_accent: Color = room.accent
	assert_true(room.floor_number == 1, "Room layout records the current dominion")
	room.set_room_context(2, 3, "elite")
	assert_true(room.floor_number == 2 and room.level_number == 3, "Room layout updates floor and encounter context")
	assert_true(room.accent != abyss_accent, "Each dominion receives its own architectural accent")
	assert_true(room.encounter_type == "elite", "Elite room context is preserved for its seal treatment")
	room.free()


func test_floor_one_encounter_director() -> void:
	print("--- Floor 1 Curated Encounter Director ---")
	var director = FloorOneEncounterDirectorClass
	assert_true(director != null, "Floor 1 encounter director script loads")
	var expected_counts := {
		"1:1": 4, "1:2": 5,
		"2:1": 5, "2:2": 6,
		"3:1": 5, "3:2": 6,
		"4:1": 6, "4:2": 7
	}
	for key in expected_counts:
		var parts := key.split(":")
		var plan: Array = director.get_wave_plan(int(parts[0]), int(parts[1]), "elite" if int(parts[0]) == 3 else "combat")
		assert_true(plan.size() == int(expected_counts[key]), "Floor 1 level %s wave %s has its authored enemy count" % [parts[0], parts[1]])
	var level_one_wave := director.get_wave_plan(1, 1, "combat")
	assert_true(level_one_wave.count("swarmer") == 3 and level_one_wave.count("cultist") == 1, "Floor 1 opening wave teaches melee pressure before ranged support")
	var elite_opening := director.get_wave_plan(3, 1, "elite")
	var elite_followup := director.get_wave_plan(3, 2, "elite")
	assert_true(elite_opening[0] == "mini_boss" and elite_followup[0] == "elite", "Floor 1 elite chamber escalates from its champion to its elite guard")
	assert_true(director.get_wave_plan(5, 1, "boss").is_empty(), "Floor 1 boss chamber is not populated with regular waves")
	assert_true(director.get_boss_title(1).contains("HOLLOW SENTINEL"), "Floor 1 has its own first-seal guardian identity")
	assert_true(director.get_boss_title(2).contains("LORD MALAKAR"), "Later-floor antagonist presentation remains unchanged")

func test_floor_enemy_composition() -> void:
	print("--- 4. Floor-Specific Enemy Composition ---")
	var original_floor: int = GameManager.floor_number
	var arena := CombatManager.new()
	arena.current_wave = 1
	assert_true(arena._get_wave_enemy_count(4, 2) <= 14, "Regular combat waves stay within the 14-enemy mobile budget")

	GameManager.floor_number = 1
	assert_true(arena._get_wave_enemy_type(0, false) == "swarmer", "Abyssal Ruins begins with swarmers")
	assert_true(arena._get_wave_enemy_type(1, false) == "cultist", "Abyssal Ruins includes ranged cultists")
	assert_true(arena._get_wave_enemy_type(3, false) == "charger", "Abyssal Ruins includes charging enemies")

	GameManager.floor_number = 2
	assert_true(arena._get_wave_enemy_type(0, false) == "charger", "Ember Catacombs prioritises chargers")
	assert_true(arena._get_wave_enemy_type(2, false) == "cultist", "Ember Catacombs mixes in cultists")

	GameManager.floor_number = 3
	assert_true(arena._get_wave_enemy_type(0, false) == "cultist", "Frostbound Crypt prioritises cultists")
	assert_true(arena._get_wave_enemy_type(1, false) == "charger", "Frostbound Crypt includes occasional chargers")

	GameManager.floor_number = 4
	assert_true(arena._get_wave_enemy_type(1, false) == "elite", "Blighted Sanctum introduces elite guards")
	assert_true(arena._get_wave_enemy_type(3, false) == "cultist", "Blighted Sanctum also uses ranged support")

	GameManager.floor_number = 5
	assert_true(arena._get_wave_enemy_type(2, false) == "elite", "Crimson Throne includes elite guards")
	assert_true(arena._get_wave_enemy_type(0, false) == "charger", "Crimson Throne begins with aggressive chargers")

	GameManager.floor_number = original_floor
	arena.free()

# 5. Test difficulty scaling and the elite-room mini-boss.
func test_difficulty_scaling_and_mini_boss() -> void:
	print("--- 4. Difficulty Scaling & Mini-Boss Encounter ---")
	var original_difficulty: String = SaveManager.difficulty
	SaveManager.difficulty = "normal"
	var normal_enemy := EnemyController.new()
	normal_enemy.setup("swarmer", 1)
	var normal_hp: float = normal_enemy.max_hp
	var normal_damage: float = normal_enemy.contact_damage
	var normal_gold: int = normal_enemy.gold_reward

	SaveManager.difficulty = "hard"
	var hard_enemy := EnemyController.new()
	hard_enemy.setup("swarmer", 1)
	assert_true(is_equal_approx(hard_enemy.max_hp, normal_hp * 1.5), "Hard mode increases enemy HP by 1.5x")
	assert_true(is_equal_approx(hard_enemy.contact_damage, normal_damage * 1.25), "Hard mode increases enemy damage by 1.25x")
	assert_true(hard_enemy.gold_reward > normal_gold, "Hard mode increases enemy gold rewards")

	SaveManager.difficulty = "torment"
	var torment_enemy := EnemyController.new()
	torment_enemy.setup("swarmer", 1)
	assert_true(is_equal_approx(torment_enemy.max_hp, normal_hp * 2.0), "Torment mode increases enemy HP by 2x")
	assert_true(is_equal_approx(torment_enemy.contact_damage, normal_damage * 1.5), "Torment mode increases enemy damage by 1.5x")

	var champion := EnemyController.new()
	champion.setup("mini_boss", 1)
	assert_true(champion.max_hp > torment_enemy.max_hp, "Abyssal Champion has mini-boss health")
	assert_true(champion.shade_reward >= 6, "Mini-boss awards additional Shades")

	var arena := CombatManager.new()
	arena.current_wave = 1
	assert_true(arena._get_wave_enemy_type(0, true) == "mini_boss", "First elite wave spawns the mini-boss")
	arena.current_wave = 2
	assert_true(arena._get_wave_enemy_type(0, true) == "elite", "Second elite wave returns to the elite brute")

	var difficulty_data: Dictionary = SaveManager.get_difficulty_multipliers()
	assert_true(difficulty_data.get("boss_hp", 1.0) == 2.0, "Torment mode also scales boss health")
	assert_true(difficulty_data.get("boss_damage", 1.0) == 1.5, "Torment mode also scales boss damage")
	var scaled_boss := BossController.new()
	scaled_boss.setup(1)
	assert_true(is_equal_approx(scaled_boss.max_hp, 1700.0), "Torment mode doubles floor boss health")
	assert_true(is_equal_approx(scaled_boss.damage_multiplier, 1.5), "Torment mode scales floor boss attack damage")
	scaled_boss.free()

	SaveManager.difficulty = original_difficulty
	normal_enemy.free()
	hard_enemy.free()
	torment_enemy.free()
	champion.free()
	arena.free()

# 5. Test Combat HUD Reactivity & Game Speed
func test_hud_reactivity_and_game_speed() -> void:
	print("--- 2. BattleArena HUD Reactivity & Game Speed ---")
	var arena_scene := load("res://scenes/combat/combat_arena.tscn") as PackedScene
	assert_true(arena_scene != null, "CombatArena scene loads cleanly")
	var arena := arena_scene.instantiate() as CombatManager
	add_child(arena)
	
	var hud := arena.get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
	assert_true(hud != null, "CombatHUD node exists in CombatArena")
	assert_true(hud.move_joystick != null, "MoveJoystick connected in CombatHUD")
	assert_true(hud.get_node_or_null("AimJoystick") == null, "Duplicate AimJoystick eliminated from CombatHUD")
	assert_true(hud.xp_bar != null, "XpBar exists in TopContainer")
	assert_true(hud.btn_speed != null, "Game speed button exists")
	assert_true(hud.get_node_or_null("TopPlate") != null, "Combat HUD has a framed top status plate")
	assert_true(hud.btn_pause.custom_minimum_size.y >= 44.0 and hud.btn_speed.custom_minimum_size.y >= 44.0, "Pause and speed controls meet the minimum touch height")
	assert_true(hud.btn_dodge.get_node_or_null("ActionLabel") != null, "Dodge control has a readable action label")
	assert_true(hud.btn_skill.get_node_or_null("CooldownBar") != null, "Skill control has a dedicated cooldown progress track")
	assert_true(hud.get_node_or_null("RightObjectiveColumn/TimerBadge") != null, "Combat timer remains in the objective rail")
	var top_container := hud.get_node("TopContainer") as Control
	var normal_header_height := top_container.offset_bottom - top_container.offset_top
	hud.boss_label.visible = true
	hud.boss_bar.visible = true
	hud._process(0.0)
	assert_true(top_container.offset_bottom - top_container.offset_top > normal_header_height, "Boss encounter expands the top HUD to fit boss title and health")
	hud.boss_label.visible = false
	hud.boss_bar.visible = false
	hud._process(0.0)
	assert_true(is_equal_approx(top_container.offset_bottom - top_container.offset_top, normal_header_height), "Normal HUD height is restored after the boss encounter")
	hud.setup(arena.player)
	assert_true(not hud.btn_dodge.disabled and not hud.btn_skill.disabled, "Dodge and active skill start ready when cooldowns are zero")

	# Potion is unavailable at full health and becomes available after damage.
	var saved_potions := GameManager.potions
	GameManager.potions = 1
	hud._on_hp_changed(GameManager.player_max_hp, GameManager.player_max_hp)
	assert_true(hud.btn_potion.disabled, "Potion control is disabled while player health is full")
	hud._on_hp_changed(GameManager.player_max_hp - 10.0, GameManager.player_max_hp)
	assert_true(not hud.btn_potion.disabled, "Potion control becomes available when injured and stocked")
	GameManager.potions = saved_potions
	hud._on_potion_count_changed(saved_potions)

	# Initial game speed is 1.0
	assert_true(Engine.time_scale == 1.0, "Default Engine.time_scale is 1.0")
	assert_true(hud.btn_speed.text == "x1", "Game speed label is x1")
	
	# Toggle game speed to 2x
	hud._on_speed_toggle()
	assert_true(Engine.time_scale == 2.0, "Engine.time_scale toggles to 2.0")
	assert_true(hud.btn_speed.text == "x2", "Game speed label displays x2")
	
	# Toggle back to 1x
	hud._on_speed_toggle()
	assert_true(Engine.time_scale == 1.0, "Engine.time_scale returns to 1.0")
	assert_true(hud.btn_speed.text == "x1", "Game speed label returns to x1")
	
	# Pause signal verification
	var pause_fired := [false]
	var pause_conn = func(): pause_fired[0] = true
	hud.pause_requested.connect(pause_conn)
	hud.btn_pause.pressed.emit()
	assert_true(pause_fired[0], "Pause button emits pause_requested")
	hud.pause_requested.disconnect(pause_conn)
	
	# Stage timer increments
	var _initial_timer_text := hud.timer_label.text if hud.timer_label else ""
	hud._process(65.0) # simulate 65 seconds
	assert_true(hud.timer_label.text == "01:05", "Stage timer formats elapsed MM:SS (01:05)")
	
	arena.free()


# 3. Test two-wave encounter progression and duplicate defeat protection
func test_combat_wave_progression() -> void:
	print("--- 3. Combat Wave Progression ---")
	var arena := CombatManager.new()
	arena.current_wave = 1
	arena.total_waves = 2
	arena.enemies_remaining = 1
	var dummy_enemy := Node2D.new()
	arena._on_enemy_defeated(dummy_enemy)
	dummy_enemy.free()

	assert_true(arena.current_wave == 2, "Clearing wave one advances to wave two")
	assert_true(arena.enemies_remaining == arena._get_wave_enemy_count(GameManager.level_number, 2), "Second wave spawns its own enemy group")
	assert_true(arena.enemies_remaining > 0, "Encounter remains active between waves")
	assert_true(arena._get_wave_enemy_count(1, 2) > arena._get_wave_enemy_count(1, 1), "Second wave increases enemy count")
	arena.current_wave = 1
	assert_true(arena._get_wave_enemy_type(0, true) == "mini_boss", "Elite encounters begin with an Abyssal Champion mini-boss")
	arena.current_wave = 2
	assert_true(arena._get_wave_enemy_type(0, true) == "elite", "Second elite wave includes a regular elite brute")
	arena.current_wave = 1
	assert_true(arena._get_wave_enemy_type(1, false) == "cultist", "Wave composition includes ranged cultists")
	assert_true(arena._get_wave_enemy_type(3, false) == "charger", "Later wave composition includes charging enemies")
	arena.free()

# 4. Test In-Run XP Progression & Level-Up
func test_xp_progression_and_level_up() -> void:
	print("--- 3. In-Run XP Progression & Level-Up ---")
	GameManager.run_xp = 0.0
	GameManager.run_xp_to_next = 150.0
	GameManager.run_player_level = 1
	
	var xp_signal_fired := [false]
	var reported_curr_xp := [0.0]
	var level_up_fired := [false]
	var reported_new_level := [0]
	
	var on_xp = func(curr, _max):
		xp_signal_fired[0] = true
		reported_curr_xp[0] = curr
	var on_lvl = func(lvl):
		level_up_fired[0] = true
		reported_new_level[0] = lvl
		
	GameManager.run_xp_changed.connect(on_xp)
	GameManager.run_level_up.connect(on_lvl)
	
	# Add partial XP (60 / 150)
	GameManager.add_run_xp(60.0)
	assert_true(xp_signal_fired[0], "run_xp_changed signal fires on XP gain")
	assert_true(GameManager.run_xp == 60.0, "Current run XP is 60.0")
	assert_true(not level_up_fired[0], "Level up does not fire before threshold")
	
	# Add remaining XP to trigger Level Up (60 + 100 = 160 >= 150)
	GameManager.add_run_xp(100.0)
	assert_true(level_up_fired[0], "run_level_up fires when XP threshold is reached")
	assert_true(GameManager.run_player_level == 2, "Player level advanced to Lv.2")
	assert_true(GameManager.run_xp == 10.0, "Surplus XP carried over to next level (10.0)")
	assert_true(GameManager.run_xp_to_next > 150.0, "Next level XP requirement scaled up")
	
	GameManager.run_xp_changed.disconnect(on_xp)
	GameManager.run_level_up.disconnect(on_lvl)
	
	# Verify XpPickup drop mechanics
	var xp_pickup := XpPickup.new()
	add_child(xp_pickup)
	xp_pickup.setup(10.0, Vector2(100, 100))
	assert_true(xp_pickup.value == 10.0, "XpPickup initialized with 10.0 XP value")
	xp_pickup._collect()
	assert_true(GameManager.run_xp == 20.0, "Collecting XpPickup adds XP to GameManager")

# 4. Test Soul Echo Draft Modal & Offer Generation
func test_soul_echo_draft_modal_and_offers() -> void:
	print("--- 4. Soul Echo Draft Modal & Offer Generation ---")
	var draft_scene := load("res://scenes/ui/skill_draft_modal.tscn") as PackedScene
	assert_true(draft_scene != null, "SkillDraftModal scene loads cleanly")
	var modal := draft_scene.instantiate() as SkillDraftModal
	add_child(modal)
	
	GameManager.run_learned_skills.clear()
	modal.show_draft(1337) # deterministic seed
	assert_true(modal.is_modal_active and modal.visible, "Modal is active and visible")
	assert_true(get_tree().paused, "SceneTree is paused while draft modal is open")
	assert_true(not modal.card_1_offer.is_empty(), "Card 1 offer generated")
	assert_true(not modal.card_2_offer.is_empty(), "Card 2 offer generated")
	assert_true(not modal.card_3_offer.is_empty(), "Card 3 offer generated")
	assert_true(modal.card_1_offer["id"] != modal.card_2_offer["id"], "Offers 1 and 2 offer distinct skills")
	assert_true(modal.card_1_offer["id"] != modal.card_3_offer["id"], "Offers 1 and 3 offer distinct skills")
	assert_true(modal.card_2_offer["id"] != modal.card_3_offer["id"], "Offers 2 and 3 offer distinct skills")
	assert_true(modal.card_3_btn != null, "Third skill card has a selectable button")
	assert_true(modal.card_1_offer.get("is_new", false), "Initial skill is marked as NEW")
	
	# Refresh roll test
	assert_true(modal.refreshes_left == 1, "Initial refreshes count is 1")
	assert_true(modal.refresh_btn != null and not modal.refresh_btn.disabled, "Refresh button is enabled")
	
	var _initial_offer1_id: String = modal.card_1_offer["id"]
	modal._on_refresh_pressed()
	assert_true(modal.refreshes_left == 0, "Refresh count decremented to 0")
	assert_true(modal.refresh_btn.disabled, "Refresh button disabled when out of rolls")
	assert_true(not modal.card_1_offer.is_empty(), "New cards re-rolled successfully")
	assert_true(GameManager.run_learned_skills.is_empty(), "Refreshing does NOT apply skills prematurely")
	
	# Select Card 1
	var chosen_id: String = modal.card_1_offer["id"]
	modal._choose_card(1)
	
	assert_true(not modal.is_modal_active and not modal.visible, "Modal closes after selection")
	assert_true(not get_tree().paused, "SceneTree unpaused after selection")
	assert_true(GameManager.run_learned_skills.has(chosen_id), "Selected skill applied to GameManager")
	assert_true(GameManager.run_learned_skills[chosen_id] == 1, "Skill level initialized at Rank 1")
	
	modal.free()

	# Verify the third card can be selected, not just displayed.
	var third_modal := draft_scene.instantiate() as SkillDraftModal
	add_child(third_modal)
	GameManager.run_learned_skills.clear()
	third_modal.show_draft(1338)
	var third_choice: String = third_modal.card_3_offer["id"]
	third_modal._choose_card(3)
	assert_true(GameManager.run_learned_skills.has(third_choice), "Selecting the third card applies its skill")
	third_modal.free()

# 5. Test Skill Stat Application & Upgrade Progression
func test_skill_stat_application_and_progression() -> void:
	print("--- 5. Skill Stat Application & Progression ---")
	GameManager.run_learned_skills.clear()
	GameManager.run_skill_modifiers.clear()
	GameManager.run_extra_revives = 0
	
	var base_stats := GameManager.get_player_effective_stats()
	var base_atk: float = base_stats["atk"]
	var _base_crit: float = base_stats["crit_chance"]
	
	# Apply Rank 1 Shadow Flurry (+15 ATK, +0.15 ATK SPD)
	GameManager.apply_run_skill("shadow_flurry")
	var stats_r1 := GameManager.get_player_effective_stats()
	assert_true(stats_r1["atk"] > base_atk, "ATK increased after Rank 1 Shadow Flurry")
	assert_true(stats_r1["extra_projectiles"] >= 1, "Extra projectile count granted")
	
	# Upgrade to Rank 2 (+30 ATK)
	GameManager.apply_run_skill("shadow_flurry")
	var stats_r2 := GameManager.get_player_effective_stats()
	assert_true(stats_r2["atk"] > stats_r1["atk"], "ATK scaled up further after Rank 2 upgrade")
	assert_true(GameManager.run_learned_skills["shadow_flurry"] == 2, "Shadow Flurry is now Rank 2")
	
	# Upgrade to Rank 3 (Max Mastery)
	GameManager.apply_run_skill("shadow_flurry")
	assert_true(GameManager.run_learned_skills["shadow_flurry"] == 3, "Shadow Flurry reached Rank 3 (Max)")
	
	# Max level skills are eliminated from candidates
	var offers := RunSkillDatabase.generate_offers(GameManager.run_learned_skills, 4)
	var contains_flurry := false
	for o in offers:
		if o["id"] == "shadow_flurry":
			contains_flurry = true
	assert_true(not contains_flurry, "Max level skill (Lv.3) is excluded from draft pool")
	
	# Apply Void Aegis with revive mastery
	GameManager.apply_run_skill("void_aegis") # Rank 1
	GameManager.apply_run_skill("void_aegis") # Rank 2
	GameManager.apply_run_skill("void_aegis") # Rank 3 (Mastery: +1 Revive)
	assert_true(GameManager.get_available_revives() >= 1, "Void Aegis Mastery granted an extra revive")
	var aegis_stats := GameManager.get_player_effective_stats()
	assert_true(is_equal_approx(float(aegis_stats.get("damage_reduction", 0.0)), 0.35), "Void Aegis mastery applies 35% incoming damage reduction")
	assert_true(is_equal_approx(float(aegis_stats.get("reflect_damage", 0.0)), 0.25), "Void Aegis reflects 25% of prevented damage")
	var hp_before_aegis_hit := GameManager.player_hp
	GameManager.damage_player(20.0)
	assert_true(is_equal_approx(hp_before_aegis_hit - GameManager.player_hp, 13.0), "Aegis damage reduction is applied to actual incoming damage")
	GameManager.run_learned_skills.clear()
	GameManager.run_skill_modifiers.clear()
	GameManager.run_skill_evolutions.clear()
	GameManager.run_skill_evolution_modifiers.clear()
	GameManager.apply_run_skill("hellfire_infusion")
	assert_true(is_equal_approx(float(GameManager.get_player_effective_stats().get("burn_damage", 0.0)), 6.0), "Hellfire rank 1 applies its advertised burn damage")
	GameManager.apply_run_skill("hellfire_infusion")
	assert_true(is_equal_approx(float(GameManager.get_player_effective_stats().get("burn_damage", 0.0)), 10.0), "Hellfire rank 2 increases burn damage")
	GameManager.apply_run_skill("hellfire_infusion")
	assert_true(is_equal_approx(float(GameManager.get_player_effective_stats().get("burn_damage", 0.0)), 15.0), "Hellfire mastery increases burn damage to 15")
	GameManager.run_learned_skills.clear()
	GameManager.run_skill_modifiers.clear()
	GameManager.apply_run_skill("thunder_tempest")
	assert_true(int(GameManager.get_player_effective_stats().get("lightning_extra_pierce", 0)) == 1, "Thunder Tempest rank 1 adds a lightning pierce")
	GameManager.apply_run_skill("thunder_tempest")
	assert_true(int(GameManager.get_player_effective_stats().get("lightning_extra_pierce", 0)) == 3, "Thunder Tempest rank 2 scales lightning pierce to three")
	GameManager.run_learned_skills.clear()
	GameManager.run_skill_modifiers.clear()
	GameManager.apply_run_skill("phantom_dash")
	assert_true(is_equal_approx(float(GameManager.get_player_effective_stats().get("dodge_cdr", 0.0)), 0.25), "Phantom Dash rank 1 reduces dodge cooldown by 25%")


# 6. Test skill evolution recipes and fallback choices
func test_skill_evolution_combinations() -> void:
	print("--- 6. Skill Evolution Combinations ---")
	var old_learned: Dictionary = GameManager.run_learned_skills.duplicate(true)
	var old_modifiers: Dictionary = GameManager.run_skill_modifiers.duplicate(true)
	var old_evolutions: Array[String] = GameManager.run_skill_evolutions.duplicate()
	var old_evolution_modifiers: Dictionary = GameManager.run_skill_evolution_modifiers.duplicate(true)
	var old_revives: int = GameManager.run_extra_revives

	GameManager.run_learned_skills = {"hellfire_infusion": 2, "shadow_flurry": 2}
	GameManager.run_skill_modifiers.clear()
	GameManager.run_skill_evolutions.clear()
	GameManager.run_skill_evolution_modifiers.clear()
	GameManager.apply_run_skill("hellfire_infusion")
	assert_true(not GameManager.run_skill_evolutions.has("infernal_blade_storm"), "Evolution stays locked until both required skills reach Rank 3")
	GameManager.apply_run_skill("shadow_flurry")
	assert_true(GameManager.run_skill_evolutions.has("infernal_blade_storm"), "Rank 3 Hellfire and Shadow Flurry unlock Infernal Blade Storm")
	var evolved_stats: Dictionary = GameManager.get_player_effective_stats()
	assert_true(int(evolved_stats.get("extra_projectiles", 0)) >= 6, "Infernal Blade Storm adds extra projectiles")
	assert_true(evolved_stats.get("burn_on_hit", false), "Infernal Blade Storm enables burn on hit")

	var maxed: Dictionary = {}
	for skill in RunSkillDatabase.get_all_skills():
		maxed[skill.id] = skill.max_level
	var fallback_offers := RunSkillDatabase.generate_offers(maxed, 3, 7)
	assert_true(fallback_offers.size() == 3, "Fully mastered runs still receive three choices")
	assert_true(fallback_offers[0].id != fallback_offers[1].id and fallback_offers[1].id != fallback_offers[2].id, "Fallback choices are distinct")

	GameManager.run_learned_skills = old_learned
	GameManager.run_skill_modifiers = old_modifiers
	GameManager.run_skill_evolutions = old_evolutions
	GameManager.run_skill_evolution_modifiers = old_evolution_modifiers
	GameManager.run_extra_revives = old_revives
	GameManager.recalculate_stats_and_synergies()


# 6. Test Learned Skills Drawer
func test_learned_skills_drawer() -> void:
	print("--- 6. Learned Skills Drawer Content ---")
	var draft_scene := load("res://scenes/ui/skill_draft_modal.tscn") as PackedScene
	var modal := draft_scene.instantiate() as SkillDraftModal
	add_child(modal)
	
	# Open learned skills drawer
	modal._on_learned_pressed()
	assert_true(modal.learned_drawer.visible, "LearnedDrawer opened on button press")
	assert_true(modal.learned_list.get_child_count() > 0, "Bound Echoes list populated with active skills")
	
	modal.close_drawer_btn.pressed.emit()
	assert_true(not modal.learned_drawer.visible, "LearnedDrawer closed cleanly")
	
	modal.free()

# 7. Test Combat Feedback Announcements
func test_combat_feedback_announcements() -> void:
	print("--- 7. Combat Feedback Announcements ---")
	var arena_scene := load("res://scenes/combat/combat_arena.tscn") as PackedScene
	var arena := arena_scene.instantiate() as CombatManager
	add_child(arena)
	
	var hud := arena.get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
	assert_true(hud.feedback_banner != null, "FeedbackBanner exists")
	assert_true(hud.feedback_label != null, "FeedbackLabel exists")
	
	hud.show_announcement("✦ TEST ANNOUNCEMENT ✦", 1.0, Color.GOLD)
	assert_true(hud.feedback_banner.visible, "Feedback banner becomes visible")
	assert_true(hud.feedback_label.text == "✦ TEST ANNOUNCEMENT ✦", "Feedback label displays message")
	assert_true(hud.feedback_label.modulate == Color.GOLD, "Feedback text color applied")
	
	# Floating damage number
	var dmg := DamageNumber.new()
	add_child(dmg)
	dmg.setup(85.0, true, Vector2(100, 100))
	assert_true(dmg.label.text.begins_with("✦") and dmg.label.text.contains("85"), "DamageNumber marks critical strikes")
	
	dmg.free()
	arena.free()

# 8. Test Pause Confirmation and Defeat Revive
func test_pause_confirmation_and_defeat_revive() -> void:
	print("--- 8. Pause Confirmation and Defeat Revive ---")
	var set_scene := load("res://scenes/ui/settings_modal.tscn") as PackedScene
	var set_modal := set_scene.instantiate() as SettingsModal
	add_child(set_modal)
	
	var abandon_emitted := [false]
	set_modal.abandon_run_requested.connect(func(): abandon_emitted[0] = true)
	
	# First click on ABANDON requires confirmation
	set_modal.btn_abandon.pressed.emit()
	assert_true(not abandon_emitted[0], "First abandon click does NOT leave immediately")
	assert_true(set_modal.is_confirming_abandon, "Modal enters abandon confirmation state")
	assert_true(set_modal.btn_abandon.text.begins_with("CONFIRM"), "Abandon button requests confirmation")
	
	# Second click executes abandon
	set_modal.btn_abandon.pressed.emit()
	assert_true(abandon_emitted[0], "Second abandon click emits abandon_run_requested")
	
	set_modal.free()
	
	# Defeat Screen Revive Button
	var gov_scene := load("res://scenes/ui/game_over_view.tscn") as PackedScene
	var gov := gov_scene.instantiate() as GameOverView
	add_child(gov)
	
	# With 1 revive available
	GameManager.run_extra_revives = 1
	gov.setup(1, 3)
	assert_true(gov.btn_revive != null and gov.btn_revive.visible, "Revive button visible when revives > 0")
	
	var revive_emitted := [false]
	gov.revive_requested.connect(func(): revive_emitted[0] = true)
	gov.btn_revive.pressed.emit()
	assert_true(revive_emitted[0], "Clicking Revive consumes revive and emits revive_requested")
	assert_true(GameManager.run_extra_revives == 0, "Revive count decremented to 0")
	assert_true(GameManager.player_hp > 0, "Player HP restored after revive")
	
	# Without revives
	gov.setup(1, 3)
	assert_true(not gov.btn_revive.visible, "Revive button hidden when revives == 0")
	
	gov.free()


func test_revive_respawn_and_skill_accumulation() -> void:
	print("--- 9. Revive Respawn, Dead-HP Revive & Multi-Skill Accumulation ---")
	# 1. Dead player revive (player_hp == 0.0) must restore HP > 0
	GameManager.start_new_run("kael_varyn", 1)
	GameManager.run_extra_revives = 1
	GameManager.player_hp = 0.0
	var revived := GameManager.use_revive()
	assert_true(revived, "use_revive succeeds when revives > 0 even at 0 HP")
	assert_true(GameManager.player_hp > 0.0, "use_revive restores positive HP from 0 HP")

	# 2. Multi-skill modifier accumulation must not overwrite earlier skills sharing keys
	GameManager.run_learned_skills.clear()
	GameManager.run_skill_modifiers.clear()
	GameManager.run_skill_evolutions.clear()
	GameManager.run_skill_evolution_modifiers.clear()
	GameManager.apply_run_skill("shadow_flurry")
	var atk_after_first: float = float(GameManager.run_skill_modifiers.get("bonus_atk", 0.0))
	GameManager.apply_run_skill("hellfire_infusion")
	var atk_after_both: float = float(GameManager.run_skill_modifiers.get("bonus_atk", 0.0))
	assert_true(atk_after_both > atk_after_first, "Second bonus_atk skill accumulates instead of overwriting earlier skill")

	# 3. MainController revive_requested respawns combat arena when current_arena was cleared
	var saved_onboard_char := SaveManager.has_completed_initial_character_selection
	var saved_onboard_name := SaveManager.has_set_player_name
	SaveManager.has_completed_initial_character_selection = true
	SaveManager.has_set_player_name = true
	var controller := MainController.new()
	var combat_container := Node2D.new()
	var gov_scene := load("res://scenes/ui/game_over_view.tscn") as PackedScene
	var settings_scene := load("res://scenes/ui/settings_modal.tscn") as PackedScene
	var gov := gov_scene.instantiate() as GameOverView
	var settings := settings_scene.instantiate() as SettingsModal
	controller.combat_container = combat_container
	controller.game_over_view = gov
	controller.settings_modal = settings
	add_child(controller)
	controller.add_child(combat_container)
	controller.add_child(gov)
	controller.add_child(settings)
	await get_tree().process_frame

	GameManager.run_extra_revives = 1
	GameManager.on_player_death()
	assert_true(controller.current_arena == null, "Arena is cleared on player defeat")
	gov.btn_revive.pressed.emit()
	await get_tree().process_frame
	assert_true(is_instance_valid(controller.current_arena), "Revive respawns combat arena instead of showing blank screen")

	# 4. AltarBoard supports relic/blood items on inner/outer sockets while keeping socket 0 strict
	var board := AltarBoard.new()
	var chalice := ItemInstance.new(ItemDatabase.get_item("blood_chalice"))
	assert_true(not board.is_item_compatible(chalice, 0), "Socket 0 preserves strict rune-only restriction")
	assert_true(board.is_item_compatible(chalice, 1) and board.is_item_compatible(chalice, 8), "Blood Chalice can equip on rune/spirit sockets")
	board.free()

	# 5. AudioManager registers coin_pickup SFX
	assert_true(AudioManager != null and AudioManager.sfx_streams.has("coin_pickup"), "AudioManager registers coin_pickup SFX")

	controller._clear_arena()
	GameManager.abandon_run()
	controller.queue_free()
	SaveManager.has_completed_initial_character_selection = saved_onboard_char
	SaveManager.has_set_player_name = saved_onboard_name
	await get_tree().process_frame


func test_hero_active_skill_identity_feedback() -> void:
	print("--- Hero Active Skill Identity Feedback ---")
	var arena_scene := load("res://scenes/combat/combat_arena.tscn") as PackedScene
	var arena := arena_scene.instantiate() as CombatManager
	add_child(arena)
	var hud := arena.get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
	var player := arena.get_node_or_null("Player") as PlayerController
	assert_true(hud != null and player != null, "Combat arena exposes HUD and player for hero skill identity")
	if hud and player:
		GameManager.start_new_run("kael_varyn", 1)
		hud.setup(player)
		var action_label := hud.btn_skill.get_node_or_null("ActionLabel") as Label
		assert_true(action_label != null and action_label.text == "NOVA", "Kael skill button identifies Grimoire Nova")
		assert_true(hud.btn_skill.tooltip_text.contains("Grimoire Nova"), "Skill button tooltip explains selected hero ability")
		var announced := [false]
		var on_skill := func(skill_name: String, _color: Color): announced[0] = skill_name == "Grimoire Nova"
		player.active_skill_used.connect(on_skill)
		player.skill_timer = 0.0
		player.trigger_active_skill()
		assert_true(announced[0], "Successful active skill emits its hero-specific identity")
		player.active_skill_used.disconnect(on_skill)
	arena.free()


func test_hero_and_floor_balance_parity() -> void:
	print("--- 10. Hero & Floor Progression Balance Parity ---")
	var saved_diff: String = SaveManager.difficulty
	SaveManager.difficulty = "normal"

	var heroes := CharacterDatabase.get_all_characters()
	assert_true(heroes.size() == 4, "All 4 playable heroes exist for balance verification")
	var dps_by_id: Dictionary = {}
	for ch in heroes:
		var effective_dps: float = ch.base_atk * ch.base_attack_rate * (1.0 + ch.base_crit_chance)
		dps_by_id[ch.id] = effective_dps
		assert_true(ch.base_speed >= 225.0, "%s retains kiteable movement speed >= 225" % ch.id)

	var starter_ref_dps: float = float(dps_by_id.get("kael_varyn", 50.0))
	assert_true(float(dps_by_id.get("storm_reaper", 0.0)) >= starter_ref_dps * 0.95, "Storm Reaper basic DPS stays competitive with starter heroes")
	assert_true(float(dps_by_id.get("soul_binder", 0.0)) >= starter_ref_dps * 0.72, "Soul Binder basic DPS stays viable before companion scaling")

	var f1_swarmer := EnemyController.new()
	f1_swarmer.setup("swarmer", 1)
	var f5_swarmer := EnemyController.new()
	f5_swarmer.setup("swarmer", 5)
	assert_true(is_equal_approx(f1_swarmer.max_hp, 65.0), "Floor 1 Swarmer preserves 65 HP baseline")
	assert_true(f5_swarmer.max_hp >= f1_swarmer.max_hp * 2.0, "Floor 5 enemies double Floor 1 health for late-tower progression")

	var f1_boss := BossController.new()
	f1_boss.setup(1)
	var f5_boss := BossController.new()
	f5_boss.setup(5)
	assert_true(is_equal_approx(f1_boss.max_hp, 850.0), "Floor 1 Boss preserves 850 HP baseline")
	assert_true(f5_boss.max_hp >= 1800.0, "Floor 5 Boss exceeds 1800 HP to match upgraded player power")

	f1_swarmer.free()
	f5_swarmer.free()
	f1_boss.free()
	f5_boss.free()
	SaveManager.difficulty = saved_diff


func test_early_balance_and_xp_pacing() -> void:
	print("--- 11. Anti-One-Shot Combat & XP Pacing ---")
	var saved_diff: String = SaveManager.difficulty
	SaveManager.difficulty = "normal"
	CharacterDatabase.init_database()
	ItemDatabase.init_database()

	var f1_swarmer := EnemyController.new()
	f1_swarmer.setup("swarmer", 1)
	var f1_cultist := EnemyController.new()
	f1_cultist.setup("cultist", 1)
	var f5_cultist := EnemyController.new()
	f5_cultist.setup("cultist", 5)

	assert_true(f5_cultist.ranged_damage > f1_cultist.ranged_damage, "Cultist ranged projectile damage scales up on deeper floors")
	SaveManager.difficulty = "torment"
	var torment_cultist := EnemyController.new()
	torment_cultist.setup("cultist", 1)
	assert_true(torment_cultist.ranged_damage > f1_cultist.ranged_damage, "Cultist ranged projectile damage scales with difficulty")

	SaveManager.difficulty = "normal"
	for ch in CharacterDatabase.get_all_characters():
		GameManager.start_new_run(ch.id, 1)
		assert_true(is_equal_approx(GameManager.run_xp_to_next, 150.0), "%s starts Floor 1 with 150 XP level-2 threshold" % ch.id)
		var stats: Dictionary = GameManager.get_player_effective_stats()
		var base_hit := float(stats.get("atk", 20.0))
		assert_true(base_hit < f1_swarmer.max_hp * 0.65, "%s normal basic hit (%.1f) does not one-shot Floor 1 Swarmer (%.1f HP)" % [ch.id, base_hit, f1_swarmer.max_hp])

	# Simulate Stage 1 full 6-enemy wave XP drops (3 swarmer @10 + 2 cultist @14 + 1 charger @20 = 78 XP)
	GameManager.start_new_run("kael_varyn", 1)
	GameManager.add_run_xp(78.0)
	assert_true(GameManager.run_player_level == 1, "Single Stage 1 wave does not immediately flood level-ups")
	GameManager.add_run_xp(78.0)
	assert_true(GameManager.run_player_level == 2, "Clearing two early stages earns Lv.2 cleanly")

	GameManager.abandon_run()
	f1_swarmer.free()
	f1_cultist.free()
	f5_cultist.free()
	torment_cultist.free()
	SaveManager.difficulty = saved_diff
