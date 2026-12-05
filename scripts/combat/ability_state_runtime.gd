class_name AbilityStateRuntime
extends Node
## Shared ability-state primitives with mastery-aware ward/barrier lifecycle.
signal guardian_manifest_changed(active: bool)
signal shadow_step_window_started(duration: float)
signal shadow_step_window_ended
signal shadow_step_completed(origin: Vector3, destination: Vector3)
const GUARDIAN_DURATION := 3.0
const GUARDIAN_PULSE_DAMAGE := 8.0
const GUARDIAN_RADIUS := 3.0
const SHADOW_WALL_DURATION := 4.0
const SHADOW_WALL_BARRIER_FRACTION := 0.10
const CHAINS_DAMAGE := 10.0
const CHAINS_RADIUS := 3.0
const CHAINS_ROOT_DURATION := 1.0
const MARK_DURATION := 5.0
const STEP_RETURN_WINDOW := 2.0
var _actor: CharacterBody3D
var _health: HealthComponent
var _guardian_remaining := 0.0
var _guardian_pulse_remaining := 0.0
var _guardian_active := false
var _guardian_ward_active := false
var _step_origin := Vector3.ZERO
var _step_destination := Vector3.ZERO
var _step_return_remaining := 0.0

func _ready() -> void:
	_actor = get_parent() as CharacterBody3D
	if _actor != null:
		_health = _actor.get_node_or_null("HealthComponent") as HealthComponent

func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if _guardian_active:
		_guardian_remaining = maxf(_guardian_remaining - delta, 0.0)
		_guardian_pulse_remaining -= delta
		if _guardian_pulse_remaining <= 0.0 and _guardian_remaining > 0.0:
			_guardian_pulse_remaining = 1.0
			_pulse_guardian()
		if _guardian_remaining <= 0.0:
			_guardian_active = false
			if _guardian_ward_active and _health != null:
				_health.clear_barrier()
			_guardian_ward_active = false
			guardian_manifest_changed.emit(false)
	if _step_return_remaining > 0.0:
		_step_return_remaining = maxf(_step_return_remaining - delta, 0.0)
		if _step_return_remaining <= 0.0:
			shadow_step_window_ended.emit()

func activate_guardian_manifest(ward_fraction: float = 0.0, duration_bonus: float = 0.0) -> bool:
	if _actor == null or _health == null or _health.is_dead:
		return false
	_guardian_active = true
	_guardian_remaining = GUARDIAN_DURATION + maxf(duration_bonus, 0.0)
	_guardian_pulse_remaining = 1.0
	_guardian_ward_active = ward_fraction > 0.0
	if _guardian_ward_active:
		_health.set_barrier(_health.max_health * minf(ward_fraction, 0.12), _guardian_remaining)
	guardian_manifest_changed.emit(true)
	return true

func get_guardian_duration_remaining() -> float:
	return _guardian_remaining if _guardian_active else 0.0

func is_guardian_manifest_active() -> bool:
	return _guardian_active and _guardian_remaining > 0.0

func activate_shadow_wall(barrier_fraction: float = SHADOW_WALL_BARRIER_FRACTION, duration: float = SHADOW_WALL_DURATION) -> bool:
	if _actor == null or _health == null or _health.is_dead:
		return false
	return _health.set_barrier(_health.max_health * clampf(barrier_fraction, 0.0, MasteryCombatRules.SHADOW_WALL_MASTERY_BARRIER_CAP), duration)

func activate_binding_chains(definition: AbilityDefinition, target: Node3D = null, control_duration_bonus: float = 0.0, slow_fraction: float = 0.0, slow_duration: float = 0.0, pull_distance: float = 0.0, damage_reduction: float = 0.0, debuff_duration: float = 0.0) -> int:
	if _actor == null or definition == null:
		return 0
	var centre := _actor.global_position
	if is_instance_valid(target) and not target.is_queued_for_deletion():
		centre = target.global_position
	var radius := definition.radius if definition.radius > 0.0 else CHAINS_RADIUS
	var damage := definition.damage if definition.damage > 0.0 else CHAINS_DAMAGE
	var affected := 0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node3D or not is_instance_valid(candidate):
			continue
		var enemy := candidate as Node3D
		var offset := enemy.global_position - centre
		if Vector2(offset.x, offset.z).length() > radius:
			continue
		var hp := enemy.get_node_or_null("HealthComponent") as HealthComponent
		if hp == null or hp.is_dead:
			continue
		if hp.apply_damage(DamagePacket.new(damage, DamagePacket.DamageType.SHADOW, _actor)):
			affected += 1
		if enemy is EnemyController:
			var controller := enemy as EnemyController
			controller.apply_root(CHAINS_ROOT_DURATION + maxf(control_duration_bonus, 0.0))
			if slow_fraction > 0.0 and slow_duration > 0.0:
				controller.apply_slow(1.0 - slow_fraction, slow_duration + maxf(control_duration_bonus, 0.0))
			if pull_distance > 0.0:
				controller.apply_pull_toward(centre, pull_distance)
			if damage_reduction > 0.0 and debuff_duration > 0.0:
				var adjusted_fraction := damage_reduction * (0.5 if controller.is_boss else 1.0)
				var adjusted_duration := debuff_duration * (0.5 if controller.is_boss else 1.0)
				controller.apply_outgoing_damage_reduction(_actor, &"abyssal_null_zone", adjusted_fraction, adjusted_duration)
	return affected

