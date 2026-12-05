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
var _health: HealthComponent
var _soul_link_cooldown := 0.0
var _resonant_bond_remaining := 0.0
var _resonant_bond_ready := false
var _resonance_basic_hits := 0
var _resonance_pulse_cooldown := 0.0
var _veil_counter_remaining := 0.0
var _veil_counter_cooldown := 0.0
var _barrier_spear_cooldown := 0.0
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
	_health = _actor.get_node_or_null("HealthComponent") as HealthComponent
	if _occupation != null:
		_occupation.occupation_selected.connect(_on_occupation_selected)
	if _combat != null:
		_combat.attack_hit.connect(_on_basic_hit)
	if _state_runtime != null:
		_state_runtime.guardian_manifest_changed.connect(_on_guardian_manifest_changed)
	if _health != null:
		_health.barrier_absorbed.connect(_on_barrier_absorbed)


func _process(delta: float) -> void:
	_soul_link_cooldown = maxf(_soul_link_cooldown - delta, 0.0)
	_resonant_bond_remaining = maxf(_resonant_bond_remaining - delta, 0.0)
	if _resonant_bond_remaining <= 0.0:
		_resonant_bond_ready = false
	_resonance_pulse_cooldown = maxf(_resonance_pulse_cooldown - delta, 0.0)
	_veil_counter_remaining = maxf(_veil_counter_remaining - delta, 0.0)
	_veil_counter_cooldown = maxf(_veil_counter_cooldown - delta, 0.0)
	_barrier_spear_cooldown = maxf(_barrier_spear_cooldown - delta, 0.0)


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
	_refresh_resource_modifiers()
	if _state_runtime != null and _state_runtime.is_guardian_manifest_active():
		_on_guardian_manifest_changed(true)
	skill_points_changed.emit(_points, _spent)
	return true


func is_mastery_unlocked(branch: int, node: int) -> bool:
	return _unlocked.has("%d:%d" % [branch, node])

func _refresh_resource_modifiers() -> void:
	if _abilities != null:
		var reduction := 0.10 if _occupation_id == 0 and is_mastery_unlocked(2, 0) else 0.0
		_abilities.set_resource_efficiencies(0.0, 0.0, 0.0, reduction)

func _on_guardian_manifest_changed(active: bool) -> void:
	if _health == null or _occupation_id != 0:
		return
	_health.set_damage_reduction(&"mastery_shared_resolve", 0.08 if active and is_mastery_unlocked(0, 1) else 0.0)
	_health.set_damage_reduction(&"mastery_soul_intercept", 0.10 if active and is_mastery_unlocked(2, 1) else 0.0)

func _on_barrier_absorbed(amount: float, source: Node, is_periodic: bool) -> void:
	if is_periodic or _occupation_id != 2 or not is_mastery_unlocked(1, 2) or amount <= 0.0 or _barrier_spear_cooldown > 0.0:
		return
	if not source is EnemyController or not is_instance_valid(source):
		return
	var enemy := source as EnemyController
	var hp := enemy.get_node_or_null("HealthComponent") as HealthComponent
	if hp == null or hp.is_dead:
		return
	hp.apply_damage(DamagePacket.new(10.0, DamagePacket.DamageType.SHADOW, _actor))
	_barrier_spear_cooldown = 1.0


func get_ability_damage_multiplier(ability_id: StringName, target: Node3D) -> float:
	if _occupation_id != 1:
		return 1.0
	var bonus := 0.0
	if is_mastery_unlocked(1, 0) and _is_marked_target(target):
		bonus += 0.08
	if ability_id == &"twin_execution" and _is_marked_target(target):
		if is_mastery_unlocked(1, 1):
			bonus += 0.15
		if is_mastery_unlocked(1, 3):
			var target_health := target.get_node_or_null("HealthComponent") as HealthComponent
			if target_health != null and target_health.current_health / target_health.max_health <= 0.25:
				bonus += 0.20
	var contributions: Array[float] = [bonus]
	return 1.0 + MasteryCombatRules.get_ability_mastery_damage_bonus(contributions)


