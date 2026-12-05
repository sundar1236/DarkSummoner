extends SceneTree
## Shadow Mage mastery integration tests. Run headlessly with Godot 4.7.2.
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
	var health := player.get_node("HealthComponent") as HealthComponent
	_assert(occupation.unlock_selection(), "Occupation selection gate opens")
	_assert(occupation.select_occupation(OccupationDefinition.OccupationId.SHADOW_MAGE), "Shadow Mage selected")
	var bolt := runtime._make_effective_definition(abilities.get_ability(0))
	_assert(is_equal_approx(bolt.damage, 16.0) and is_equal_approx(bolt.range_meters, 12.0), "Shadow Bolt has no mastery bonus before purchase")
	runtime.grant_skill_points(27)
	for branch in range(3):
		for node in range(4):
			_assert(runtime.purchase_mastery_node(branch, node), "Mage node %d:%d purchased" % [branch, node])
	_assert(runtime.get_spent_skill_points() == 27, "Complete Mage tree costs 27 points")
	bolt = runtime._make_effective_definition(abilities.get_ability(0))
	_assert(is_equal_approx(bolt.damage, 18.4), "Shadow Bolt gains 15% damage")
	_assert(is_equal_approx(bolt.range_meters, 14.0), "Shadow Bolt gains two metres range")
	var ultimate := runtime._make_effective_definition(abilities.get_ability(3))
	_assert(is_equal_approx(ultimate.damage, 58.24), "Eclipse Nova gains 12% damage")
	_assert(is_equal_approx(ultimate.radius, 6.25), "Eclipse Nova gains 0.75 metres radius")
	var primary := enemy_scene.instantiate() as EnemyController
	primary.name = "MagePrimary"
	primary.position = Vector3(0.0, 0.0, -3.0)
	get_root().add_child(primary)
	var pierced := enemy_scene.instantiate() as EnemyController
	pierced.name = "MagePierced"
	pierced.position = Vector3(0.0, 0.0, -5.0)
	get_root().add_child(pierced)
	var splashed := enemy_scene.instantiate() as EnemyController
	splashed.name = "MageSplashed"
	splashed.position = Vector3(1.5, 0.0, -3.0)
	get_root().add_child(splashed)
	await process_frame
	var primary_hp := primary.get_node("HealthComponent") as HealthComponent
	var pierced_hp := pierced.get_node("HealthComponent") as HealthComponent
	var splashed_hp := splashed.get_node("HealthComponent") as HealthComponent
	primary_hp.max_health = 100.0
	primary_hp.current_health = 100.0
	pierced_hp.max_health = 100.0
	pierced_hp.current_health = 100.0
	splashed_hp.max_health = 100.0
	splashed_hp.current_health = 100.0
	runtime._on_activation(abilities.get_ability(0), primary)
	_assert(is_equal_approx(primary_hp.current_health, 81.6), "Shadow Bolt applies mastered direct damage")
	_assert(is_equal_approx(pierced_hp.current_health, 88.04), "Umbral Lance hits one additional enemy for 65% damage")
	_assert(is_equal_approx(splashed_hp.current_health, 92.64), "Void Burst splashes 40% damage without duplicating the primary hit")
	runtime._on_activation(abilities.get_ability(1), null)
	_assert(is_equal_approx(health.barrier_maximum, 20.0), "Living Construct sets Shadow Wall to 20% max health")
	_assert(is_equal_approx(health.barrier_seconds_remaining, 6.0), "Living Construct sets Shadow Wall duration to six seconds")
	health.apply_damage(DamagePacket.new(5.0, DamagePacket.DamageType.PHYSICAL, primary))
	_assert(is_equal_approx(primary_hp.current_health, 71.6), "Phantom Spear retaliates for ten damage when barrier absorbs a hit")
	health.apply_damage(DamagePacket.new(5.0, DamagePacket.DamageType.PHYSICAL, primary, true))
	_assert(is_equal_approx(primary_hp.current_health, 71.6), "Phantom Spear ignores periodic damage ticks")
	runtime._on_activation(abilities.get_ability(2), primary)
	_assert(is_equal_approx(primary._slow_multiplier, 0.85), "Grasping Field applies 15% slow")
	_assert(is_equal_approx(primary._root_remaining, 2.0), "Abyssal Dominion adds one second control duration")
	_assert(is_equal_approx(primary.get_outgoing_damage_reduction(player), 0.10), "Null Zone applies 10% outgoing-damage reduction")
	_assert(is_equal_approx(primary._slow_remaining, 3.0), "Abyssal Dominion extends Grasping Field duration")
	var boss := enemy_scene.instantiate() as EnemyController
	boss.name = "MageControlBoss"
	boss.is_boss = true
	boss.position = Vector3(2.0, 0.0, -3.0)
	get_root().add_child(boss)
	await process_frame
	runtime._on_activation(abilities.get_ability(2), primary)
	_assert(is_equal_approx(boss._slow_multiplier, 0.925), "Boss receives half Grasping Field slow")
	_assert(is_equal_approx(boss._slow_remaining, 1.5), "Boss receives half control duration")
	_assert(is_equal_approx(boss.get_outgoing_damage_reduction(player), 0.05), "Boss receives half Null Zone reduction")
	boss.queue_free()
	primary.queue_free()
	pierced.queue_free()
	splashed.queue_free()
	player.queue_free()
	await process_frame
	_finish()

func _assert(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("[M4 Shadow Mage PASS] ", description)
	else:
		failed += 1
		printerr("[M4 Shadow Mage FAIL] ", description)

func _finish() -> void:
	print("[M4 Shadow Mage] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
