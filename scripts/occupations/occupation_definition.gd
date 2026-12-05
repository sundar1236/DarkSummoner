class_name OccupationDefinition
extends Resource
## Approved occupation identity and mastery-branch labels. Skill effects remain data-driven
## and are intentionally not defined until their designs are approved.

enum OccupationId {
	SOUL_BINDER,
	SHADOW_ASSASSIN,
	SHADOW_MAGE,
}

@export var occupation_id: OccupationId = OccupationId.SOUL_BINDER
@export var display_name: String = ""
@export var mastery_branches: Array[StringName] = []


func is_valid() -> bool:
	if occupation_id < OccupationId.SOUL_BINDER or occupation_id > OccupationId.SHADOW_MAGE:
		return false
	if display_name.strip_edges().is_empty() or mastery_branches.size() != 3:
		return false
	var seen: Dictionary = {}
	for branch_name in mastery_branches:
		if branch_name.is_empty() or seen.has(branch_name):
			return false
		seen[branch_name] = true
	return true
