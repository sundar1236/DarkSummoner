class_name EnemyController
extends CharacterBody3D
## Reusable melee enemy with decoy prioritisation and timed control/mark state hooks.
signal state_changed(previous_state: int, new_state: int)
signal attack_telegraphed(target: Node3D)
signal attack_resolved(hit: bool)
signal enemy_died
signal defeat_event_committed(event_id: StringName, objective_type: int, target_id: StringName)
enum State { IDLE, CHASE, TELEGRAPH, ATTACK, RECOVERY, DEAD }
enum AttackStyle { MELEE, LUNGE }
@export_range(1.0, 20.0, 0.1) var detection_radius: float = 9.0
@export_range(0.5, 4.0, 0.1) var attack_range: float = 1.8
@export_range(0.5, 5.0, 0.1) var chase_speed: float = 3.2
@export_range(0.1, 3.0, 0.05) var telegraph_duration: float = 0.75
@export_range(0.1, 2.0, 0.05) var recovery_duration: float = 0.8
@export_range(0.1, 100.0, 0.5) var attack_damage: float = 10.0
@export var attack_style: AttackStyle = AttackStyle.MELEE
@export_range(2.0, 8.0, 0.1) var lunge_trigger_range: float = 4.8
@export_range(1.0, 20.0, 0.1) var lunge_speed: float = 8.0
@export_range(0.1, 1.0, 0.01) var lunge_duration: float = 0.32
@export var is_boss: bool = false
@export var defeat_event_id: StringName = &""
@export var defeat_target_id: StringName = &""
var state: State = State.IDLE
var target: Node3D
var is_marked := false
var _health: HealthComponent
var _timer := 0.0
var _attack_consumed := false
var _defeat_event_emitted := false
var _attack_direction := Vector3.ZERO
var _root_remaining := 0.0
var _slow_remaining := 0.0
var _slow_multiplier := 1.0
var _mark_remaining := 0.0
var _outgoing_reduction_by_target: Dictionary = {}
@onready var _telegraph: MeshInstance3D = get_node_or_null("Telegraph") as MeshInstance3D
@onready var _lunge_telegraph: MeshInstance3D = get_node_or_null("LungePath") as MeshInstance3D
func _ready() -> void:
	add_to_group("enemies")
	_health = get_node_or_null("HealthComponent") as HealthComponent
	if _health != null:
		_health.died.connect(_on_died)
	if _telegraph != null:
		_telegraph.visible = false
	if _lunge_telegraph != null:
		_lunge_telegraph.visible = false
func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	_tick_effects(delta)
	if target != null and not _is_valid_target(target):
		target = null
	var preferred := _find_target()
	if preferred != null and (target == null or (preferred.is_in_group("decoys") and not target.is_in_group("decoys"))):
		target = preferred
	elif target == null:
		target = preferred
	if target == null:
		_transition(State.IDLE)
		velocity.x = move_toward(velocity.x, 0.0, chase_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, chase_speed * delta)
		move_and_slide()
		return
	var distance := _distance_to_target()
	if distance > detection_radius and state != State.TELEGRAPH and state != State.ATTACK and state != State.RECOVERY:
		target = null
		_transition(State.IDLE)
		return
	match state:
		State.IDLE, State.CHASE:
			var trigger_range := lunge_trigger_range if attack_style == AttackStyle.LUNGE else attack_range
			if distance <= trigger_range:
				_begin_telegraph()
			else:
				_transition(State.CHASE)
				_face_target()
				if _root_remaining > 0.0:
					velocity.x = 0.0
					velocity.z = 0.0
				else:
					var direction := target.global_position - global_position
					direction.y = 0.0
					velocity.x = direction.normalized().x * chase_speed * _slow_multiplier
					velocity.z = direction.normalized().z * chase_speed * _slow_multiplier
				velocity.y -= 24.0 * delta
				move_and_slide()
		State.TELEGRAPH:
			_face_target()
			velocity.x = 0.0
			velocity.z = 0.0
			_timer -= delta
			if _timer <= 0.0:
				_transition(State.ATTACK)
				if attack_style == AttackStyle.LUNGE:
					_attack_direction = target.global_position - global_position if is_instance_valid(target) else -global_transform.basis.z
					_attack_direction.y = 0.0
					_attack_direction = _attack_direction.normalized()
					_timer = lunge_duration
				else:
					_resolve_attack_once()
					_timer = 0.12
		State.ATTACK:
			if attack_style == AttackStyle.LUNGE:
				velocity.x = _attack_direction.x * lunge_speed
				velocity.z = _attack_direction.z * lunge_speed
				velocity.y -= 24.0 * delta
				move_and_slide()
				_timer -= delta
				if _timer <= 0.0:
					velocity.x = 0.0
					velocity.z = 0.0
					_resolve_attack_once()
					_transition(State.RECOVERY)
					_timer = recovery_duration
			else:
				_timer -= delta
				if _timer <= 0.0:
					_transition(State.RECOVERY)
					_timer = recovery_duration
		State.RECOVERY:
			_timer -= delta
			if _timer <= 0.0:
				_transition(State.CHASE)