func apply_marked_prey(target: Node3D) -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion() or not target.is_in_group("enemies"):
		return false
	if target is EnemyController:
		(target as EnemyController).apply_mark(MARK_DURATION)
		return true
	return false

func record_shadow_step(origin: Vector3, destination: Vector3) -> void:
	_step_origin = origin
	_step_destination = destination
	_step_return_remaining = STEP_RETURN_WINDOW
	shadow_step_window_started.emit(_step_return_remaining)
	shadow_step_completed.emit(origin, destination)

func get_shadow_step_return_time() -> float:
	return _step_return_remaining

func try_return_shadow_step() -> bool:
	if _actor == null or _step_return_remaining <= 0.0:
		return false
	var displacement := _step_origin - _actor.global_position
	displacement.y = 0.0
	if displacement.length_squared() < 0.0001:
		_step_return_remaining = 0.0
		shadow_step_window_ended.emit()
		return true
	var direction := displacement.normalized()
	var distance := minf(displacement.length(), _step_destination.distance_to(_step_origin))
	var destination := _actor.global_position + direction * distance
	var query := PhysicsRayQueryParameters3D.create(_actor.global_position + Vector3.UP * 0.5, destination + Vector3.UP * 0.5, 1)
	query.exclude = [_actor.get_rid()]
	var hit := _actor.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		destination = hit.position - direction * 0.6
		destination.y = _actor.global_position.y
	_actor.global_position = destination
	_step_return_remaining = 0.0
	shadow_step_window_ended.emit()
	return true

func spawn_shadow_decoy() -> ShadowDecoy:
	if _actor == null or _health == null or _health.is_dead:
		return null
	var decoy := ShadowDecoy.new()
	decoy.max_health = _health.max_health * 0.15
	decoy.lifetime_seconds = 1.5
	_actor.get_parent().add_child(decoy)
	decoy.global_position = _step_origin
	return decoy

func get_total_critical_chance(base_chance: float, equipment_chance: float, mastery_bonus: float) -> float:
	return MasteryCombatRules.get_total_critical_chance(base_chance, equipment_chance, mastery_bonus)

func calculate_critical_damage(base_damage: float, chance: float, multiplier: float, roll: float) -> float:
	if not is_finite(base_damage) or base_damage <= 0.0:
		return 0.0
	return base_damage * maxf(multiplier, 1.0) if roll >= 0.0 and roll < clampf(chance, 0.0, 0.50) else base_damage

func pulse_nearby_damage(amount: float, radius: float, damage_type: DamagePacket.DamageType) -> int:
	if _actor == null or not is_finite(amount) or amount <= 0.0 or not is_finite(radius) or radius <= 0.0:
		return 0
	var hit_count := 0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node3D or not is_instance_valid(candidate):
			continue
		var enemy := candidate as Node3D
		var distance := Vector2(enemy.global_position.x - _actor.global_position.x, enemy.global_position.z - _actor.global_position.z).length()
		if distance > radius:
			continue
		var hp := enemy.get_node_or_null("HealthComponent") as HealthComponent
		if hp != null and not hp.is_dead and hp.apply_damage(DamagePacket.new(amount, damage_type, _actor)):
			hit_count += 1
	return hit_count

func _pulse_guardian() -> void:
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node3D or not is_instance_valid(candidate):
			continue
		var enemy := candidate as Node3D
		var distance := Vector2(enemy.global_position.x - _actor.global_position.x, enemy.global_position.z - _actor.global_position.z).length()
		if distance > GUARDIAN_RADIUS:
			continue
		var hp := enemy.get_node_or_null("HealthComponent") as HealthComponent
		if hp != null and not hp.is_dead:
			hp.apply_damage(DamagePacket.new(GUARDIAN_PULSE_DAMAGE, DamagePacket.DamageType.SPIRIT, _actor))
