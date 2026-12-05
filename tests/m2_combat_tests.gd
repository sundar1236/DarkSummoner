extends SceneTree
## M2 health-contract tests. Arena-level timing/physics tests are run in the editor/runtime handoff.

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var arena_script: PackedScene = load("res://scenes/arenas/m2_combat_arena.tscn") as PackedScene
	_assert(arena_script != null, "M2 combat arena scene loads")
	if arena_script != null:
		var arena_instance := arena_script.instantiate()
		get_root().add_child(arena_instance)
		await process_frame
		_assert(arena_instance.get_node_or_null("Player/HealthComponent") != null, "Player health component is wired")
		_assert(arena_instance.get_node_or_null("Player/PlayerCombatController") != null, "Player auto-combat component is wired")
		_assert(arena_instance.get_node_or_null("EnemyA/HealthComponent") != null, "Enemy health component is wired")
		_assert(get_nodes_in_group("players").size() == 1, "Player joins the players team group")
		_assert(get_nodes_in_group("enemies").size() == 2, "Two enemies join the enemies team group")
		arena_instance.queue_free()
		await process_frame
	var health_script: Script = load("res://scripts/combat/health_component.gd")
	var packet_script: Script = load("res://scripts/combat/damage_packet.gd")
	_assert(health_script != null and packet_script != null, "Damage and health scripts load")
	if health_script == null or packet_script == null:
		_finish()
		return
	var health_node := Node.new()
	health_node.set_script(health_script)
	var health := health_node as HealthComponent
	health.max_health = 25.0
	get_root().add_child(health)
	await process_frame
	_assert(is_equal_approx(health.current_health, 25.0), "Health initializes to max")
	var death_events: Dictionary = {"count": 0}
	health.died.connect(func(_source: Node) -> void: death_events["count"] += 1)
	var packet = packet_script.new(0.0)
	_assert(not health.apply_damage(packet), "Zero damage rejected")
	packet = packet_script.new(-2.0)
	_assert(not health.apply_damage(packet), "Negative damage rejected")
	packet = packet_script.new(10.0)
	_assert(health.apply_damage(packet), "Positive damage accepted")
	_assert(is_equal_approx(health.current_health, 15.0), "Health subtracts exact damage")
	packet = packet_script.new(100.0)
	_assert(health.apply_damage(packet), "Lethal damage accepted")
	_assert(is_equal_approx(health.current_health, 0.0), "Health clamps at zero")
	_assert(health.is_dead and death_events["count"] == 1, "Death state and signal occur once")
	_assert(not health.apply_damage(packet), "Dead health rejects further damage")
	_assert(death_events["count"] == 1, "Death signal remains idempotent")
	health.queue_free()
	_finish()


func _assert(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("[M2 PASS] ", description)
	else:
		_failed += 1
		printerr("[M2 FAIL] ", description)


func _finish() -> void:
	print("[M2Tests] passed=", _passed, " failed=", _failed)
	quit(1 if _failed > 0 else 0)
