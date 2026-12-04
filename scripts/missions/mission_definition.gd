class_name MissionDefinition
extends Resource
## Immutable authored mission data; runtime progress is stored separately.
enum Category { MAIN, SIDE, SIDE_CHAIN, EXPLORATION, CHALLENGE }
@export var mission_id: StringName
@export var display_key: StringName
@export var chapter_id: StringName
@export var category: Category = Category.MAIN
@export var prerequisite_mission_ids: Array[StringName] = []
@export var objectives: Array[MissionObjectiveDefinition] = []
@export_range(0, 17230, 1) var first_clear_xp: int = 0
func is_valid() -> bool:
	if mission_id == &"" or display_key == &"" or chapter_id == &"" or first_clear_xp < 0 or objectives.is_empty():
		return false
	var seen: Dictionary = {}
	for objective in objectives:
		if objective == null or not objective.is_valid() or seen.has(objective.objective_id):
			return false
		seen[objective.objective_id] = true
	var prereqs: Dictionary = {}
	for prerequisite in prerequisite_mission_ids:
		if prerequisite == &"" or prerequisite == mission_id or prereqs.has(prerequisite):
			return false
		prereqs[prerequisite] = true
	return true