func apply_root(duration: float) -> void:
	if not is_finite(duration) or duration <= 0.0 or state == State.DEAD:
		return
	_root_remaining = maxf(_root_remaining, duration * (0.5 if is_boss else 1.0))
func apply_slow(multiplier: float, duration: float) -> void:
	if not is_finite(multiplier) or not is_finite(duration) or duration <= 0.0 or state == State.DEAD:
		return
	var adjusted := clampf(multiplier, 0.05, 1.0)
	if is_boss:
		adjusted = lerpf(1.0, adjusted, 0.5)
	_slow_multiplier = minf(_slow_multiplier, adjusted)
	_slow_remaining = maxf(_slow_remaining, duration * (0.5 if is_boss else 1.0))
func apply_pull_toward(point: Vector3, maximum_distance: float) -> float:
	if state == State.DEAD or not is_finite(maximum_distance) or maximum_distance <= 0.0:
		return 0.0
	var direction := point - global_position
	direction.y = 0.0
	if direction.length_squared() < 0.0001:
		return 0.0
	var allowed := minf(direction.length(), minf(maximum_distance, 0.5 if is_boss else maximum_distance))
	direction = direction.normalized()
	var destination := global_position + direction * allowed
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, destination + Vector3.UP * 0.5, 1)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		destination = hit.position - direction * 0.5
		destination.y = global_position.y
	var moved := Vector2(destination.x - global_position.x, destination.z - global_position.z).length()
	global_position = destination
	return moved
## Adds a timed outgoing-damage debuff for one target. Reapplication refreshes
## the stronger remaining contribution; different sources add up to 35%.
func apply_outgoing_damage_reduction(target_actor: Node3D, source_id: StringName, fraction: float, duration: float) -> void:
	if not is_instance_valid(target_actor) or source_id == &"" or not is_finite(fraction) or not is_finite(duration) or fraction <= 0.0 or duration <= 0.0 or state == State.DEAD:
		return
	var target_id := target_actor.get_instance_id()
	var contributions: Dictionary = _outgoing_reduction_by_target.get(target_id, {})
	var previous: Dictionary = contributions.get(source_id, {})
	var previous_fraction := float(previous.get("fraction", 0.0))
	var previous_remaining := float(previous.get("remaining", 0.0))
	contributions[source_id] = {"fraction": maxf(previous_fraction, clampf(fraction, 0.0, 1.0)), "remaining": maxf(previous_remaining, duration)}
	_outgoing_reduction_by_target[target_id] = contributions


func get_outgoing_damage_reduction(target_actor: Node3D) -> float:
	if not is_instance_valid(target_actor):
		return 0.0
	var contributions: Dictionary = _outgoing_reduction_by_target.get(target_actor.get_instance_id(), {})
	var total := 0.0
	for entry in contributions.values():
		total += maxf(float(entry.get("fraction", 0.0)), 0.0)
	return minf(total, MasteryCombatRules.ENEMY_OUTGOING_REDUCTION_CAP)


func apply_mark(duration: float) -> void:
	if not is_finite(duration) or duration <= 0.0 or state == State.DEAD:
		return
	_mark_remaining = maxf(_mark_remaining, duration)
	is_marked = true
func _tick_effects(delta: float) -> void:
	for target_id in _outgoing_reduction_by_target.keys():
		var contributions: Dictionary = _outgoing_reduction_by_target[target_id]
		for source_id in contributions.keys():
			var entry: Dictionary = contributions[source_id]
			entry["remaining"] = maxf(float(entry.get("remaining", 0.0)) - delta, 0.0)
			if float(entry["remaining"]) <= 0.0:
				contributions.erase(source_id)
			else:
				contributions[source_id] = entry
		if contributions.is_empty():
			_outgoing_reduction_by_target.erase(target_id)
		else:
			_outgoing_reduction_by_target[target_id] = contributions
	_root_remaining = maxf(_root_remaining - delta, 0.0)
	_slow_remaining = maxf(_slow_remaining - delta, 0.0)
	if _slow_remaining <= 0.0:
		_slow_multiplier = 1.0
	_mark_remaining = maxf(_mark_remaining - delta, 0.0)
	is_marked = _mark_remaining > 0.0
