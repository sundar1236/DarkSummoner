class_name MissionManager
extends Node
## Data-driven mission registry, event objectives and one-time first-clear rewards.
signal mission_state_changed(mission_id: StringName, state: int)
signal objective_progress_changed(mission_id: StringName, objective_id: StringName, current: int, required: int)
signal mission_completed(mission_id: StringName)
enum State { LOCKED, AVAILABLE, ACTIVE, COMPLETED }
var _definitions: Dictionary = {}
var _progress: Dictionary = {}
var _progression: CharacterProgression
var _mastery: OccupationAbilityRuntime
var _save_manager: SaveManager
var _active_mission_id: StringName = &""
var _consumed_event_ids: Dictionary = {}

func configure(progression: CharacterProgression, save_manager: SaveManager = null) -> void:
	_progression = progression
	_save_manager = save_manager
	_mastery = progression.get_parent().get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime if progression.get_parent() != null else null

func register_missions(definitions: Array[MissionDefinition]) -> bool:
	_definitions.clear()
	_progress.clear()
	_active_mission_id = &""
	_consumed_event_ids.clear()
	for definition in definitions:
		if definition == null or not definition.is_valid() or _definitions.has(definition.mission_id):
			_definitions.clear()
			_progress.clear()
			return false
		_definitions[definition.mission_id] = definition
		_progress[definition.mission_id] = _new_progress(definition)
	for mission_id in _definitions:
		for prerequisite in _definitions[mission_id].prerequisite_mission_ids:
			if not _definitions.has(prerequisite):
				_definitions.clear()
				_progress.clear()
				return false
	if _has_dependency_cycle():
		_definitions.clear()
		_progress.clear()
		return false
	_refresh_available_states()
	return true

func get_mission_state(mission_id: StringName) -> int:
	return int(_progress[mission_id]["state"]) if _progress.has(mission_id) else -1

func get_objective_progress(mission_id: StringName, objective_id: StringName) -> int:
	if not _progress.has(mission_id):
		return 0
	return int(_progress[mission_id]["objectives"].get(objective_id, 0))

func start_mission(mission_id: StringName) -> bool:
	if not _definitions.has(mission_id) or get_mission_state(mission_id) != State.AVAILABLE or _active_mission_id != &"":
		return false
	_active_mission_id = mission_id
	_progress[mission_id]["state"] = State.ACTIVE
	if _save_manager != null and not _save_manager.save_campaign():
		_progress[mission_id]["state"] = State.AVAILABLE
		_active_mission_id = &""
		return false
	mission_state_changed.emit(mission_id, State.ACTIVE)
	return true

func record_objective_event(objective_type: int, target_id: StringName, amount: int = 1) -> int:
	if _active_mission_id == &"" or amount <= 0:
		return 0
	var definition: MissionDefinition = _definitions[_active_mission_id]
	var progress: Dictionary = _progress[_active_mission_id]
	var changed := 0
	for objective in definition.objectives:
		if int(objective.objective_type) != objective_type or objective.target_id != target_id:
			continue
		var current := int(progress["objectives"].get(objective.objective_id, 0))
		var updated := mini(current + amount, objective.required_count)
		if updated == current:
			continue
		progress["objectives"][objective.objective_id] = updated
		objective_progress_changed.emit(_active_mission_id, objective.objective_id, updated, objective.required_count)
		changed += updated - current
	return changed

## Records a stable authored event once and persists its ID with mission progress.
## If the save transaction fails, both the objective progress and event claim roll back.
func record_objective_event_once(event_id: StringName, objective_type: int, target_id: StringName, amount: int = 1) -> int:
	if event_id == &"" or _consumed_event_ids.has(event_id) or _active_mission_id == &"" or amount <= 0:
		return 0
	var mission_id := _active_mission_id
	var progress_before: Dictionary = _progress[mission_id].duplicate(true)
	var changed := record_objective_event(objective_type, target_id, amount)
	if changed <= 0:
		return 0
	_consumed_event_ids[event_id] = true
	if _save_manager != null and not _save_manager.save_campaign():
		_progress[mission_id] = progress_before
		_consumed_event_ids.erase(event_id)
		var definition: MissionDefinition = _definitions[mission_id]
		for objective in definition.objectives:
			var restored := int(progress_before["objectives"].get(objective.objective_id, 0))
			objective_progress_changed.emit(mission_id, objective.objective_id, restored, objective.required_count)
		return 0
	return changed

