extends SceneTree
## M6-002C tests for Crawler melee and Hound committed-lunge encounter variants.
var passed := 0
var failed := 0
func _init() -> void:
	call_deferred("_run")
func _run() -> void:
	var crawler_scene := load("res://scenes/enemies/hollow_crawler.tscn") as PackedScene
	var hound_scene := load("res://scenes/enemies/gloom_hound.tscn") as PackedScene
	_check(crawler_scene != null, "Hollow Crawler scene loads")
	_check(hound_scene != null, "Gloom Hound scene loads")
	if crawler_scene == null or hound_scene == null:
		_finish()
		return
	var crawler := crawler_scene.instantiate() as EnemyController
	var hound := hound_scene.instantiate() as EnemyController
	root.add_child(crawler)
	root.add_child(hound)
	await process_frame
	_check(crawler.attack_style == EnemyController.AttackStyle.MELEE, "Crawler retains close-range melee")
	_check(crawler.chase_speed < hound.chase_speed, "Hound has faster pursuit than Crawler")
	_check(hound.attack_style == EnemyController.AttackStyle.LUNGE, "Hound uses committed lunge")
	_check(hound.get_node_or_null("LungePath") != null, "Hound has directional path telegraph")
	_check(not (hound.get_node("LungePath") as MeshInstance3D).visible, "Lunge path is hidden outside telegraph")
	var target := CharacterBody3D.new()
	target.name = "ProbePlayer"
	target.add_to_group("players")
	var health := HealthComponent.new()
	health.name = "HealthComponent"
	health.max_health = 100.0
	target.add_child(health)
	root.add_child(target)
	await process_frame
	crawler.global_position = Vector3.ZERO
	target.global_position = Vector3(0.0, 0.0, -1.4)
	crawler.target = target
	var crawler_hits := [0]
	crawler.attack_resolved.connect(func(_hit: bool) -> void: crawler_hits[0] += 1)
	crawler._begin_telegraph()
	_check(crawler.state == EnemyController.State.TELEGRAPH, "Crawler enters telegraph")
	_check((crawler.get_node("Telegraph") as MeshInstance3D).visible, "Crawler warning indicator is visible")
	crawler._timer = 0.01
	crawler._physics_process(0.02)
	_check(crawler.state == EnemyController.State.ATTACK, "Crawler attacks after wind-up")
	_check(crawler_hits[0] == 1, "Crawler attack resolves once")
	crawler._physics_process(0.2)
	_check(crawler.state == EnemyController.State.RECOVERY, "Crawler enters recovery")
	var health_before := health.current_health
	target.global_position = Vector3(0.0, 0.0, -4.0)
	hound.global_position = Vector3.ZERO
	hound.target = target
	var hound_hits := [0]
	hound.attack_resolved.connect(func(_hit: bool) -> void: hound_hits[0] += 1)
	hound._begin_telegraph()
	_check((hound.get_node("LungePath") as MeshInstance3D).visible, "Hound exposes directional runway telegraph")
	hound._timer = 0.01
	hound._physics_process(0.02)
	_check(hound.state == EnemyController.State.ATTACK, "Hound commits after wind-up")
	# CharacterBody3D.move_and_slide() uses the engine physics tick, not the
	# arbitrary delta passed to a manual _physics_process() call. Let real ticks
	# advance the committed lunge so this test measures actual movement.
	for _physics_tick in range(60):
		if hound.state == EnemyController.State.RECOVERY:
			break
		await physics_frame
	_check(hound.state == EnemyController.State.RECOVERY, "Hound recovers after one lunge")
	_check(hound_hits[0] == 1, "Hound attack resolution occurs once")
	_check(health.current_health < health_before, "Hound lunge connects after closing distance")
	var events: Array = []
	var hound_health := hound.get_node("HealthComponent") as HealthComponent
	hound.defeat_event_id = &"ashenbrook:hound:probe:01"
	hound.defeat_target_id = &"gloom_hound"
	hound.defeat_event_committed.connect(func(event_id: StringName, objective_type: int, target_id: StringName) -> void:
		events.append([event_id, objective_type, target_id])
	)
	hound_health.apply_damage(DamagePacket.new(1000.0, DamagePacket.DamageType.PURE))
	_check(hound.state == EnemyController.State.DEAD, "Lethal damage transitions Hound to DEAD")
	_check(events.size() == 1, "Hound emits one stable defeat event")
	if events.size() == 1:
		_check(events[0][0] == &"ashenbrook:hound:probe:01", "Defeat event preserves stable ID")
		_check(events[0][1] == MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, "Defeat event uses DEFEAT_ENEMY type")
		_check(events[0][2] == &"gloom_hound", "Defeat event preserves target ID")
	crawler.queue_free()
	hound.queue_free()
	target.queue_free()
	await process_frame
	_finish()
func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M6-002C PASS] ", message)
	else:
		failed += 1
		printerr("[M6-002C FAIL] ", message)
func _finish() -> void:
	print("[M6-002C] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
