class_name PlayerCombatController
extends Node
## Nearest-valid-target acquisition and automatic greybox close-range basic attacks.

signal target_changed(target: Node3D)
signal attack_started(target: Node3D)
signal attack_hit(target: Node3D, amount: float)
signal attack_missed(target: Node3D)

@export_range(1.0, 30.0, 0.25) var acquisition_radius: float = 8.0
@export_range(0.5, 5.0, 0.1) var attack_range: float = 2.0
@export_range(0.1, 5.0, 0.05) var attack_cooldown: float = 0.8
@export_range(0.1, 100.0, 0.5) var attack_damage: float = 10.0

var current_target: Node3D
var cooldown_remaining: float = 0.0
var _actor: CharacterBody3D
var _health: HealthComponent
var _dodge: DodgeController
var _occupation_runtime: OccupationAbilityRuntime


func _ready() -> void:
	_actor = get_parent() as CharacterBody3D
	_health = _actor.get_node_or_null("HealthComponent") as HealthComponent
	_dodge = _actor.get_node_or_null("DodgeController") as DodgeController
	_occupation_runtime = _actor.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
	if _health != null:
		_health.died.connect(_on_actor_died)


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	if _actor == null or _health == null or _health.is_dead:
		_set_target(null)
		return
	if _dodge != null and _dodge.is_dodging():
		return

	if not _is_valid_target(current_target):
		_set_target(_acquire_target())

	if current_target == null:
		return

	var move_input: Vector2 = Vector2.ZERO
	var player_controller := _actor as PlayerController
	var adapter: PlayerInputAdapter = player_controller.get_input_adapter() if player_controller != null else null
	if adapter != null:
		move_input = adapter.get_move_vector()
	if move_input.length_squared() < 0.001:
		_actor.call("face_toward", current_target.global_position - _actor.global_position)

	if cooldown_remaining <= 0.0 and _distance_to(current_target) <= attack_range:
		_execute_basic_attack()


func _acquire_target() -> Node3D:
	var candidates: Array[Node] = get_tree().get_nodes_in_group("enemies")
	var best: Node3D = null
	var best_distance: float = acquisition_radius
	for candidate in candidates:
		if not candidate is Node3D or not _is_valid_target(candidate as Node3D):
			continue
		var enemy := candidate as Node3D
		var distance: float = _distance_to(enemy)
		if distance > acquisition_radius:
			continue
		if distance < best_distance - 0.0001 or (is_equal_approx(distance, best_distance) and (best == null or enemy.name < best.name)):
			if _has_line_of_sight(enemy):
				best = enemy
				best_distance = distance
	return best


func _is_valid_target(target: Node3D) -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		return false
	if not target.is_in_group("enemies") or not target.is_inside_tree():
		return false
	var health := target.get_node_or_null("HealthComponent") as HealthComponent
	return health != null and not health.is_dead and _distance_to(target) <= acquisition_radius and _has_line_of_sight(target)


func _has_line_of_sight(target: Node3D) -> bool:
	var origin: Vector3 = _actor.global_position + Vector3.UP * 1.0
	var destination: Vector3 = target.global_position + Vector3.UP * 0.8
	var query := PhysicsRayQueryParameters3D.create(origin, destination, 1)
	var exclusions: Array[RID] = [_actor.get_rid()]
	if target is CollisionObject3D:
		exclusions.append((target as CollisionObject3D).get_rid())
	query.exclude = exclusions
	var hit: Dictionary = _actor.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty()


func _distance_to(target: Node3D) -> float:
	return Vector2(target.global_position.x - _actor.global_position.x, target.global_position.z - _actor.global_position.z).length()


func _execute_basic_attack() -> void:
	var target: Node3D = current_target
	cooldown_remaining = attack_cooldown
	attack_started.emit(target)
	var health := target.get_node_or_null("HealthComponent") as HealthComponent
	if health == null or health.is_dead or _distance_to(target) > attack_range or not _has_line_of_sight(target):
		attack_missed.emit(target)
		return
	var damage_amount := attack_damage
	if _occupation_runtime != null:
		damage_amount *= _occupation_runtime.get_basic_attack_damage_multiplier(target)
	var state_runtime := _actor.get_node_or_null("AbilityStateRuntime") as AbilityStateRuntime
	if state_runtime != null:
		var mastery_crit := _occupation_runtime.get_critical_chance_bonus(target) if _occupation_runtime != null else 0.0
		var chance := state_runtime.get_total_critical_chance(0.0, 0.0, mastery_crit)
		damage_amount = state_runtime.calculate_critical_damage(damage_amount, chance, 1.5, randf())
	var packet := DamagePacket.new(damage_amount, DamagePacket.DamageType.PHYSICAL, _actor)
	if health.apply_damage(packet):
		if _occupation_runtime != null:
			_occupation_runtime.on_basic_attack_hit(target)
		attack_hit.emit(target, damage_amount)
	else:
		attack_missed.emit(target)


func _set_target(next_target: Node3D) -> void:
	if current_target == next_target:
		return
	current_target = next_target
	target_changed.emit(current_target)


func _on_actor_died(_source: Node) -> void:
	_set_target(null)
	set_physics_process(false)