func get_basic_attack_damage_multiplier(target: Node3D) -> float:
	var bonus := 0.0
	if _occupation_id == 1 and is_mastery_unlocked(1, 0) and _is_marked_target(target):
		bonus += 0.08
	if _occupation_id == 1 and is_mastery_unlocked(2, 1) and _veil_counter_remaining > 0.0:
		bonus += 0.20
	var contributions: Array[float] = [bonus]
	return 1.0 + MasteryCombatRules.get_ability_mastery_damage_bonus(contributions)


func on_basic_attack_hit(_target: Node3D) -> void:
	if _occupation_id == 1 and is_mastery_unlocked(2, 1) and _veil_counter_remaining > 0.0:
		_veil_counter_remaining = 0.0
		_abilities.add_energy(5.0)


func _is_marked_target(target: Node3D) -> bool:
	return is_instance_valid(target) and target is EnemyController and (target as EnemyController).is_marked


func get_critical_chance_bonus(target: Node3D) -> float:
	if _occupation_id == 1 and is_mastery_unlocked(1, 2) and _is_marked_target(target):
		return 0.10
	return 0.0


func grant_dodge_counter() -> void:
	if _occupation_id != 1 or not is_mastery_unlocked(2, 1) or _veil_counter_cooldown > 0.0:
		return
	_veil_counter_remaining = 3.0
	_veil_counter_cooldown = 4.0


func get_incoming_damage_reduction(attacker: Node3D) -> float:
	if _occupation_id != 1 or not is_mastery_unlocked(2, 2) or not is_instance_valid(attacker):
		return 0.0
	for candidate in get_tree().get_nodes_in_group("decoys"):
		if not candidate is Node3D or not is_instance_valid(candidate):
			continue
		var decoy := candidate as Node3D
		var distance := Vector2(attacker.global_position.x - decoy.global_position.x, attacker.global_position.z - decoy.global_position.z).length()
		if distance <= 3.0:
			return 0.05 if attacker is EnemyController and (attacker as EnemyController).is_boss else 0.10
	return 0.0


func get_mastery_branch_names() -> Array:
	return BRANCHES[_occupation_id].duplicate() if _occupation_id >= 0 else []


func get_mastery_node_names(branch: int) -> Array:
	if _occupation_id < 0 or branch < 0 or branch >= 3:
		return []
	return NODES[_occupation_id][branch].duplicate()


func export_campaign_state() -> Dictionary:
	var nodes: Array[String] = []
	for key in _unlocked:
		nodes.append(String(key))
	nodes.sort()
	return {"occupation_id": _occupation_id, "available_points": _points, "spent_points": _spent, "unlocked_nodes": nodes}

func validate_campaign_state(data: Dictionary) -> bool:
	if not data.has("occupation_id") or not data.has("available_points") or not data.has("spent_points") or not data.has("unlocked_nodes") or not data["unlocked_nodes"] is Array:
		return false
	var saved_occupation := int(data["occupation_id"])
	if _occupation_id >= 0 and saved_occupation != _occupation_id:
		return false
	if saved_occupation < -1 or saved_occupation > 2:
		return false
	var available := int(data["available_points"])
	var spent := int(data["spent_points"])
	if available < 0 or spent < 0:
		return false
	var seen: Dictionary = {}
	var expected_spent := 0
	for raw_key in data["unlocked_nodes"]:
		var key := String(raw_key)
		if seen.has(key):
			return false
		seen[key] = true
		var parts := key.split(":")
		if parts.size() != 2:
			return false
		var branch := int(parts[0])
		var node := int(parts[1])
		if branch < 0 or branch >= 3 or node < 0 or node >= 4:
			return false
		if node > 0 and not seen.has("%d:%d" % [branch, node - 1]):
			return false
		expected_spent += COSTS[node]
	return expected_spent == spent and (saved_occupation >= 0 or seen.is_empty())

