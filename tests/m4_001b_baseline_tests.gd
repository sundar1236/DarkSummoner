extends SceneTree
## M4-001B baseline ability-state tests. Run headlessly with Godot 4.7.2.
var passed := 0
var failed := 0
func _init() -> void:
	call_deferred("_run")
func _run() -> void:
	var player_scene := load("res://scenes/player/player.tscn") as PackedScene
	var enemy_scene := load("res://scenes/enemies/greybox_melee_enemy.tscn") as PackedScene
	_assert(player_scene != null, "Player scene loads with AbilityStateRuntime")
	_assert(enemy_scene != null, "Greybox enemy scene loads")
	if player_scene == null or enemy_scene == null:
		_finish()
		return
	var player := player_scene.instantiate() as PlayerController
	get_root().add_child(player)
	await process_frame
	var state := player.get_node_or_null("AbilityStateRuntime") as AbilityStateRuntime
	var health := player.get_node_or_null("HealthComponent") as HealthComponent
	var occupation := player.get_node_or_null("OccupationController") as OccupationController
	var runtime := player.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
	_assert(state != null and health != null and occupation != null and runtime != null, "Player state/health/occupation components are wired")
	if state == null or health == null or occupation == null or runtime == null:
		player.queue_free()
		_finish()
		return
	_assert(occupation.unlock_selection(), "Occupation selection unlocks for baseline tests")
	_assert(occupation.select_occupation(OccupationDefinition.OccupationId.SOUL_BINDER), "Soul Binder loadout selects")
	var enemy := enemy_scene.instantiate() as EnemyController
	enemy.name = "BaselineEnemy"
	enemy.global_position = Vector3(0.0, 0.0, -2.0)
	get_root().add_child(enemy)
	await process_frame
	var enemy_hp := enemy.get_node("HealthComponent") as HealthComponent
	_assert(state.activate_guardian_manifest(), "Guardian Manifest activates without mastery")
	_assert(state.is_guardian_manifest_active(), "Guardian Manifest exposes active state")
	var guardian_hp := enemy_hp.current_health
	state._process(1.1)
	_assert(is_equal_approx(enemy_hp.current_health, guardian_hp - 8.0), "Guardian pulse applies baseline Spirit damage")
	_assert(state.activate_shadow_wall(), "Shadow Wall creates a finite barrier without mastery")
	var barrier_before := health.barrier_health
	_assert(barrier_before > 0.0, "Shadow Wall barrier has positive finite strength")
	_assert(health.apply_damage(DamagePacket.new(barrier_before * 0.5)), "Barrier absorbs incoming damage")
	_assert(is_equal_approx(health.current_health, health.max_health), "Barrier absorption protects health")
	_assert(health.barrier_health < barrier_before, "Barrier pool decreases after absorption")
	_assert(state.activate_shadow_wall(), "Shadow Wall recast succeeds")
	_assert(is_equal_approx(health.barrier_health, barrier_before), "Barrier recast replaces rather than stacks")
	var binding := AbilityDefinition.new()
	binding.ability_id = &"test_binding_chains"
	binding.display_name = "Test Binding Chains"
	binding.effect_kind = &"control"
	binding.damage = 10.0
	binding.radius = 3.0
	var hp_before := enemy_hp.current_health
	_assert(state.activate_binding_chains(binding, enemy) == 1, "Binding Chains affects an in-radius enemy")
	_assert(is_equal_approx(enemy_hp.current_health, hp_before - 10.0), "Binding Chains applies baseline Shadow damage")
	_assert(enemy._root_remaining > 0.0, "Binding Chains applies baseline restraint")
	_assert(state.apply_marked_prey(enemy), "Marked Prey applies mark state without mastery")
	_assert(enemy.is_marked, "Marked target exposes state")
	enemy._mark_remaining = 0.01
	enemy._tick_effects(0.02)
	_assert(not enemy.is_marked, "Mark expires")
	_assert(is_equal_approx(state.get_total_critical_chance(0.2, 0.8, 0.2), 0.5), "Critical chance respects 35% equipment and 50% total caps")
	_assert(is_equal_approx(state.calculate_critical_damage(10.0, 0.5, 1.5, 0.1), 15.0), "Critical damage applies multiplier")
	_assert(is_equal_approx(state.calculate_critical_damage(10.0, 0.5, 1.5, 0.8), 10.0), "Non-critical damage remains unchanged")
	state.record_shadow_step(Vector3.ZERO, Vector3(0.0, 0.0, -4.0))
	_assert(state.get_shadow_step_return_time() > 0.0, "Shadow Step exposes timed return window")
	_assert(not runtime.try_return_shadow_step(), "Return is gated until Phantom Return is purchased")
	enemy.apply_slow(0.5, 2.0)
	_assert(enemy._slow_multiplier < 1.0, "Enemy slow hook records temporary movement modifier")
	_assert(enemy.apply_pull_toward(Vector3.ZERO, 1.0) >= 0.0, "Enemy pull hook is callable and collision-aware")
	var decoy := ShadowDecoy.new()
	decoy.name = "BaselineDecoy"
	decoy.max_health = 15.0
	get_root().add_child(decoy)
	await process_frame
	decoy.global_position = Vector3(0.0, 0.0, -1.0)
	_assert(decoy.is_in_group("decoys"), "Decoy joins targeting group")
	_assert(enemy._find_target() == decoy, "Ordinary enemy prioritises active decoy")
	enemy.is_boss = true
	_assert(enemy._find_target() == player, "Boss ignores decoy taunt and keeps player as target")
	enemy.is_boss = false
	_assert(decoy.get_node_or_null("HealthComponent") != null, "Decoy has finite health receiver")
	decoy.queue_free()
	enemy.queue_free()
	player.queue_free()
	await process_frame
	_finish()
func _assert(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("[M4-001B PASS] ", description)
	else:
		failed += 1
		printerr("[M4-001B FAIL] ", description)
func _finish() -> void:
	print("[M4-001B baseline] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
