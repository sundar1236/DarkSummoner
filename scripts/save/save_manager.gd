class_name SaveManager
extends Node
## One-slot autosave with validation, temporary-file replacement and backup recovery.
signal save_completed
signal save_failed(reason: String)
const DEFAULT_SAVE_PATH := "user://campaign_save.json"
const BACKUP_SUFFIX := ".bak"
const TEMP_SUFFIX := ".tmp"
var save_path := DEFAULT_SAVE_PATH
var _progression: CharacterProgression
var _occupation: OccupationController
var _mastery: OccupationAbilityRuntime
var _missions: MissionManager
var _checkpoints: CheckpointManager
var _restore_applied := false
var _is_restoring := false
var _pending_player_transfer: Dictionary = {}

## Called while the outgoing player is still alive, before its scene is freed.
func capture_player_state_for_transition() -> void:
	if not _ready_to_save():
		return
	_pending_player_transfer = {
		"progression": _progression.export_campaign_state(),
		"occupation": _occupation.export_campaign_state(),
		"mastery": _mastery.export_campaign_state()
	}

func configure(progression: CharacterProgression, occupation: OccupationController, mastery: OccupationAbilityRuntime, missions: MissionManager, checkpoints: CheckpointManager) -> void:
	# scene_changed fires after the outgoing scene has been freed. Use the snapshot
	# captured from tree_exiting rather than dereferencing old scene-local nodes.
	var should_transfer_state := not _pending_player_transfer.is_empty()
	var progression_state: Dictionary = _pending_player_transfer.get("progression", {})
	var occupation_state: Dictionary = _pending_player_transfer.get("occupation", {})
	var mastery_state: Dictionary = _pending_player_transfer.get("mastery", {})

	_progression = progression
	_occupation = occupation
	_mastery = mastery
	_missions = missions
	_checkpoints = checkpoints
	if not _occupation.occupation_selected.is_connected(_on_occupation_selected):
		_occupation.occupation_selected.connect(_on_occupation_selected)
	if not _mastery.mastery_node_unlocked.is_connected(_on_mastery_node_unlocked):
		_mastery.mastery_node_unlocked.connect(_on_mastery_node_unlocked)

	if should_transfer_state:
		_is_restoring = true
		var restored := (
			_progression.restore_campaign_state(progression_state)
			and _occupation.restore_campaign_state(occupation_state)
			and _mastery.restore_campaign_state(mastery_state)
		)
		_is_restoring = false
		if not restored:
			push_error("SaveManager: Could not transfer player campaign state to the replacement player.")
		else:
			_pending_player_transfer.clear()

func _on_occupation_selected(_definition: OccupationDefinition) -> void:
	if not _is_restoring:
		save_campaign()

func _on_mastery_node_unlocked(_node_id: StringName, _branch: int, _node: int) -> void:
	if not _is_restoring:
		save_campaign()

func save_campaign() -> bool:
	if not _ready_to_save():
		save_failed.emit("Campaign components are not configured.")
		return false
	var payload := {"schema_version": 1, "progression": _progression.export_campaign_state(), "occupation": _occupation.export_campaign_state(), "mastery": _mastery.export_campaign_state(), "missions": _missions.export_campaign_state(), "checkpoint": _checkpoints.export_campaign_state()}
	var temporary := save_path + TEMP_SUFFIX
	var backup := save_path + BACKUP_SUFFIX
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		save_failed.emit("Could not open temporary save file.")
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		save_failed.emit("Could not flush temporary save file.")
		return false
	var absolute_save := ProjectSettings.globalize_path(save_path)
	var absolute_temp := ProjectSettings.globalize_path(temporary)
	var absolute_backup := ProjectSettings.globalize_path(backup)
	if FileAccess.file_exists(save_path):
		if FileAccess.file_exists(backup):
			DirAccess.remove_absolute(absolute_backup)
		if DirAccess.rename_absolute(absolute_save, absolute_backup) != OK:
			DirAccess.remove_absolute(absolute_temp)
			save_failed.emit("Could not preserve previous save.")
			return false
	if DirAccess.rename_absolute(absolute_temp, absolute_save) != OK:
		if FileAccess.file_exists(backup):
			DirAccess.rename_absolute(absolute_backup, absolute_save)
		save_failed.emit("Could not replace campaign save.")
		return false
	save_completed.emit()
	return true

func load_campaign() -> bool:
	if _restore_applied or not _ready_to_save():
		return false
	var parsed := _read_save(save_path)
	if parsed.is_empty() or not _validate_payload(parsed):
		parsed = _read_save(save_path + BACKUP_SUFFIX)
	if parsed.is_empty() or not _validate_payload(parsed):
		return false
	_is_restoring = true
	var restored := (
		_progression.restore_campaign_state(parsed["progression"])
		and _occupation.restore_campaign_state(parsed["occupation"])
		and _mastery.restore_campaign_state(parsed["mastery"])
		and _missions.restore_campaign_state(parsed["missions"])
		and _checkpoints.restore_campaign_state(parsed["checkpoint"])
	)
	_is_restoring = false
	if not restored:
		return false
	_restore_applied = true
	return true

func reset_restore_guard() -> void:
	_restore_applied = false

func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var source := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(source) != OK or not parser.data is Dictionary:
		return {}
	return parser.data

func _validate_payload(data: Dictionary) -> bool:
	for key in ["schema_version", "progression", "occupation", "mastery", "missions", "checkpoint"]:
		if not data.has(key):
			return false
	if int(data["schema_version"]) != 1:
		return false
	for key in ["progression", "occupation", "mastery", "missions", "checkpoint"]:
		if not data[key] is Dictionary:
			return false
	if not _progression.validate_campaign_state(data["progression"]) or not _occupation.validate_campaign_state(data["occupation"]) or not _mastery.validate_campaign_state(data["mastery"]) or not _missions.validate_campaign_state(data["missions"]) or not _checkpoints.validate_campaign_state(data["checkpoint"]):
		return false
	return int(data["mastery"]["available_points"]) + int(data["mastery"]["spent_points"]) == int(data["progression"]["current_level"]) - 1

func _ready_to_save() -> bool:
	return _progression != null and _occupation != null and _mastery != null and _missions != null and _checkpoints != null
