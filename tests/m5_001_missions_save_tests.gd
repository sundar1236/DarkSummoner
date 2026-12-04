extends SceneTree
## M5-001 focused headless tests: mission lifecycle, one-time rewards and campaign persistence.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/player/player.tscn") as PackedScene
	_check(packed != null, "Player fixture loads")
	if packed == null:
		_finish()
		return
	var player := packed.instantiate() as PlayerController
	get_root().add_child(player)
	await process_frame
	var progression := player.get_node("CharacterProgression") as CharacterProgression
	var occupation := player.get_node("OccupationController") as OccupationController
	var mastery := player.get_node("OccupationAbilityRuntime") as OccupationAbilityRuntime
	var save := SaveManager.new()
	var missions := MissionManager.new()
	var checkpoints := CheckpointManager.new()
	get_root().add_child(save)
	get_root().add_child(missions)
	get_root().add_child(checkpoints)
	var path := "user://m5_test_campaign.json"
	save.save_path = path
	save.configure(progression, occupation, mastery, missions, checkpoints)
	missions.configure(progression, save)
	checkpoints.configure(save)

	var first := _make_mission(&"mission_one", &"", 40)
	var second := _make_mission(&"mission_two", &"mission_one", 60)
	var definitions: Array[MissionDefinition] = [first, second]
	_check(missions.register_missions(definitions), "Valid mission registry registers")
	_check(missions.get_mission_state(&"mission_one") == MissionManager.State.AVAILABLE, "Root mission unlocks")
	_check(missions.get_mission_state(&"mission_two") == MissionManager.State.LOCKED, "Dependent mission remains locked")
	_check(not missions.start_mission(&"mission_two"), "Locked mission cannot start")
	_check(missions.start_mission(&"mission_one"), "Available mission starts")
	_check(not missions.is_active_mission_ready_to_complete(), "Incomplete objectives block completion")
	_check(missions.record_objective_event(MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, &"crawler") == 1, "Enemy event advances objective")
	_check(missions.record_objective_event(MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, &"crawler", 5) == 1, "Objective count clamps to requirement")
	_check(missions.record_objective_event(MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, &"crawler") == 0, "Repeated events do not over-count")
	_check(missions.complete_active_mission(), "Mission completion commits")
	_check(progression.total_xp == 40, "Mission XP is awarded on completion")
	_check(missions.get_mission_state(&"mission_two") == MissionManager.State.AVAILABLE, "Completion unlocks dependent mission")
	_check(missions.start_mission(&"mission_two"), "Unlocked dependent mission starts")
	_check(missions.record_objective_event(MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, &"crawler") == 1, "Active mission objective progress is recorded")
	_check(not progression.claim_xp(&"mission:mission_one", 40), "Mission first-clear source rejects duplicate")
	_check(missions.claim_discovery_reward(&"memory_site_a", 25), "Discovery reward is separately claimable")
	_check(not missions.claim_discovery_reward(&"memory_site_a", 25), "Discovery reward cannot be claimed twice")
	_check(progression.claim_xp(&"test_level_award", 617), "Fixture reaches Level 3")
	_check(occupation.unlock_selection(), "Occupation choice unlocks")
	_check(occupation.select_occupation(OccupationDefinition.OccupationId.SOUL_BINDER), "Occupation choice is selected")
	_check(mastery.get_available_skill_points() == 2, "Two earned mastery points are banked")

	var checkpoint := CheckpointDefinition.new()
	checkpoint.checkpoint_id = &"ash_checkpoint"
	checkpoint.scene_path = "res://scenes/player/player.tscn"
	checkpoint.spawn_id = &"entry"
	var checkpoint_defs: Array[CheckpointDefinition] = [checkpoint]
	_check(checkpoints.register_checkpoints(checkpoint_defs), "Checkpoint definition validates")
	var marker := Node3D.new()
	get_root().add_child(marker)
	marker.position = Vector3(2.0, 0.0, 3.0)
	_check(checkpoints.register_spawn_marker(&"ash_checkpoint", &"entry", marker), "Spawn marker registers")
	_check(checkpoints.activate_checkpoint(&"ash_checkpoint"), "Checkpoint activation autosaves")
	_check(checkpoints.resolve_last_spawn_transform().origin == marker.global_position, "Checkpoint resolves spawn marker transform")
	_check(save.save_campaign(), "Campaign save succeeds")
	_check(FileAccess.file_exists(path), "Campaign save file exists")

	var player_b := packed.instantiate() as PlayerController
	get_root().add_child(player_b)
	await process_frame
	var progression_b := player_b.get_node("CharacterProgression") as CharacterProgression
	var occupation_b := player_b.get_node("OccupationController") as OccupationController
	var mastery_b := player_b.get_node("OccupationAbilityRuntime") as OccupationAbilityRuntime
	var save_b := SaveManager.new()
	var missions_b := MissionManager.new()
	var checkpoints_b := CheckpointManager.new()
	get_root().add_child(save_b)
	get_root().add_child(missions_b)
	get_root().add_child(checkpoints_b)
	save_b.save_path = path
	save_b.configure(progression_b, occupation_b, mastery_b, missions_b, checkpoints_b)
	missions_b.configure(progression_b, save_b)
	checkpoints_b.configure(save_b)
	_check(missions_b.register_missions(definitions), "Fresh runtime registers mission data")
	_check(checkpoints_b.register_checkpoints(checkpoint_defs), "Fresh runtime registers checkpoint data")
	var marker_b := Node3D.new()
	get_root().add_child(marker_b)
	_check(checkpoints_b.register_spawn_marker(&"ash_checkpoint", &"entry", marker_b), "Fresh runtime registers spawn marker")
	_check(save_b.load_campaign(), "Campaign restores into fresh runtime")
	_check(progression_b.total_xp == 682, "Restore preserves XP and claim ledger")
	_check(occupation_b.selected_occupation != null and occupation_b.selected_occupation.occupation_id == OccupationDefinition.OccupationId.SOUL_BINDER, "Restore preserves permanent occupation")
	_check(mastery_b.get_available_skill_points() == 2, "Restore preserves mastery ledger")
	_check(missions_b.get_mission_state(&"mission_one") == MissionManager.State.COMPLETED, "Restore preserves mission completion")
	_check(missions_b.get_mission_state(&"mission_two") == MissionManager.State.ACTIVE, "Restore resumes the active mission")
	_check(missions_b.get_objective_progress(&"mission_two", &"defeat_crawler") == 1, "Restore preserves in-progress objective count")
	_check(checkpoints_b.last_checkpoint_id == &"ash_checkpoint" and checkpoints_b.last_spawn_id == &"entry", "Restore preserves checkpoint identity")
	_check(not save_b.load_campaign(), "Save cannot be applied twice to same runtime")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".bak"))
	var corrupt := FileAccess.open(path, FileAccess.WRITE)
	corrupt.store_string("{invalid")
	corrupt.close()
	var save_c := SaveManager.new()
	get_root().add_child(save_c)
	save_c.save_path = path
	save_c.configure(progression_b, occupation_b, mastery_b, missions_b, checkpoints_b)
	_check(not save_c.load_campaign(), "Malformed save is rejected")
	var future := FileAccess.open(path, FileAccess.WRITE)
	future.store_string("{\"schema_version\":99}")
	future.close()
	save_c.reset_restore_guard()
	_check(not save_c.load_campaign(), "Unsupported future schema is rejected")

	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	for node: Node in [player, player_b, marker, marker_b, save, missions, checkpoints, save_b, missions_b, checkpoints_b, save_c]:
		node.queue_free()
	await process_frame
	_finish()

func _make_mission(id: StringName, prerequisite: StringName, reward: int) -> MissionDefinition:
	var definition := MissionDefinition.new()
	definition.mission_id = id
	definition.display_key = StringName("mission.%s" % id)
	definition.chapter_id = &"chapter_1"
	definition.first_clear_xp = reward
	if prerequisite != &"":
		definition.prerequisite_mission_ids.append(prerequisite)
	var objective := MissionObjectiveDefinition.new()
	objective.objective_id = &"defeat_crawler"
	objective.objective_type = MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY
	objective.target_id = &"crawler"
	objective.required_count = 2
	definition.objectives.append(objective)
	return definition

func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M5-001 PASS] ", message)
	else:
		failed += 1
		printerr("[M5-001 FAIL] ", message)

func _finish() -> void:
	print("[M5-001] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
