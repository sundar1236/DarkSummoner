class_name CheckpointSpawnMarker
extends Marker3D
## Authored world marker used by CampaignRuntime for checkpoint recovery.
@export var checkpoint_id: StringName
@export var spawn_id: StringName

func _ready() -> void:
	add_to_group("checkpoint_spawn_markers")
