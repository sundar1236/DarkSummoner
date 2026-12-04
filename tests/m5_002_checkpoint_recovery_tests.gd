extends SceneTree
## M5-002 integration test for checkpoint death recovery and objective retention.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var runtime := root.get_node_or_null("CampaignRuntime")
	_check(runtime != null, "CampaignRuntime autoload is present")
	if runtime == null:
		_finish()
		return
	runtime.set_save_path_for_testing("user://m5_002_recovery_test.json")
	var objective := MissionObjectiveDefinition.new()
	objective.objective_id = &"defeat_test_enemy"
	objective.objective_type = MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY
	objective.target_id = &"test_enemy"
	objective.required_count = 3
	var mission := MissionDefinition.new()
	mission.mission_id = &"m5_recovery_fixture"
	mission.display_key = &"mission.m5_recovery_fixture"
	mission.chapter_id = &"chapter_test"
	mission.objectives.append(objective)
	var definitions: Array[MissionDefinition] = [mission]
	_check(runtime.set_mission_definitions(definitions), "Mission fixture is registered before campaign boot")
	var scene_error := change_scene_to_file("res://scenes/arenas/m2_combat_arena.tscn")
	_check(scene_error == OK, "M2 arena scene transition starts")
	await scene_changed
	await process_frame
	await process_frame
	var player := current_scene.get_node_or_null("Player") as PlayerController
	_check(player != null, "Player is present in the gameplay scene")
	if player == null:
		_finish()
		return
	var health := player.get_node("HealthComponent") as HealthComponent
	var marker := current_scene.get_node("CheckpointStart") as CheckpointSpawnMarker
	_check(marker != null, "Authored checkpoint spawn marker is present")
	_check(runtime.get_mission_manager().start_mission(&"m5_recovery_fixture"), "Fixture mission starts")
	runtime.get_mission_manager().record_objective_event(MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, &"test_enemy", 2)
	var saved_objective_count := runtime.get_mission_manager().get_objective_progress(&"m5_recovery_fixture", &"defeat_test_enemy")
	_check(saved_objective_count == 2, "In-progress objective count is established before death")
	var marker_transform := marker.global_transform
	player.global_position = marker.global_position + Vector3(6.0, 0.0, 4.0)
	health.current_health = 0.0
	health.is_dead = true
	health.died.emit(null)
	await process_frame
	await process_frame
	await process_frame
	_check(not health.is_dead, "Checkpoint recovery clears the dead state")
	_check(is_equal_approx(health.current_health, health.max_health), "Checkpoint recovery restores full health")
	_check(player.global_position.distance_to(marker_transform.origin) < 0.05, "Player returns to the authored checkpoint transform")
	_check(runtime.get_mission_manager().get_objective_progress(&"m5_recovery_fixture", &"defeat_test_enemy") == saved_objective_count, "Death recovery preserves in-progress objective progress")
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://m5_002_recovery_test.json" + suffix))
	_finish()

func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M5-002 PASS] ", message)
	else:
		failed += 1
		printerr("[M5-002 FAIL] ", message)

func _finish() -> void:
	print("[M5-002] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