func restore_campaign_state(data: Dictionary) -> bool:
	if not validate_campaign_state(data):
		return false
	_points = int(data["available_points"])
	_spent = int(data["spent_points"])
	_unlocked.clear()
	for raw_key in data["unlocked_nodes"]:
		_unlocked[String(raw_key)] = true
	_refresh_resource_modifiers()
	if _state_runtime != null and _state_runtime.is_guardian_manifest_active():
		_on_guardian_manifest_changed(true)
	skill_points_changed.emit(_points, _spent)
	return true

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
	_refresh_resource_modifiers()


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
	if _occupation_id == 0 and _state_runtime != null and _state_runtime.is_guardian_manifest_active() and is_mastery_unlocked(2, 2):
		_resonance_basic_hits += 1
		if _resonance_basic_hits >= 3:
			_resonance_basic_hits = 0
			if _resonance_pulse_cooldown <= 0.0:
				_state_runtime.pulse_nearby_damage(12.0, 3.0, DamagePacket.DamageType.SHADOW)
				_resonance_pulse_cooldown = 3.0


func _on_activation(definition: AbilityDefinition, target: Node3D) -> void:
	if target == null and _combat != null:
		target = _combat.current_target
	var effective := _make_effective_definition(definition, target)
	if is_instance_valid(target) and _distance_from_actor(target) > effective.range_meters:
		target = null
	if target == null and effective.range_meters > 0.0 and String(effective.effect_kind) in ["single", "line", "area", "step"]:
		target = _acquire_ability_target(effective.range_meters)
	ability_effect_requested.emit(effective, target)
	var affected := 0
	match String(effective.effect_kind):
		"single":
			if effective.ability_id == &"marked_prey" and _state_runtime != null:
				_state_runtime.apply_marked_prey(target)
			affected = _damage(target, effective)
			if _occupation_id == 2 and effective.ability_id == &"shadow_bolt" and _valid_enemy(target):
				if is_mastery_unlocked(0, 1):
					affected += _apply_umbral_lance(target, effective.damage * 0.65, effective.range_meters)
				if is_mastery_unlocked(0, 2):
					affected += _apply_void_burst(target, effective.damage * 0.40, 1.5)
		"area", "line":
			affected = _damage_group(target, effective, effective.effect_kind == &"line")
		"step":
			affected = _step(target, effective)
		"guard":
			affected = 1 if _state_runtime != null and _state_runtime.activate_guardian_manifest(0.12 if is_mastery_unlocked(0, 3) else 0.0, 1.0 if is_mastery_unlocked(1, 2) else 0.0) else 0
		"barrier":
			var barrier_fraction := 0.10
			var barrier_duration := 4.0
			if _occupation_id == 2 and is_mastery_unlocked(1, 0):
				barrier_fraction = 0.15
				barrier_duration = 5.0
			if _occupation_id == 2 and is_mastery_unlocked(1, 3):
				barrier_fraction = 0.20
				barrier_duration = 6.0
			affected = 1 if _state_runtime != null and _state_runtime.activate_shadow_wall(barrier_fraction, barrier_duration) else 0
		"control":
			var radius_bonus := 0.0
			if _occupation_id == 2 and is_mastery_unlocked(1, 1):
				radius_bonus += 0.75
			if _occupation_id == 2 and is_mastery_unlocked(2, 3):
				radius_bonus += 0.50
			effective.radius += radius_bonus
			var duration_bonus := 1.0 if _occupation_id == 2 and is_mastery_unlocked(2, 3) else 0.0
			var slow_fraction := 0.15 if _occupation_id == 2 and is_mastery_unlocked(2, 0) else 0.0
			var slow_duration := 2.0 if slow_fraction > 0.0 else 0.0
			var pull_distance := 1.5 if _occupation_id == 2 and is_mastery_unlocked(2, 1) else 0.0
			var damage_reduction := 0.10 if _occupation_id == 2 and is_mastery_unlocked(2, 2) else 0.0
			var debuff_duration := 2.0 if damage_reduction > 0.0 else 0.0
			affected = _state_runtime.activate_binding_chains(effective, target, duration_bonus, slow_fraction, slow_duration, pull_distance, damage_reduction, debuff_duration) if _state_runtime != null else 0
	if _occupation_id == 0 and effective.ability_id == &"spirit_call" and affected > 0:
		if is_mastery_unlocked(0, 0) and _soul_link_cooldown <= 0.0 and _health != null:
			_health.heal(_health.max_health * 0.02)
			_soul_link_cooldown = 8.0
		if is_mastery_unlocked(0, 2):
			_resonant_bond_remaining = 4.0
			_resonant_bond_ready = true
	if _occupation_id == 0 and effective.ability_id == &"ancestral_ascendance" and affected > 0 and is_mastery_unlocked(2, 3):
		_abilities.add_energy(minf(float(affected) * 3.0, 12.0))
	ability_effect_resolved.emit(effective.ability_id, affected)