func _find_target() -> Node3D:
	if not is_boss:
		var best_decoy: Node3D
		var best_decoy_distance := detection_radius
		for candidate in get_tree().get_nodes_in_group("decoys"):
			if not candidate is Node3D or not _is_valid_target(candidate as Node3D):
				continue
			var lure := candidate as Node3D
			var distance := _distance_to(lure)
			if distance <= best_decoy_distance:
				best_decoy = lure
				best_decoy_distance = distance
		if best_decoy != null:
			return best_decoy
	var best_player: Node3D
	var best_player_distance := detection_radius
	for candidate in get_tree().get_nodes_in_group("players"):
		if not candidate is Node3D or not _is_valid_target(candidate as Node3D):
			continue
		var player := candidate as Node3D
		var distance := _distance_to(player)
		if distance < best_player_distance:
			best_player = player
			best_player_distance = distance
	return best_player
func _is_valid_target(candidate: Node3D) -> bool:
	if not is_instance_valid(candidate) or candidate.is_queued_for_deletion() or not candidate.is_inside_tree():
		return false
	var hp := candidate.get_node_or_null("HealthComponent") as HealthComponent
	return hp != null and not hp.is_dead and _distance_to(candidate) <= detection_radius
func _begin_telegraph() -> void:
	_transition(State.TELEGRAPH)
	_timer = telegraph_duration
	_attack_consumed = false
	if _telegraph != null:
		_telegraph.visible = true
	if _lunge_telegraph != null:
		_lunge_telegraph.visible = attack_style == AttackStyle.LUNGE
	_face_target()
	attack_telegraphed.emit(target)
func _resolve_attack_once() -> void:
	if _attack_consumed:
		return
	_attack_consumed = true
	if _telegraph != null:
		_telegraph.visible = false
	if _lunge_telegraph != null:
		_lunge_telegraph.visible = false
	var did_hit := false
	if is_instance_valid(target) and _distance_to_target() <= attack_range + 0.25:
		var hp := target.get_node_or_null("HealthComponent") as HealthComponent
		var dodge := target.get_node_or_null("DodgeController") as DodgeController
		if hp != null and not hp.is_dead:
			var mastery_runtime := target.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
			if dodge != null and dodge.is_protected_window_active():
				if mastery_runtime != null:
					mastery_runtime.grant_dodge_counter()
			else:
				var outgoing_reduction := get_outgoing_damage_reduction(target)
				if mastery_runtime != null:
					outgoing_reduction += mastery_runtime.get_incoming_damage_reduction(self)
				outgoing_reduction = minf(outgoing_reduction, MasteryCombatRules.ENEMY_OUTGOING_REDUCTION_CAP)
				var outgoing_damage := attack_damage * (1.0 - outgoing_reduction)
				did_hit = hp.apply_damage(DamagePacket.new(outgoing_damage, DamagePacket.DamageType.PHYSICAL, self))
	attack_resolved.emit(did_hit)
func _distance_to_target() -> float:
	return _distance_to(target) if is_instance_valid(target) else INF
func _face_target() -> void:
	if not is_instance_valid(target):
		return
	var direction := target.global_position - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)
func _transition(next_state: State) -> void:
	if state == next_state:
		return
	var previous := state
	state = next_state
	state_changed.emit(previous, state)
func _on_died(_source: Node) -> void:
	_transition(State.DEAD)
	velocity = Vector3.ZERO
	set_physics_process(false)
	if _telegraph != null:
		_telegraph.visible = false
	if _lunge_telegraph != null:
		_lunge_telegraph.visible = false
	collision_layer = 0
	collision_mask = 0
	enemy_died.emit()
	if not _defeat_event_emitted and defeat_event_id != &"" and defeat_target_id != &"":
		_defeat_event_emitted = true
		defeat_event_committed.emit(defeat_event_id, MissionObjectiveDefinition.ObjectiveType.DEFEAT_ENEMY, defeat_target_id)
func get_state_name() -> String:
	return State.keys()[state]
func _distance_to(actor: Node3D) -> float:
	return Vector2(actor.global_position.x - global_position.x, actor.global_position.z - global_position.z).length()
