class_name AbilityController
extends Node
## Shared four-slot activation contract. Occupation-specific effects subscribe to
## activation_requested; this controller owns validation, cooldowns and energy costs only.

signal loadout_changed
signal activation_requested(definition: AbilityDefinition, target: Node3D)

@export_range(0.0, 1000.0, 0.5) var maximum_energy: float = 0.0
@export_range(0.0, 1000.0, 0.5) var current_energy: float = 0.0

var _actor: Node3D
var _health: HealthComponent
var _dodge: DodgeController
var _loadout: Dictionary = {}
var _cooldowns: Dictionary = {}
var _equipment_cooldown_efficiency := 0.0
var _legacy_cooldown_efficiency := 0.0
var _mastery_cooldown_efficiency := 0.0
var _mastery_energy_cost_reduction := 0.0


func _ready() -> void:
	_actor = get_parent() as Node3D
	if _actor != null:
		_health = _actor.get_node_or_null("HealthComponent") as HealthComponent
		_dodge = _actor.get_node_or_null("DodgeController") as DodgeController
	maximum_energy = maxf(maximum_energy, 0.0)
	current_energy = clampf(current_energy, 0.0, maximum_energy)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	for slot in _cooldowns.keys():
		_cooldowns[slot] = maxf(float(_cooldowns[slot]) - delta, 0.0)


func configure_loadout(abilities: Array[AbilityDefinition]) -> bool:
	var candidate: Dictionary = {}
	for definition in abilities:
		if definition == null or not definition.is_valid() or candidate.has(definition.slot):
			return false
		candidate[definition.slot] = definition
	_loadout = candidate
	_cooldowns.clear()
	loadout_changed.emit()
	return true


func clear_loadout() -> void:
	_loadout.clear()
	_cooldowns.clear()
	loadout_changed.emit()


## Resource efficiencies are injected by progression systems; this controller applies
## the shared ceilings once, at the point of activation.
func set_resource_efficiencies(equipment: float, legacy: float, mastery: float, energy_mastery: float) -> void:
	_equipment_cooldown_efficiency = maxf(equipment, 0.0)
	_legacy_cooldown_efficiency = maxf(legacy, 0.0)
	_mastery_cooldown_efficiency = maxf(mastery, 0.0)
	_mastery_energy_cost_reduction = clampf(energy_mastery, 0.0, MasteryCombatRules.MASTERY_ENERGY_COST_REDUCTION_CAP)


func get_total_cooldown_efficiency() -> float:
	return MasteryCombatRules.get_total_cooldown_efficiency(_equipment_cooldown_efficiency, _legacy_cooldown_efficiency, _mastery_cooldown_efficiency)


func get_modified_energy_cost(base_cost: float) -> int:
	if not is_finite(base_cost) or base_cost <= 0.0:
		return 0
	return MasteryCombatRules.get_mastery_energy_cost(base_cost, _mastery_energy_cost_reduction)


func try_activate(slot: AbilityDefinition.Slot, target: Node3D = null) -> bool:
	if _actor == null or not is_instance_valid(_actor):
		return false
	if _health == null or _health.is_dead:
		return false
	if _dodge != null and _dodge.is_dodging():
		return false
	if not _loadout.has(slot):
		return false
	if float(_cooldowns.get(slot, 0.0)) > 0.0:
		return false

	var definition := _loadout[slot] as AbilityDefinition
	if definition == null:
		return false
	var final_energy_cost := get_modified_energy_cost(definition.energy_cost)
	if current_energy < final_energy_cost:
		return false

	current_energy = maxf(current_energy - float(final_energy_cost), 0.0)
	_cooldowns[slot] = definition.cooldown_seconds * (1.0 - get_total_cooldown_efficiency())
	activation_requested.emit(definition, target)
	return true


func set_energy(current: float, maximum: float) -> bool:
	if not is_finite(current) or not is_finite(maximum) or maximum < 0.0:
		return false
	if current < 0.0 or current > maximum:
		return false
	maximum_energy = maximum
	current_energy = current
	return true


func add_energy(amount: float) -> float:
	if not is_finite(amount) or amount <= 0.0 or maximum_energy <= 0.0:
		return 0.0
	var previous: float = current_energy
	current_energy = minf(current_energy + amount, maximum_energy)
	return current_energy - previous


func get_ability(slot: AbilityDefinition.Slot) -> AbilityDefinition:
	return _loadout.get(slot) as AbilityDefinition


func get_cooldown_remaining(slot: AbilityDefinition.Slot) -> float:
	return float(_cooldowns.get(slot, 0.0))