func has_consumed_event(event_id: StringName) -> bool:
	return _consumed_event_ids.has(event_id)

func is_active_mission_ready_to_complete() -> bool:
	if _active_mission_id == &"":
		return false
	var definition: MissionDefinition = _definitions[_active_mission_id]
	var values: Dictionary = _progress[_active_mission_id]["objectives"]
	for objective in definition.objectives:
		if int(values.get(objective.objective_id, 0)) < objective.required_count:
			return false
	return true

func complete_active_mission() -> bool:
	if _active_mission_id == &"" or not is_active_mission_ready_to_complete() or _progression == null:
		return false
	var mission_id := _active_mission_id
	var definition: MissionDefinition = _definitions[mission_id]
	var xp_before := _progression.export_campaign_state()
	var mastery_before := _mastery_state_snapshot()
	var mission_before: Dictionary = _progress[mission_id].duplicate(true)
	if definition.first_clear_xp > 0 and not _progression.claim_xp(StringName("mission:%s" % mission_id), definition.first_clear_xp):
		return false
	_progress[mission_id]["state"] = State.COMPLETED
	_active_mission_id = &""
	_refresh_available_states()
	if _save_manager != null and not _save_manager.save_campaign():
		_progression.restore_campaign_state(xp_before)
		_restore_mastery_snapshot(mastery_before)
		_progress[mission_id] = mission_before
		_active_mission_id = mission_id
		_refresh_available_states()
		return false
	mission_state_changed.emit(mission_id, State.COMPLETED)
	mission_completed.emit(mission_id)
	return true

func claim_discovery_reward(discovery_id: StringName, amount: int) -> bool:
	if discovery_id == &"" or amount <= 0 or _progression == null:
		return false
	var before := _progression.export_campaign_state()
	var mastery_before := _mastery_state_snapshot()
	if not _progression.claim_xp(StringName("discovery:%s" % discovery_id), amount):
		return false
	if _save_manager != null and not _save_manager.save_campaign():
		_progression.restore_campaign_state(before)
		_restore_mastery_snapshot(mastery_before)
		return false
	return true

func _mastery_state_snapshot() -> Dictionary:
	return _mastery.export_campaign_state() if _mastery != null else {}

func _restore_mastery_snapshot(data: Dictionary) -> void:
	if _mastery != null and not data.is_empty():
		_mastery.restore_campaign_state(data)

func export_campaign_state() -> Dictionary:
	var missions: Dictionary = {}
	for mission_id in _progress:
		var entry: Dictionary = _progress[mission_id]
		var objectives: Dictionary = {}
		for objective_id in entry["objectives"]:
			objectives[String(objective_id)] = int(entry["objectives"][objective_id])
		missions[String(mission_id)] = {"state": int(entry["state"]), "objectives": objectives}
	var event_ids: Array[String] = []
	for event_id in _consumed_event_ids:
		event_ids.append(String(event_id))
	event_ids.sort()
	return {"active_mission_id": String(_active_mission_id), "missions": missions, "consumed_event_ids": event_ids}

