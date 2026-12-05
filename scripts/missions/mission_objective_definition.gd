class_name MissionObjectiveDefinition
extends Resource
## Authored event-driven objective contract.
enum ObjectiveType { REACH_TRIGGER, INTERACT, DEFEAT_ENEMY, COLLECT_ITEM, DISCOVER_MEMORY }
@export var objective_id: StringName
@export var objective_type: ObjectiveType = ObjectiveType.REACH_TRIGGER
@export var target_id: StringName
@export_range(1, 999, 1) var required_count: int = 1
func is_valid() -> bool:
	return objective_id != &"" and target_id != &"" and required_count > 0 and objective_type >= 0 and objective_type <= ObjectiveType.DISCOVER_MEMORY
