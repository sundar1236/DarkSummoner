class_name OccupationAbilityRuntime
extends Node
## Occupation loadouts, greybox effect routing and sequential mastery point ledger.

signal ability_effect_requested(definition: AbilityDefinition, target: Node3D)
signal ability_effect_resolved(ability_id: StringName, affected_count: int)
signal mastery_node_unlocked(node_id: StringName, branch_index: int, node_index: int)
signal skill_points_changed(available_points: int, spent_points: int)

const BRANCHES := [
	[&"Soul Pact", &"Spirit Manifestation", &"Soul Command"],
	[&"Shadow Movement", &"Lethal Precision", &"Veil Techniques"],
	[&"Shadow Sorcery", &"Shadow Constructs", &"Abyssal Control"]
]
const NODES := [
	[[&"Soul Link", &"Shared Resolve", &"Resonant Bond", &"Eternal Pact"], [&"Spirit Call", &"Wraith Strike", &"Guardian Manifest", &"Spirit Convergence"], [&"Focused Command", &"Soul Intercept", &"Resonance Burst", &"Ancestral Chorus"]],
	[[&"Shadow Step", &"Veil Dash", &"Phantom Return", &"Unseen Passage"], [&"Marked Prey", &"Twin Execution", &"Weakness Exploit", &"Final Severance"], [&"Shadow Decoy", &"Veil Counter", &"Silent Field", &"Nightfall"]],
	[[&"Shadow Bolt", &"Umbral Lance", &"Void Burst", &"Eclipse Nova"], [&"Shadow Wall", &"Binding Chains", &"Phantom Spear", &"Living Construct"], [&"Grasping Field", &"Abyssal Pull", &"Null Zone", &"Abyssal Dominion"]]
]
const COSTS: Array[int] = [1, 2, 2, 4]
const MAX_ENERGY := 100.0
const ENERGY_PER_BASIC_HIT := 8.0

var _actor: CharacterBody3D
var _occupation: OccupationController
var _abilities: AbilityController
var _combat: PlayerCombatController
var _state_runtime: AbilityStateRuntime
var _occupation_id := -1
var _points := 0
var _spent := 0
var _unlocked: Dictionary = {}


func _ready() -> void:
	_actor = get_parent() as CharacterBody3D
	if _actor == null:
		return
	_occupation = _actor.get_node_or_null("OccupationController") as OccupationController
	_abilities = _actor.get_node_or_null("AbilityController") as AbilityController
	_combat = _actor.get_node_or_null("PlayerCombatController") as PlayerCombatController
	_state_runtime = _actor.get_node_or_null("AbilityStateRuntime") as AbilityStateRuntime
	if _occupation != null:
		_occupation.occupation_selected.connect(_on_occupation_selected)
	if _combat != null:
		_combat.attack_hit.connect(_on_basic_hit)


func grant_skill_points(amount: int) -> bool:
	if amount <= 0:
		return false
	_points += amount
	skill_points_changed.emit(_points, _spent)
	return true


func purchase_mastery_node(branch: int, node: int) -> bool:
	if _occupation_id < 0 or branch < 0 or branch >= 3 or node < 0 or node >= 4:
		return false
	var key := "%d:%d" % [branch, node]
	if _unlocked.has(key) or (node > 0 and not _unlocked.has("%d:%d" % [branch, node - 1])):
		return false
	if _points < COSTS[node]:
		return false
	_points -= COSTS[node]
	_spent += COSTS[node]
	_unlocked[key] = true
	mastery_node_unlocked.emit(NODES[_occupation_id][branch][node], branch, node)
	skill_points_changed.emit(_points, _spent)
	return true


func get_mastery_branch_names() -> Array:
	return BRANCHES[_occupation_id].duplicate() if _occupation_id >= 0 else []


func get_mastery_node_names(branch: int) -> Array:
	if _occupation_id < 0 or branch < 0 or branch >= 3:
		return []
	return NODES[_occupation_id][branch].duplicate()


func get_available_skill_points() -> int:
	return _points


func get_spent_skill_points() -> int:
	return _spent


func _on_occupation_selected(definition: OccupationDefinition) -> void:
	if definition == null or not definition.is_valid() or _occupation_id >= 0:
		return
	_occupation_id = definition.occupation_id
	# XP may be earned before the Chapter 2 occupation choice. Preserve
	# pre-selection skill points when the occupation is finally selected.
	_abilities.set_energy(0.0, MAX_ENERGY)
	_abilities.configure_loadout(_make_kit(_occupation_id))
	_abilities.activation_requested.connect(_on_activation)


