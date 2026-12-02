class_name FloorOneLootDirector
extends RefCounted

# Permanent gear is intentionally uncommon during the first expedition.
# Run-only runes and relics continue to use the Summoning Circle drop flow.
const COMMON_GEAR: Dictionary = {
	"swarmer": ["ranger_boots", "wraith_ring"],
	"cultist": ["void_helm", "ember_amulet"],
	"charger": ["iron_shield", "ranger_boots"],
	"elite": ["void_helm", "iron_shield", "ember_amulet", "wraith_ring", "ranger_boots"],
	"mini_boss": ["shadow_dagger", "iron_shield", "void_helm", "ember_amulet", "wraith_ring", "ranger_boots"]
}
const DROP_CHANCE: Dictionary = {
	"swarmer": 0.035,
	"cultist": 0.055,
	"charger": 0.085,
	"elite": 0.75,
	"mini_boss": 1.0
}
const GUARDIAN_REWARDS: Array[String] = [
	"shadow_blade", "void_shield", "storm_circlet",
	"titan_greaves", "void_pendant", "soul_band"
]

static func roll_enemy_drop(enemy_type: String, roll: float = -1.0) -> String:
	var chance := float(DROP_CHANCE.get(enemy_type, 0.0))
	var resolved_roll := randf() if roll < 0.0 else clampf(roll, 0.0, 1.0)
	if resolved_roll >= chance:
		return ""
	var pool: Array = COMMON_GEAR.get(enemy_type, [])
	if pool.is_empty():
		return ""
	return str(pool[randi_range(0, pool.size() - 1)])

static func roll_guardian_drop(roll_index: int = -1) -> String:
	var index := randi_range(0, GUARDIAN_REWARDS.size() - 1) if roll_index < 0 else posmod(roll_index, GUARDIAN_REWARDS.size())
	return GUARDIAN_REWARDS[index]

static func get_drop_chance(enemy_type: String) -> float:
	return float(DROP_CHANCE.get(enemy_type, 0.0))
