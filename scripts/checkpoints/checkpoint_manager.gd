class_name CheckpointManager
extends Node
## Registers checkpoints and persists stable recovery point identity.
signal checkpoint_activated(checkpoint_id: StringName)
var _definitions: Dictionary = {}
var _save_manager: SaveManager
var last_checkpoint_id: StringName = &""
var last_scene_path := ""
var last_spawn_id: StringName = ""
var _spawn_markers: Dictionary = {}

func configure(save_manager: SaveManager) -> void:
	_save_manager = save_manager

func register_checkpoints(definitions: Array[CheckpointDefinition]) -> bool:
	_definitions.clear()
	_spawn_markers.clear()
	for definition in definitions:
		if definition == null or not definition.is_valid() or _definitions.has(definition.checkpoint_id):
			_definitions.clear()
			return false
		_definitions[definition.checkpoint_id] = definition
	return true

func register_spawn_marker(checkpoint_id: StringName, spawn_id: StringName, marker: Node3D) -> bool:
	if not _definitions.has(checkpoint_id) or spawn_id == &"" or not is_instance_valid(marker):
		return false
	var definition: CheckpointDefinition = _definitions[checkpoint_id]
	if definition.spawn_id != spawn_id:
		return false
	_spawn_markers[String("%s:%s" % [checkpoint_id, spawn_id])] = marker
	return true

func has_last_spawn_marker() -> bool:
	var key := String("%s:%s" % [last_checkpoint_id, last_spawn_id])
	return _spawn_markers.has(key) and is_instance_valid(_spawn_markers[key])

func resolve_last_spawn_transform() -> Transform3D:
	var key := String("%s:%s" % [last_checkpoint_id, last_spawn_id])
	if not _spawn_markers.has(key) or not is_instance_valid(_spawn_markers[key]):
		return Transform3D.IDENTITY
	return (_spawn_markers[key] as Node3D).global_transform

func activate_checkpoint(checkpoint_id: StringName) -> bool:
	if not _definitions.has(checkpoint_id):
		return false
	var definition: CheckpointDefinition = _definitions[checkpoint_id]
	var marker_key := String("%s:%s" % [checkpoint_id, definition.spawn_id])
	if not _spawn_markers.has(marker_key) or not is_instance_valid(_spawn_markers[marker_key]):
		return false
	var previous := export_campaign_state()
	last_checkpoint_id = checkpoint_id
	last_scene_path = definition.scene_path
	last_spawn_id = definition.spawn_id
	if _save_manager != null and not _save_manager.save_campaign():
		restore_campaign_state(previous)
		return false
	checkpoint_activated.emit(checkpoint_id)
	return true

func export_campaign_state() -> Dictionary:
	return {"checkpoint_id": String(last_checkpoint_id), "scene_path": last_scene_path, "spawn_id": String(last_spawn_id)}

func validate_campaign_state(data: Dictionary) -> bool:
	if not data.has("checkpoint_id") or not data.has("scene_path") or not data.has("spawn_id"):
		return false
	var checkpoint_id := StringName(data["checkpoint_id"])
	var scene_path := String(data["scene_path"])
	var spawn_id := StringName(data["spawn_id"])
	if checkpoint_id == &"" and scene_path == "" and spawn_id == &"":
		return true
	if not _definitions.has(checkpoint_id):
		return false
	var definition: CheckpointDefinition = _definitions[checkpoint_id]
	return definition.scene_path == scene_path and definition.spawn_id == spawn_id

func restore_campaign_state(data: Dictionary) -> bool:
	if not validate_campaign_state(data):
		return false
	last_checkpoint_id = StringName(data["checkpoint_id"])
	last_scene_path = String(data["scene_path"])
	last_spawn_id = StringName(data["spawn_id"])
	return true