func _make_kit(id: int) -> Array[AbilityDefinition]:
	var specs: Array[Dictionary] = []
	match id:
		0:
			specs = [
				{"id":"spirit_call","name":"Spirit Call","slot":0,"cooldown":8.0,"cost":20.0,"effect":"single","damage":18.0,"radius":0.0,"range":8.0},
				{"id":"wraith_strike","name":"Wraith Strike","slot":1,"cooldown":10.0,"cost":25.0,"effect":"line","damage":22.0,"radius":1.25,"range":7.0},
				{"id":"guardian_manifest","name":"Guardian Manifest","slot":2,"cooldown":18.0,"cost":30.0,"effect":"guard","damage":8.0,"radius":3.0,"range":3.0},
				{"id":"ancestral_ascendance","name":"Ancestral Ascendance","slot":3,"cooldown":60.0,"cost":100.0,"effect":"area","damage":48.0,"radius":5.0,"range":8.0}]
		1:
			specs = [
				{"id":"shadow_step","name":"Shadow Step","slot":0,"cooldown":7.0,"cost":18.0,"effect":"step","damage":12.0,"radius":1.5,"range":5.0},
				{"id":"marked_prey","name":"Marked Prey","slot":1,"cooldown":12.0,"cost":22.0,"effect":"single","damage":20.0,"radius":0.0,"range":8.0},
				{"id":"twin_execution","name":"Twin Execution","slot":2,"cooldown":14.0,"cost":28.0,"effect":"single","damage":32.0,"radius":0.0,"range":2.5},
				{"id":"thousandfold_eclipse","name":"Thousandfold Eclipse","slot":3,"cooldown":60.0,"cost":100.0,"effect":"area","damage":55.0,"radius":4.5,"range":7.0}]
		2:
			specs = [
				{"id":"shadow_bolt","name":"Shadow Bolt","slot":0,"cooldown":5.0,"cost":15.0,"effect":"single","damage":16.0,"radius":0.0,"range":12.0},
				{"id":"shadow_wall","name":"Shadow Wall","slot":1,"cooldown":16.0,"cost":25.0,"effect":"barrier","damage":0.0,"radius":2.5,"range":0.0},
				{"id":"binding_chains","name":"Binding Chains","slot":2,"cooldown":14.0,"cost":28.0,"effect":"control","damage":10.0,"radius":3.0,"range":8.0},
				{"id":"abyssal_cataclysm","name":"Abyssal Cataclysm","slot":3,"cooldown":60.0,"cost":100.0,"effect":"area","damage":52.0,"radius":5.5,"range":10.0}]
	var result: Array[AbilityDefinition] = []
	for spec in specs:
		var ability := AbilityDefinition.new()
		ability.ability_id = StringName(spec.id)
		ability.display_name = String(spec.name)
		ability.slot = int(spec.slot)
		ability.cooldown_seconds = spec.cooldown
		ability.energy_cost = spec.cost
		ability.effect_kind = StringName(spec.effect)
		ability.damage = spec.damage
		ability.radius = spec.radius
		ability.range_meters = spec.range
		result.append(ability)
	return result


func _on_basic_hit(_target: Node3D, _amount: float) -> void:
	_abilities.add_energy(ENERGY_PER_BASIC_HIT)


func _on_activation(definition: AbilityDefinition, target: Node3D) -> void:
	if target == null and _combat != null:
		target = _combat.current_target
	ability_effect_requested.emit(definition, target)
	var affected := 0
	match String(definition.effect_kind):
		"single":
			if definition.ability_id == &"marked_prey" and _state_runtime != null:
				_state_runtime.apply_marked_prey(target)
			affected = _damage(target, definition)
		"area", "line":
			affected = _damage_group(target, definition, definition.effect_kind == &"line")
		"step":
			affected = _step(target, definition)
		"guard":
			affected = 1 if _state_runtime != null and _state_runtime.activate_guardian_manifest() else 0
		"barrier":
			affected = 1 if _state_runtime != null and _state_runtime.activate_shadow_wall() else 0
		"control":
			affected = _state_runtime.activate_binding_chains(definition, target) if _state_runtime != null else 0
	ability_effect_resolved.emit(definition.ability_id, affected)


func _damage(target: Node3D, definition: AbilityDefinition) -> int:
	if not _valid_enemy(target):
		return 0
	var hp := target.get_node_or_null("HealthComponent") as HealthComponent
	return 1 if hp.apply_damage(DamagePacket.new(definition.damage, DamagePacket.DamageType.SHADOW, _actor)) else 0


func _damage_group(target: Node3D, definition: AbilityDefinition, line_only: bool) -> int:
	var centre: Vector3 = target.global_position if _valid_enemy(target) else _actor.global_position - _actor.global_transform.basis.z * definition.range_meters
	var forward := (centre - _actor.global_position).normalized()
	var count := 0
	for item in get_tree().get_nodes_in_group("enemies"):
		if not item is Node3D or not _valid_enemy(item as Node3D):
			continue
		var enemy := item as Node3D
		var offset := enemy.global_position - _actor.global_position
		var distance := Vector2(offset.x, offset.z).length()
		var inside := distance <= definition.range_meters + definition.radius
		if line_only:
			inside = inside and absf(forward.cross(offset.normalized()).y) <= 0.22 and offset.dot(forward) > 0.0
		else:
			inside = inside and Vector2(enemy.global_position.x - centre.x, enemy.global_position.z - centre.z).length() <= definition.radius
		if inside:
			count += _damage(enemy, definition)
	return count


func _step(target: Node3D, definition: AbilityDefinition) -> int:
	var direction := -_actor.global_transform.basis.z
	if _valid_enemy(target):
		direction = target.global_position - _actor.global_position
	direction.y = 0.0
	if direction.length_squared() < 0.001:
		return 0
	direction = direction.normalized()
	var destination := _actor.global_position + direction * minf(definition.range_meters, 5.0)
	var query := PhysicsRayQueryParameters3D.create(_actor.global_position + Vector3.UP * 0.5, destination + Vector3.UP * 0.5, 1)
	query.exclude = [_actor.get_rid()]
	var hit := _actor.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		destination = hit.position - direction * 0.6
		destination.y = _actor.global_position.y
	var origin := _actor.global_position
	_actor.global_position = destination
	if _state_runtime != null:
		_state_runtime.record_shadow_step(origin, destination)
		if _unlocked.has("2:0"):
			_state_runtime.spawn_shadow_decoy()
	return 1


func _valid_enemy(target: Node3D) -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion() or not target.is_in_group("enemies"):
		return false
	var hp := target.get_node_or_null("HealthComponent") as HealthComponent
	return hp != null and not hp.is_dead


func try_return_shadow_step() -> bool:
	if not _unlocked.has("0:2") or _state_runtime == null:
		return false
	return _state_runtime.try_return_shadow_step()