func _make_effective_definition(definition: AbilityDefinition, target: Node3D = null) -> AbilityDefinition:
	var effective := definition.duplicate() as AbilityDefinition
	if effective == null:
		return definition
	var bonus := 0.0
	if _occupation_id == 0:
		match effective.ability_id:
			&"spirit_call":
				if is_mastery_unlocked(1, 0):
					bonus += 0.15
					effective.range_meters += 1.0
			&"wraith_strike":
				if is_mastery_unlocked(1, 1):
					bonus += 0.10
					effective.radius *= 1.20
				if _resonant_bond_ready and _resonant_bond_remaining > 0.0:
					bonus += 0.15
					_resonant_bond_ready = false
					_resonant_bond_remaining = 0.0
			&"ancestral_ascendance":
				if is_mastery_unlocked(1, 3):
					bonus += 0.12
					effective.radius += 0.5
				if is_mastery_unlocked(2, 3):
					bonus += 0.15
	if _occupation_id == 2:
		match effective.ability_id:
			&"shadow_bolt":
				if is_mastery_unlocked(0, 0):
					bonus += 0.15
					effective.range_meters += 2.0
			&"abyssal_cataclysm":
				if is_mastery_unlocked(0, 3):
					bonus += 0.12
					effective.radius += 0.75
	if _occupation_id == 1:
		if is_mastery_unlocked(1, 0) and _is_marked_target(target):
			bonus += 0.08
		match effective.ability_id:
			&"shadow_step":
				if is_mastery_unlocked(0, 0):
					effective.range_meters += 1.0
			&"twin_execution":
				if is_mastery_unlocked(1, 1) and _is_marked_target(target):
					bonus += 0.15
				if is_mastery_unlocked(1, 3) and _is_marked_target(target):
					var target_health := target.get_node_or_null("HealthComponent") as HealthComponent
					if target_health != null and target_health.current_health / target_health.max_health <= 0.25:
						bonus += 0.20
	var mastery_bonuses: Array[float] = [bonus]
	effective.damage *= 1.0 + MasteryCombatRules.get_ability_mastery_damage_bonus(mastery_bonuses)
	return effective


func _damage(target: Node3D, definition: AbilityDefinition) -> int:
	if not _valid_enemy(target) or _distance_from_actor(target) > definition.range_meters:
		return 0
	var hp := target.get_node_or_null("HealthComponent") as HealthComponent
	var damage_amount := definition.damage * get_ability_damage_multiplier(definition.ability_id, target)
	return 1 if hp.apply_damage(DamagePacket.new(damage_amount, DamagePacket.DamageType.SHADOW, _actor)) else 0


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
			var hit_count := _damage(enemy, definition)
			count += hit_count
			if hit_count > 0 and _occupation_id == 1 and definition.ability_id == &"thousandfold_eclipse" and is_mastery_unlocked(2, 3) and enemy is EnemyController:
				var controller := enemy as EnemyController
				controller.apply_outgoing_damage_reduction(_actor, &"mastery_nightfall", 0.15 if not controller.is_boss else 0.075, 3.0 if not controller.is_boss else 1.5)
	return count


