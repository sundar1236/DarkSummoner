class_name FloorOneEncounterDirector
extends RefCounted

# Floor 1 is an authored onboarding and mastery sequence, not a smaller
# version of the generic late-tower enemy-count formula.
const FLOOR_ONE_WAVES: Dictionary = {
	1: [
		["swarmer", "swarmer", "cultist", "swarmer"],
		["swarmer", "cultist", "cultist", "charger", "swarmer"]
	],
	2: [
		["swarmer", "cultist", "charger", "swarmer", "cultist"],
		["swarmer", "cultist", "charger", "charger", "swarmer", "cultist"]
	],
	3: [
		["mini_boss", "swarmer", "cultist", "swarmer", "cultist"],
		["elite", "swarmer", "cultist", "charger", "swarmer", "cultist"]
	],
	4: [
		["swarmer", "cultist", "charger", "swarmer", "cultist", "charger"],
		["swarmer", "cultist", "charger", "swarmer", "cultist", "charger", "swarmer"]
	]
}

static func get_wave_plan(level_num: int, wave_num: int, encounter_type: String) -> Array[String]:
	var result: Array[String] = []
	if level_num < 1 or level_num > 4 or wave_num < 1 or wave_num > 2:
		return result
	var waves: Array = FLOOR_ONE_WAVES.get(level_num, [])
	if waves.is_empty() or wave_num > waves.size():
		return result
	for enemy_type in waves[wave_num - 1]:
		result.append(str(enemy_type))
	if level_num == 3 and encounter_type != "elite":
		result[0] = "mini_boss" if wave_num == 1 else "elite"
	return result

static func get_boss_title(floor_num: int) -> String:
	if floor_num == 1:
		return "THE HOLLOW SENTINEL — KEEPER OF THE FIRST SEAL"
	return "LORD MALAKAR — ABYSSAL DREAD (FLOOR %d)" % floor_num
