extends SceneTree
## M5-002 integration test for same-scene recovery, cross-scene routing and objective retention.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var runtime := root.get_node_or_null("CampaignRuntime") as CampaignRuntimeController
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
	var marker := current_scene.get_node_or_null("CheckpointStart") as CheckpointSpawnMarker
	_check(marker != null, "Authored checkpoint spawn marker is present")
	if marker == null:
		_finish()
		return
	_check(runtime.get_mission_manager().start_mission(&"m5_recovery_fixture"), "Fixture mission starts")
	runtime.get_mission_manager().record_objective_event(MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, &"test_enemy", 2)
	var objective_count := runtime.get_mission_manager().get_objective_progress(&"m5_recovery_fixture", &"defeat_test_enemy")
	_check(objective_count == 2, "In-progress objective count is established before death")
	var marker_transform := marker.global_transform
	var transient_encounter := Node3D.new()
	transient_encounter.name = "TransientEncounterProbe"
	transient_encounter.add_to_group("checkpoint_transients")
	current_scene.add_child(transient_encounter)
	var progression := player.get_node("CharacterProgression") as CharacterProgression
	var occupation := player.get_node("OccupationController") as OccupationController
	_check(progression.claim_xp(&"m5_recovery_test_seed", 400), "Player progression fixture state is created")
	_check(occupation.unlock_selection(), "Occupation selection fixture is unlocked")
	_check(occupation.select_occupation(0), "Occupation fixture is selected")
	var expected_xp := progression.total_xp
	var expected_occupation_id := occupation.selected_occupation.occupation_id
	var mastery := player.get_node("OccupationAbilityRuntime") as OccupationAbilityRuntime
	var expected_mastery_points := mastery.get_available_skill_points()
	player.global_position = marker.global_position + Vector3(6.0, 0.0, 4.0)
	health.current_health = 0.0
	health.is_dead = true
	health.died.emit(null)
	for frame in range(4):
		await process_frame
	_check(not health.is_dead, "Same-scene recovery clears the dead state")
	_check(is_equal_approx(health.current_health, health.max_health), "Same-scene recovery restores full health")
	_check(player.global_position.distance_to(marker_transform.origin) < 0.05, "Same-scene recovery returns to the authored spawn")
	_check(not is_instance_valid(transient_encounter), "Same-scene recovery removes explicitly marked transient encounter nodes")
	_check(runtime.get_mission_manager().get_objective_progress(&"m5_recovery_fixture", &"defeat_test_enemy") == objective_count, "Same-scene death preserves objective progress")

	var fixture_error := change_scene_to_file("res://scenes/arenas/m5_recovery_fixture.tscn")
	_check(fixture_error == OK, "Secondary gameplay fixture scene transition starts")
	await scene_changed
	await process_frame
	var fixture_player := current_scene.get_node_or_null("Player") as PlayerController
	_check(fixture_player != null, "Secondary scene binds a fresh player instance")
	if fixture_player == null:
		_finish()
		return
	var fixture_health := fixture_player.get_node("HealthComponent") as HealthComponent
	fixture_player.global_position += Vector3(5.0, 0.0, 3.0)
	fixture_health.current_health = 0.0
	fixture_health.is_dead = true
	fixture_health.died.emit(null)
	for frame in range(10):
		await process_frame
	_check(current_scene != null and current_scene.scene_file_path == "res://scenes/arenas/m2_combat_arena.tscn", "Death in another scene routes back to the saved checkpoint scene")
	var recovered_player := current_scene.get_node_or_null("Player") as PlayerController
	_check(recovered_player != null, "Checkpoint scene creates a replacement player")
	if recovered_player != null:
		var recovered_health := recovered_player.get_node("HealthComponent") as HealthComponent
		var recovered_marker := current_scene.get_node_or_null("CheckpointStart") as CheckpointSpawnMarker
		_check(recovered_marker != null, "Checkpoint marker is present after cross-scene recovery")
		_check(not recovered_health.is_dead, "Cross-scene recovery clears the dead state")
		_check(is_equal_approx(recovered_health.current_health, recovered_health.max_health), "Cross-scene recovery restores full health")
		if recovered_marker != null:
			_check(recovered_player.global_position.distance_to(recovered_marker.global_position) < 0.05, "Cross-scene recovery applies the saved spawn transform")
		var recovered_progression := recovered_player.get_node("CharacterProgression") as CharacterProgression
		var recovered_occupation := recovered_player.get_node("OccupationController") as OccupationController
		var recovered_mastery := recovered_player.get_node("OccupationAbilityRuntime") as OccupationAbilityRuntime
		_check(recovered_progression.total_xp == expected_xp, "Cross-scene replacement preserves campaign XP")
		_check(recovered_occupation.selected_occupation != null and recovered_occupation.selected_occupation.occupation_id == expected_occupation_id, "Cross-scene replacement preserves selected occupation")
		_check(recovered_mastery.get_available_skill_points() == expected_mastery_points, "Cross-scene replacement preserves mastery points")
	_check(runtime.get_mission_manager().get_objective_progress(&"m5_recovery_fixture", &"defeat_test_enemy") == objective_count, "Cross-scene death preserves active objective progress")
	_finish()

func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M5-002 PASS] ", message)
	else:
		failed += 1
		printerr("[M5-002 FAIL] ", message)

func _finish() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://m5_002_recovery_test.json" + suffix))
	print("[M5-002] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
