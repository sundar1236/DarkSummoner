class_name CharacterProgression
extends Node
## Campaign XP, level thresholds and first-clear award ledger.
## Persistence is intentionally deferred to M5.

signal xp_changed(total_xp: int, awarded_xp: int, current_level: int)
signal level_up(previous_level: int, new_level: int, skill_points_awarded: int)

const MAX_LEVEL := 30
const LEVEL_THRESHOLDS: Array[int] = [
	300, 317, 334, 350, 367, 384, 401, 418, 435, 451, 468, 485,
	502, 519, 535, 552, 569, 586, 603, 620, 636, 653, 670,
	850, 912, 975, 1038, 1100, 1200
]
const MAX_CAMPAIGN_XP := 17230

var current_level: int = 1
var total_xp: int = 0
var _claimed_sources: Dictionary = {}
var _mastery_runtime: OccupationAbilityRuntime


func _ready() -> void:
	var actor := get_parent()
	if actor != null:
		_mastery_runtime = actor.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime


## Claims a one-time XP reward. source_id must uniquely identify the first-clear event.
## Returns false for invalid or already-claimed sources.
func claim_xp(source_id: StringName, amount: int) -> bool:
	if source_id == &"" or amount <= 0 or _claimed_sources.has(source_id):
		return false

	_claimed_sources[source_id] = true
	var previous_total := total_xp
	var previous_level := current_level
	total_xp = mini(total_xp + amount, MAX_CAMPAIGN_XP)
	var awarded := total_xp - previous_total
	current_level = _resolve_level(total_xp)

	var levels_gained := current_level - previous_level
	if levels_gained > 0:
		if _mastery_runtime != null:
			_mastery_runtime.grant_skill_points(levels_gained)
		level_up.emit(previous_level, current_level, levels_gained)

	xp_changed.emit(total_xp, awarded, current_level)
	return true


func get_xp_required_for_next_level() -> int:
	if current_level >= MAX_LEVEL:
		return 0
	return LEVEL_THRESHOLDS[current_level - 1]


func get_xp_progress_in_current_level() -> int:
	return total_xp - get_total_xp_for_level(current_level)


func get_xp_remaining_for_next_level() -> int:
	if current_level >= MAX_LEVEL:
		return 0
	return get_xp_required_for_next_level() - get_xp_progress_in_current_level()


func get_claimed_source_count() -> int:
	return _claimed_sources.size()


static func get_total_xp_for_level(level: int) -> int:
	var safe_level := clampi(level, 1, MAX_LEVEL)
	var total := 0
	for index in range(safe_level - 1):
		total += LEVEL_THRESHOLDS[index]
	return total


static func _resolve_level(xp: int) -> int:
	var resolved := 1
	var remaining := xp
	for threshold in LEVEL_THRESHOLDS:
		if remaining < threshold:
			break
		remaining -= threshold
		resolved += 1
	return resolved
