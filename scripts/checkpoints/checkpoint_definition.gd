class_name CheckpointDefinition
extends Resource
## Authored recovery point with stable scene and spawn identifiers.
@export var checkpoint_id: StringName
@export var scene_path: String
@export var spawn_id: StringName
func is_valid() -> bool:
	return checkpoint_id != &"" and scene_path.begins_with("res://") and ResourceLoader.exists(scene_path) and spawn_id != &""
