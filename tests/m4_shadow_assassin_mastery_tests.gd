extends SceneTree
## Shadow Assassin mastery integration tests. Run headlessly with Godot 4.7.2.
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
	_assert(occupation.select_occupation(OccupationDefinition.OccupationId.SHADOW_ASSASSIN), "Shadow Assassin selected")
	var step := runtime._make_effective_definition(abilities.get_ability(0))
	_assert(is_equal_approx(step.range_meters, 5.0), "Shadow Step has no mastery travel bonus before purchase")
	runtime.grant_skill_points(27)
	for branch in range(3):
		for node in range(4):
			_assert(runtime.purchase_mastery_node(branch, node), "Assassin node %d:%d purchased" % [branch, node])
	_assert(runtime.get_spent_skill_points() == 27, "Complete Assassin tree costs 27 points")
	step = runtime._make_effective_definition(abilities.get_ability(0))
	_assert(is_equal_approx(step.range_meters, 6.0), "Shadow Step node adds one metre travel")
	var enemy := enemy_scene.instantiate() as EnemyController
	enemy.name = "AssassinMasteryTarget"
	enemy.position = Vector3(0.0, 0.0, -2.0)
	get_root().add_child(enemy)
	await process_frame
	var enemy_health := enemy.get_node("HealthComponent") as HealthComponent
	state.apply_marked_prey(enemy)
	enemy_health.apply_damage(DamagePacket.new(75.0))
	var twin_multiplier := runtime.get_ability_damage_multiplier(&"twin_execution", enemy)
	_assert(is_equal_approx(twin_multiplier, 1.30), "Marked Twin Execution + Final Severance share the 30% damage cap")
	_assert(is_equal_approx(runtime.get_basic_attack_damage_multiplier(enemy), 1.08), "Marked Prey adds 8% basic-attack damage")
	_assert(is_equal_approx(runtime.get_critical_chance_bonus(enemy), 0.10), "Weakness Exploit adds ten critical percentage points")
	runtime.grant_dodge_counter()
	_assert(is_equal_approx(runtime.get_basic_attack_damage_multiplier(enemy), 1.28), "Veil Counter adds 20% to the next basic attack")
	abilities.set_energy(0.0, 100.0)
	runtime.on_basic_attack_hit(enemy)
	_assert(is_equal_approx(abilities.current_energy, 5.0), "Veil Counter restores five energy on the empowered hit")
	runtime.grant_dodge_counter()
	_assert(is_zero_approx(runtime.get_basic_attack_damage_multiplier(enemy) - 1.08), "Veil Counter respects its four-second internal cooldown")
	state.record_shadow_step(Vector3.ZERO, Vector3(0.0, 0.0, -4.0))
	_assert(runtime.try_return_shadow_step(), "Phantom Return works after a recorded Shadow Step")
	var decoy := state.spawn_shadow_decoy()
	_assert(decoy != null and decoy.is_in_group("decoys"), "Shadow Decoy creates a targetable decoy")
	if decoy != null:
		decoy.global_position = Vector3(0.0, 0.0, -1.0)
	_assert(is_equal_approx(runtime.get_incoming_damage_reduction(enemy), 0.10), "Silent Field reduces nearby ordinary-enemy damage by 10%")
	enemy.is_boss = true
	_assert(is_equal_approx(runtime.get_incoming_damage_reduction(enemy), 0.05), "Silent Field reduction is halved against bosses")
	enemy.is_boss = false
	var nightfall_enemy := enemy_scene.instantiate() as EnemyController
	nightfall_enemy.name = "NightfallLivingTarget"
	nightfall_enemy.position = Vector3(0.0, 0.0, -2.0)
	get_root().add_child(nightfall_enemy)
	await process_frame
	var eclipse := abilities.get_ability(3)
	runtime._damage_group(nightfall_enemy, eclipse, false)
	_assert(is_equal_approx(nightfall_enemy.get_outgoing_damage_reduction(player), 0.15), "Nightfall applies 15% Dread after Thousandfold Eclipse hits")
	decoy.queue_free()
	nightfall_enemy.queue_free()
	enemy.queue_free()
	player.queue_free()
	await process_frame
	_finish()

func _assert(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("[M4 Shadow Assassin PASS] ", description)
	else:
		failed += 1
		printerr("[M4 Shadow Assassin FAIL] ", description)

func _finish() -> void:
	print("[M4 Shadow Assassin] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
