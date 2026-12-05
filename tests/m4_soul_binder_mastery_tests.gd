extends SceneTree
## Soul Binder mastery integration tests. Run headlessly with Godot 4.7.2.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var player_scene := load("res://scenes/player/player.tscn") as PackedScene
	var enemy_scene := load("res://scenes/enemies/greybox_melee_enemy.tscn") as PackedScene
	_assert(player_scene != null and enemy_scene != null, "Player and enemy scenes load")
	if player_scene == null or enemy_scene == null:
		_finish()
		return
	var player := player_scene.instantiate() as PlayerController
	get_root().add_child(player)
	await process_frame
	var occupation := player.get_node("OccupationController") as OccupationController
	var abilities := player.get_node("AbilityController") as AbilityController
	var runtime := player.get_node("OccupationAbilityRuntime") as OccupationAbilityRuntime
	var state := player.get_node("AbilityStateRuntime") as AbilityStateRuntime
	var health := player.get_node("HealthComponent") as HealthComponent
	_assert(occupation.unlock_selection(), "Occupation selection gate opens")
	_assert(occupation.select_occupation(OccupationDefinition.OccupationId.SOUL_BINDER), "Soul Binder selected")
	var spirit_call := abilities.get_ability(0)
	var baseline_call := runtime._make_effective_definition(spirit_call)
	_assert(is_equal_approx(baseline_call.damage, 18.0), "Spirit Call has no mastery bonus before purchase")
	runtime.grant_skill_points(27)
	for branch in range(3):
		for node in range(4):
			_assert(runtime.purchase_mastery_node(branch, node), "Soul Binder node %d:%d purchased" % [branch, node])
	_assert(runtime.get_spent_skill_points() == 27 and runtime.get_available_skill_points() == 0, "Complete Soul Binder tree costs 27 points")
	var mastered_call := runtime._make_effective_definition(spirit_call)
	_assert(is_equal_approx(mastered_call.damage, 20.7), "Spirit Call node adds 15% damage")
	_assert(is_equal_approx(mastered_call.range_meters, 9.0), "Spirit Call node adds one metre range")
	var wraith := runtime._make_effective_definition(abilities.get_ability(1))
	_assert(is_equal_approx(wraith.damage, 24.2), "Wraith Strike node adds 10% damage")
	_assert(is_equal_approx(wraith.radius, 1.5), "Wraith Strike node adds 20% line width")
	var ultimate := runtime._make_effective_definition(abilities.get_ability(3))
	_assert(is_equal_approx(ultimate.damage, 60.96), "Spirit Convergence and Ancestral Chorus add to 27% total damage")
	_assert(is_equal_approx(ultimate.radius, 5.5), "Spirit Convergence adds half a metre radius")
	_assert(abilities.get_modified_energy_cost(20.0) == 18, "Focused Command reduces Spirit Call cost to 18")
	_assert(abilities.get_modified_energy_cost(25.0) == 23, "Focused Command reduces Wraith Strike cost with round-up")
	var enemy := enemy_scene.instantiate() as EnemyController
	enemy.name = "SoulBinderMasteryTarget"
	enemy.position = Vector3(0.0, 0.0, -2.0)
	get_root().add_child(enemy)
	await process_frame
	var enemy_health := enemy.get_node("HealthComponent") as HealthComponent
	health.apply_damage(DamagePacket.new(50.0))
	runtime._on_activation(spirit_call, enemy)
	_assert(is_equal_approx(health.current_health, 52.0), "Soul Link heals 2% max health after a successful Spirit Call")
	var empowered_wraith := runtime._make_effective_definition(abilities.get_ability(1))
	_assert(is_equal_approx(empowered_wraith.damage, 27.5), "Resonant Bond empowers the next Wraith Strike by 15%")
	runtime._on_activation(abilities.get_ability(2), enemy)
	_assert(state.is_guardian_manifest_active(), "Guardian Manifest activates with mastery")
	_assert(is_equal_approx(state.get_guardian_duration_remaining(), 4.0), "Guardian Manifest mastery adds one second")
	_assert(is_equal_approx(health.barrier_maximum, 12.0), "Eternal Pact creates a 12% max-health ward")
	_assert(is_equal_approx(health.get_total_damage_reduction(), 0.18), "Shared Resolve and Soul Intercept add 18% mitigation")
	var enemy_before := enemy_health.current_health
	runtime._on_basic_hit(enemy, 10.0)
	runtime._on_basic_hit(enemy, 10.0)
	runtime._on_basic_hit(enemy, 10.0)
	_assert(is_equal_approx(enemy_health.current_health, enemy_before - 12.0), "Resonance Burst triggers on every third successful basic hit")
	abilities.set_energy(0.0, 100.0)
	runtime._on_activation(abilities.get_ability(3), enemy)
	_assert(is_equal_approx(abilities.current_energy, 3.0), "Ancestral Chorus returns three energy for one enemy hit")
	state._process(4.1)
	_assert(not state.is_guardian_manifest_active(), "Guardian Manifest expires")
	_assert(is_zero_approx(health.barrier_health), "Eternal Pact ward expires with Guardian Manifest")
	_assert(is_zero_approx(health.get_total_damage_reduction()), "Guardian-only mitigation ends with Guardian Manifest")
	enemy.queue_free()
	player.queue_free()
	await process_frame
	_finish()

func _assert(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("[M4 Soul Binder PASS] ", description)
	else:
		failed += 1
		printerr("[M4 Soul Binder FAIL] ", description)

func _finish() -> void:
	print("[M4 Soul Binder] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
