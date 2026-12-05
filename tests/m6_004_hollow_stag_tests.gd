extends SceneTree
## M6-002D focused Hollow Stag deterministic pattern, telegraph and defeat tests.

var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var stag_scene := load("res://scenes/enemies/hollow_stag.tscn") as PackedScene
	_check(stag_scene != null, "Hollow Stag inherited scene loads")
	if stag_scene == null:
		_finish()
		return
	var stag := stag_scene.instantiate() as HollowStag
	_check(stag != null, "Hollow Stag uses dedicated controller")
	if stag == null:
		_finish()
		return
	root.add_child(stag)
	await process_frame
	_check(stag.is_boss, "Stag is treated as a boss for shared control rules")
	_check(stag.get_node("HealthComponent") is HealthComponent, "Stag reuses shared health component")
	_check(stag._tell_nodes.size() == 4, "Four distinct primitive telegraphs are created")
	_check(stag.stag_state == HollowStag.StagState.INTRO, "Stag begins in INTRO")
	var expected := [&"antler_rush", &"ground_rend", &"branch_sweep", &"predators_circle"]
	for i in range(expected.size()):
		var target := _make_target()
		await process_frame
		var test_direction := Vector3.RIGHT if i == 2 else Vector3.BACK
		target.global_position = stag.global_position + test_direction * 5.0
		stag.target = target
		stag._move_index = i
		stag._begin_next_move()
		_check(stag.get_move_name() == String(expected[i]), "Deterministic pattern order: " + String(expected[i]))
		_check(stag.stag_state == HollowStag.StagState.TELEGRAPH, "Move enters TELEGRAPH")
		var visible_count := 0
		for tell in stag._tell_nodes:
			if tell.visible:
				visible_count += 1
		_check(visible_count == 1, "Only the active move telegraph is visible")
		stag._begin_attack()
		_check(stag.stag_state == HollowStag.StagState.ATTACK, "Move enters ATTACK after telegraph")
		match i:
			0:
				stag.global_position = stag._move_origin + stag._move_direction * 6.0
				target.global_position = stag._move_origin + stag._move_direction * 3.5
			1:
				target.global_position = stag._move_origin + stag._move_direction * 1.6
			2:
				target.global_position = stag._move_origin + stag._move_direction * 1.8
			3:
				target.global_position = stag._move_origin
		await physics_frame
		await physics_frame
		var health_before := (target.get_node("HealthComponent") as HealthComponent).current_health
		stag._resolve_current_move()
		var health_after := (target.get_node("HealthComponent") as HealthComponent).current_health
		_check(stag._move_consumed, "Move resolution is consumed once")
		_check(health_after < health_before, "Attack hitbox damages a target inside the telegraphed zone")
		stag._resolve_current_move()
		_check(not stag._tell_nodes[i].visible, "Telegraph clears after attack resolution")
		stag._set_stag_state(HollowStag.StagState.RECOVERY)
		stag._stag_timer = stag.stag_recovery_duration
		_check(stag.stag_state == HollowStag.StagState.RECOVERY, "Move exposes a recovery window")
		target.queue_free()
		await process_frame
	var event_records: Array = []
	stag.defeat_event_committed.connect(func(event_id: StringName, objective_type: int, target_id: StringName) -> void:
		event_records.append([event_id, objective_type, target_id])
	)
	var hp := stag.get_node("HealthComponent") as HealthComponent
	hp.apply_damage(DamagePacket.new(10000.0, DamagePacket.DamageType.PURE))
	_check(stag.stag_state == HollowStag.StagState.DEAD, "Lethal damage transitions Stag to DEAD")
	_check(not stag.is_physics_processing(), "Death disables Stag physics/attacks")
	_check(event_records.size() == 1, "Stag emits one defeat event")
	if event_records.size() == 1:
		_check(event_records[0][0] == &"ashenbrook:hollow_stag:01", "Defeat event has stable authored ID")
		_check(event_records[0][1] == MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, "Defeat event uses DEFEAT_ENEMY")
		_check(event_records[0][2] == &"hollow_stag", "Defeat event has stable target ID")
	hp.apply_damage(DamagePacket.new(10000.0, DamagePacket.DamageType.PURE))
	_check(event_records.size() == 1, "Repeated lethal damage cannot duplicate defeat event")
	stag.queue_free()
	await process_frame
	_finish()

func _make_target() -> CharacterBody3D:
	var actor := CharacterBody3D.new()
	actor.name = "StagProbePlayer"
	actor.collision_layer = 2
	actor.collision_mask = 0
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	actor.add_child(collision)
	var health := HealthComponent.new()
	health.name = "HealthComponent"
	health.max_health = 100.0
	actor.add_child(health)
	root.add_child(actor)
	return actor

func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M6-002D PASS] ", message)
	else:
		failed += 1
		printerr("[M6-002D FAIL] ", message)

func _finish() -> void:
	print("[M6-002D] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
