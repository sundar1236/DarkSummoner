extends SceneTree
## M6-002B focused tests: stable mission-event IDs and save-state round trips.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var manager := MissionManager.new()
	root.add_child(manager)
	var definition := MissionDefinition.new()
	definition.mission_id = &"interaction_fixture"
	definition.display_key = &"mission.interaction_fixture"
	definition.chapter_id = &"chapter_1"
	var objective := MissionObjectiveDefinition.new()
	objective.objective_id = &"speak_to_contact"
	objective.objective_type = MissionObjectiveDefinition.ObjectiveType.INTERACT
	objective.target_id = &"fixture_contact"
	objective.required_count = 2
	definition.objectives.append(objective)
	var definitions: Array[MissionDefinition] = [definition]
	_check(manager.register_missions(definitions), "Interaction fixture mission registers")
	_check(manager.start_mission(&"interaction_fixture"), "Available fixture mission starts")
	_check(manager.record_objective_event_once(&"interaction:fixture_contact:01", MissionObjectiveDefinition.ObjectiveType.INTERACT, &"fixture_contact") == 1, "First stable interaction event advances objective")
	_check(manager.has_consumed_event(&"interaction:fixture_contact:01"), "Successful event ID is recorded")
	_check(manager.record_objective_event_once(&"interaction:fixture_contact:01", MissionObjectiveDefinition.ObjectiveType.INTERACT, &"fixture_contact") == 0, "Duplicate event ID is ignored")
	_check(manager.get_objective_progress(&"interaction_fixture", &"speak_to_contact") == 1, "Duplicate does not over-count objective")
	_check(manager.record_objective_event_once(&"interaction:fixture_contact:02", MissionObjectiveDefinition.ObjectiveType.INTERACT, &"fixture_contact") == 1, "Distinct event ID advances the same objective")
	_check(manager.is_active_mission_ready_to_complete(), "Required interaction count makes mission ready")
	var saved := manager.export_campaign_state()
	_check(saved.get("consumed_event_ids", []).size() == 2, "Export includes stable consumed event IDs")
	var restored := MissionManager.new()
	root.add_child(restored)
	_check(restored.register_missions(definitions), "Fresh mission manager registers same authored definitions")
	_check(restored.validate_campaign_state(saved), "Event ledger validates with mission state")
	_check(restored.restore_campaign_state(saved), "Mission state and event ledger restore together")
	_check(restored.has_consumed_event(&"interaction:fixture_contact:01"), "Restored event ledger retains prior interaction")
	_check(restored.record_objective_event_once(&"interaction:fixture_contact:01", MissionObjectiveDefinition.ObjectiveType.INTERACT, &"fixture_contact") == 0, "Previously consumed interaction remains idempotent after restore")
	var invalid := saved.duplicate(true)
	invalid["consumed_event_ids"] = ["", "duplicate", "duplicate"]
	_check(not restored.validate_campaign_state(invalid), "Empty or duplicate event IDs are rejected")
	_check(not restored.validate_campaign_state({"active_mission_id": "interaction_fixture", "missions": saved["missions"], "consumed_event_ids": "invalid"}), "Malformed event ledger is rejected")
	manager.queue_free()
	restored.queue_free()
	await process_frame
	print("[M6-002B] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M6-002B PASS] ", message)
	else:
		failed += 1
		printerr("[M6-002B FAIL] ", message)