func validate_campaign_state(data: Dictionary) -> bool:
	if not data.has("missions") or not data["missions"] is Dictionary:
		return false
	var event_ids: Variant = data.get("consumed_event_ids", [])
	if not event_ids is Array:
		return false
	var seen_events: Dictionary = {}
	for raw_event_id in event_ids:
		var event_id := String(raw_event_id)
		if event_id.strip_edges().is_empty() or seen_events.has(event_id):
			return false
		seen_events[event_id] = true
	var incoming: Dictionary = data["missions"]
	if incoming.size() != _definitions.size():
		return false
	var active_id := StringName(data.get("active_mission_id", ""))
	var active_count := 0
	for mission_id in _definitions:
		var key := String(mission_id)
		if not incoming.has(key) or not _valid_progress_entry(_definitions[mission_id], incoming[key]):
			return false
		var saved_state := int(incoming[key]["state"])
		var prerequisites_met := true
		for prerequisite in _definitions[mission_id].prerequisite_mission_ids:
			if not incoming.has(String(prerequisite)) or int(incoming[String(prerequisite)]["state"]) != State.COMPLETED:
				prerequisites_met = false
				break
		if saved_state == State.LOCKED and prerequisites_met:
			return false
		if saved_state != State.LOCKED and not prerequisites_met:
			return false
		if saved_state == State.ACTIVE:
			active_count += 1
	if active_count > 1 or (active_count == 1 and active_id == &""):
		return false
	if active_id != &"" and (not incoming.has(String(active_id)) or int(incoming[String(active_id)]["state"]) != State.ACTIVE):
		return false
	return true

func restore_campaign_state(data: Dictionary) -> bool:
	if not validate_campaign_state(data):
		return false
	var restored: Dictionary = {}
	var incoming: Dictionary = data["missions"]
	for mission_id in _definitions:
		var saved: Dictionary = incoming[String(mission_id)]
		var objectives: Dictionary = {}
		for objective in _definitions[mission_id].objectives:
			objectives[objective.objective_id] = int(saved["objectives"][String(objective.objective_id)])
		restored[mission_id] = {"state": int(saved["state"]), "objectives": objectives}
	_progress = restored
	_active_mission_id = StringName(data.get("active_mission_id", ""))
	_consumed_event_ids.clear()
	for raw_event_id in data.get("consumed_event_ids", []):
		_consumed_event_ids[StringName(raw_event_id)] = true
	return true

func _new_progress(definition: MissionDefinition) -> Dictionary:
	var objectives: Dictionary = {}
	for objective in definition.objectives:
		objectives[objective.objective_id] = 0
	return {"state": State.LOCKED, "objectives": objectives}

func _refresh_available_states() -> void:
	for mission_id in _definitions:
		var entry: Dictionary = _progress[mission_id]
		if int(entry["state"]) == State.COMPLETED or int(entry["state"]) == State.ACTIVE:
			continue
		var unlocked := true
		for prerequisite in _definitions[mission_id].prerequisite_mission_ids:
			if get_mission_state(prerequisite) != State.COMPLETED:
				unlocked = false
				break
		var state := State.AVAILABLE if unlocked else State.LOCKED
		if int(entry["state"]) != state:
			entry["state"] = state
			mission_state_changed.emit(mission_id, state)

func _has_dependency_cycle() -> bool:
	var visiting: Dictionary = {}
	var visited: Dictionary = {}
	for mission_id in _definitions:
		if _visit_dependency(mission_id, visiting, visited):
			return true
	return false

func _visit_dependency(mission_id: StringName, visiting: Dictionary, visited: Dictionary) -> bool:
	if visiting.has(mission_id):
		return true
	if visited.has(mission_id):
		return false
	visiting[mission_id] = true
	for prerequisite in _definitions[mission_id].prerequisite_mission_ids:
		if _visit_dependency(prerequisite, visiting, visited):
			return true
	visiting.erase(mission_id)
	visited[mission_id] = true
	return false

func _valid_progress_entry(definition: MissionDefinition, entry: Variant) -> bool:
	if not entry is Dictionary or not entry.has("state") or not entry.has("objectives") or not entry["objectives"] is Dictionary:
		return false
	var state := int(entry["state"])
	if state < State.LOCKED or state > State.COMPLETED:
		return false
	var values: Dictionary = entry["objectives"]
	if values.size() != definition.objectives.size():
		return false
	for objective in definition.objectives:
		var key := String(objective.objective_id)
		if not values.has(key):
			return false
		var count := int(values[key])
		if count < 0 or count > objective.required_count or (state == State.COMPLETED and count < objective.required_count):
			return false
	return true
