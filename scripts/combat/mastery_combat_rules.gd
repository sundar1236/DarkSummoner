class_name MasteryCombatRules
extends RefCounted
## Shared approved ceilings and pure calculations for M4 mastery combat integration.

const PLAYER_DAMAGE_REDUCTION_CAP := 0.35
const ENEMY_OUTGOING_REDUCTION_CAP := 0.35
const TOTAL_CRITICAL_CHANCE_CAP := 0.50
const EQUIPMENT_CRITICAL_CHANCE_CAP := 0.35
const ABILITY_MASTERY_DAMAGE_BONUS_CAP := 0.30
const COOLDOWN_EFFICIENCY_CAP := 0.20
const MASTERY_ENERGY_COST_REDUCTION_CAP := 0.15
const SHADOW_WALL_MASTERY_BARRIER_CAP := 0.20


static func get_total_critical_chance(base_chance: float, equipment_chance: float, mastery_bonus: float) -> float:
	var base := clampf(base_chance, 0.0, 1.0)
	var equipment := clampf(equipment_chance, 0.0, EQUIPMENT_CRITICAL_CHANCE_CAP)
	var mastery := maxf(mastery_bonus, 0.0)
	return minf(base + equipment + mastery, TOTAL_CRITICAL_CHANCE_CAP)


static func get_ability_mastery_damage_bonus(contributions: Array[float]) -> float:
	var total := 0.0
	for contribution in contributions:
		total += maxf(contribution, 0.0)
	return minf(total, ABILITY_MASTERY_DAMAGE_BONUS_CAP)


static func get_total_cooldown_efficiency(equipment: float, legacy: float, mastery: float) -> float:
	return minf(maxf(equipment, 0.0) + maxf(legacy, 0.0) + maxf(mastery, 0.0), COOLDOWN_EFFICIENCY_CAP)


static func get_mastery_energy_cost(base_cost: float, mastery_reduction: float) -> int:
	if not is_finite(base_cost) or base_cost <= 0.0:
		return 0
	var reduction := clampf(mastery_reduction, 0.0, MASTERY_ENERGY_COST_REDUCTION_CAP)
	return ceili(base_cost * (1.0 - reduction))


static func get_capped_damage_reduction(contributions: Array[float], cap: float = PLAYER_DAMAGE_REDUCTION_CAP) -> float:
	var total := 0.0
	for contribution in contributions:
		total += maxf(contribution, 0.0)
	return minf(total, clampf(cap, 0.0, 1.0))
