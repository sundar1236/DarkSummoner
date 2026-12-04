class_name EnemyController
extends CharacterBody3D
## Reusable neutral melee enemy with a readable wind-up and a single hit event.

signal state_changed(previous_state: int, new_state: int)
signal attack_telegraphed(target: Node3D)
signal attack_resolved(hit: bool)
signal enemy_died

enum State { IDLE, CHASE, TELEGRAPH, ATTACK, RECOVERY, DEAD }

@export_range(1.0, 20.0, 0.1) var detection_radius: float = 9.0
@export_range(0.5, 4.0, 0.1) var attack_range: float = 1.8
@export_range(0.5, 5.0, 0.1) var chase_speed: float = 3.2
@export_range(0.1, 3.0, 0.05) var telegraph_duration: float = 0.75
@export_range(0.1, 2.0, 0.05) var recovery_duration: float = 0.8
@export_range(0.1, 100.0, 0.5) var attack_damage: float = 10.0

var state: State = State.IDLE
var target: CharacterBody3D
var _health: HealthComponent
var _timer: float = 0.0
var _attack_consumed: bool = false

@onready var _telegraph: MeshInstance3D = get_node_or_null("Telegraph") as MeshInstance3D


func _ready() -> void:
	add_to_group("enemies")
	_health = get_node_or_null("HealthComponent") as HealthComponent
	if _health != null:
		_health.died.connect(_on_died)
	if _telegraph != null:
		_telegraph.visible = false


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	if target != null and is_instance_valid(target):
		var target_health := target.get_node_or_null("HealthComponent") as HealthComponent
		if target_health == null or target_health.is_dead:
			target = null
	if target == null or not is_instance_valid(target) or target.is_queued_for_deletion():
		target = _find_player()
	if target == null:
		_transition(State.IDLE)
		velocity.x = move_toward(velocity.x, 0.0, chase_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, chase_speed * delta)
		move_and_slide()
		return

	var distance: float = _distance_to_target()
	if distance > detection_radius and state != State.TELEGRAPH and state != State.ATTACK and state != State.RECOVERY:
		target = null
		_transition(State.IDLE)
		return

	match state:
		State.IDLE, State.CHASE:
			if distance <= attack_range:
				_begin_telegraph()
			else:
				_transition(State.CHASE)
				_face_target()
				var direction: Vector3 = target.global_position - global_position
				direction.y = 0.0
				velocity.x = direction.normalized().x * chase_speed
				velocity.z = direction.normalized().z * chase_speed
				velocity.y -= 24.0 * delta
				move_and_slide()
		State.TELEGRAPH:
			_face_target()
			velocity.x = 0.0
			velocity.z = 0.0
			_timer -= delta
			if _timer <= 0.0:
				_transition(State.ATTACK)
				_resolve_attack_once()
				_timer = 0.12
		State.ATTACK:
			_timer -= delta
			if _timer <= 0.0:
				_transition(State.RECOVERY)
				_timer = recovery_duration
		State.RECOVERY:
			_timer -= delta
			if _timer <= 0.0:
				_transition(State.CHASE)


func _find_player() -> CharacterBody3D:
	var players: Array[Node] = get_tree().get_nodes_in_group("players")
	var best: CharacterBody3D
	var best_distance: float = detection_radius
	for candidate in players:
		if not candidate is CharacterBody3D:
			continue
		var actor := candidate as CharacterBody3D
		var health := actor.get_node_or_null("HealthComponent") as HealthComponent
		if health == null or health.is_dead:
			continue
		var distance := _distance_to(actor)
		if distance <= best_distance:
			best = actor
			best_distance = distance
	return best


func _begin_telegraph() -> void:
	_transition(State.TELEGRAPH)
	_timer = telegraph_duration
	_attack_consumed = false
	if _telegraph != null:
		_telegraph.visible = true
	attack_telegraphed.emit(target)


func _resolve_attack_once() -> void:
	if _attack_consumed:
		return
	_attack_consumed = true
	if _telegraph != null:
		_telegraph.visible = false
	var did_hit: bool = false
	if is_instance_valid(target) and _distance_to_target() <= attack_range + 0.25:
		var health := target.get_node_or_null("HealthComponent") as HealthComponent
		var dodge := target.get_node_or_null("DodgeController") as DodgeController
		if health != null and not health.is_dead:
			if dodge == null or not dodge.is_protected_window_active():
				did_hit = health.apply_damage(DamagePacket.new(attack_damage, DamagePacket.DamageType.PHYSICAL, self))
	attack_resolved.emit(did_hit)


func _distance_to_target() -> float:
	return Vector2(target.global_position.x - global_position.x, target.global_position.z - global_position.z).length()


func _face_target() -> void:
	if not is_instance_valid(target):
		return
	var direction: Vector3 = target.global_position - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)


func _transition(next_state: State) -> void:
	if state == next_state:
		return
	var previous: State = state
	state = next_state
	state_changed.emit(previous, state)


func _on_died(_source: Node) -> void:
	_transition(State.DEAD)
	velocity = Vector3.ZERO
	set_physics_process(false)
	if _telegraph != null:
		_telegraph.visible = false
	collision_layer = 0
	collision_mask = 0
	enemy_died.emit()


func get_state_name() -> String:
	return State.keys()[state]


func _distance_to(actor: Node3D) -> float:
	return Vector2(actor.global_position.x - global_position.x, actor.global_position.z - global_position.z).length()