func _apply_umbral_lance(primary: Node3D, damage: float, maximum_range: float) -> int:
	if not _valid_enemy(primary) or damage <= 0.0:
		return 0
	var forward := primary.global_position - _actor.global_position
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		return 0
	forward = forward.normalized()
	var primary_distance := Vector2(primary.global_position.x - _actor.global_position.x, primary.global_position.z - _actor.global_position.z).length()
	var best: Node3D
	var best_distance := INF
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node3D or candidate == primary or not _valid_enemy(candidate as Node3D):
			continue
		var enemy := candidate as Node3D
		var offset := enemy.global_position - _actor.global_position
		offset.y = 0.0
		var distance := Vector2(offset.x, offset.z).length()
		if distance <= primary_distance or distance > maximum_range or offset.normalized().dot(forward) < 0.90:
			continue
		if distance < best_distance:
			best = enemy
			best_distance = distance
	if best == null:
		return 0
	var hp := best.get_node_or_null("HealthComponent") as HealthComponent
	return 1 if hp != null and hp.apply_damage(DamagePacket.new(damage, DamagePacket.DamageType.SHADOW, _actor)) else 0


func _apply_void_burst(primary: Node3D, damage: float, radius: float) -> int:
	if not _valid_enemy(primary) or damage <= 0.0:
		return 0
	var count := 0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node3D or candidate == primary or not _valid_enemy(candidate as Node3D):
			continue
		var enemy := candidate as Node3D
		var distance := Vector2(enemy.global_position.x - primary.global_position.x, enemy.global_position.z - primary.global_position.z).length()
		if distance > radius:
			continue
		var hp := enemy.get_node_or_null("HealthComponent") as HealthComponent
		if hp != null and hp.apply_damage(DamagePacket.new(damage, DamagePacket.DamageType.SHADOW, _actor)):
			count += 1
	return count


func _step(target: Node3D, definition: AbilityDefinition) -> int:
	var direction := -_actor.global_transform.basis.z
	if _valid_enemy(target):
		direction = target.global_position - _actor.global_position
	direction.y = 0.0
	if direction.length_squared() < 0.001:
		return 0
	direction = direction.normalized()
	var maximum_step_distance := 5.0
	if _occupation_id == 1 and is_mastery_unlocked(0, 0):
		maximum_step_distance = 6.0
	var destination := _actor.global_position + direction * minf(definition.range_meters, maximum_step_distance)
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
		if _occupation_id == 1 and is_mastery_unlocked(2, 0):
			_state_runtime.spawn_shadow_decoy()
	if _occupation_id == 1 and is_mastery_unlocked(2, 1) and _actor is PlayerController:
		(_actor as PlayerController).apply_temporary_move_speed_multiplier(1.15, 2.0)
	if _occupation_id == 1 and is_mastery_unlocked(0, 3) and _health != null:
		_health.set_damage_reduction(&"mastery_unseen_passage", 0.15, 1.5)
	return 1


func _acquire_ability_target(maximum_range: float) -> Node3D:
	var best: Node3D
	var best_distance := maximum_range
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node3D or not _valid_enemy(candidate as Node3D):
			continue
		var enemy := candidate as Node3D
		var distance := _distance_from_actor(enemy)
		if distance <= best_distance:
			best = enemy
			best_distance = distance
	return best


func _distance_from_actor(target: Node3D) -> float:
	if not is_instance_valid(target) or _actor == null:
		return INF
	return Vector2(target.global_position.x - _actor.global_position.x, target.global_position.z - _actor.global_position.z).length()


func _valid_enemy(target: Node3D) -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion() or not target.is_in_group("enemies"):
		return false
	var hp := target.get_node_or_null("HealthComponent") as HealthComponent
	return hp != null and not hp.is_dead


func try_return_shadow_step() -> bool:
	if not _unlocked.has("0:2") or _state_runtime == null:
		return false
	return _state_runtime.try_return_shadow_step()
