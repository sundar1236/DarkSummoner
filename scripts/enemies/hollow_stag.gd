class_name HollowStag
extends EnemyController
## Deterministic territorial mini-boss prototype. All combat tuning is provisional.

signal stag_state_changed(previous_state: int, next_state: int)
signal move_started(move_name: StringName)
signal move_finished(move_name: StringName, hit: bool)

enum StagState { INTRO, IDLE, TELEGRAPH, ATTACK, RECOVERY, REPOSITION, DEAD }
enum StagMove { ANTLER_RUSH, GROUND_REND, BRANCH_SWEEP, PREDATORS_CIRCLE }

@export_range(1.0, 30.0, 0.1) var stag_detection_radius := 13.0
@export_range(0.1, 3.0, 0.05) var stag_telegraph_duration := 0.9
@export_range(0.1, 3.0, 0.05) var stag_recovery_duration := 1.1
@export_range(1.0, 40.0, 0.5) var stag_attack_damage := 12.0
@export_range(1.0, 20.0, 0.1) var stag_chase_speed := 2.8
@export_range(1.0, 30.0, 0.1) var antler_rush_speed := 12.0
@export_range(0.1, 2.0, 0.05) var antler_rush_duration := 0.48

var stag_state: StagState = StagState.INTRO
var current_move: int = StagMove.ANTLER_RUSH
var _stag_timer := 0.65
var _move_index := 0
var _move_direction := Vector3.FORWARD
var _move_origin := Vector3.ZERO
var _move_consumed := false
var _last_move_hit := false
var _tell_nodes: Array[MeshInstance3D] = []

const MOVE_NAMES: Array[StringName] = [
	&"antler_rush", &"ground_rend", &"branch_sweep", &"predators_circle"
]

func _ready() -> void:
	super._ready()
	add_to_group("checkpoint_transients")
	is_boss = true
	detection_radius = stag_detection_radius
	chase_speed = stag_chase_speed
	attack_damage = stag_attack_damage
	attack_range = 3.0
	var hp := get_node_or_null("HealthComponent") as HealthComponent
	if hp != null:
		hp.max_health = 240.0
		hp.current_health = hp.max_health
	_create_telegraphs()
	_set_stag_state(StagState.INTRO)

func _physics_process(delta: float) -> void:
	if stag_state == StagState.DEAD:
		return
	_tick_effects(delta)
	if target != null and not _is_valid_target(target):
		target = null
	var preferred := _find_target()
	if preferred != null:
		target = preferred
	if stag_state == StagState.INTRO:
		_stag_timer -= delta
		if _stag_timer <= 0.0:
			_set_stag_state(StagState.IDLE)
		return
	if target == null:
		_hide_telegraphs()
		if stag_state != StagState.IDLE:
			_set_stag_state(StagState.IDLE)
		velocity.x = move_toward(velocity.x, 0.0, stag_chase_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, stag_chase_speed * delta)
		move_and_slide()
		return
	match stag_state:
		StagState.IDLE:
			if _distance_to_target() <= stag_detection_radius:
				_face_target()
				_begin_next_move()
		StagState.TELEGRAPH:
			velocity.x = 0.0
			velocity.z = 0.0
			_stag_timer -= delta
			if _stag_timer <= 0.0:
				_begin_attack()
		StagState.ATTACK:
			if current_move == StagMove.ANTLER_RUSH:
				velocity.x = _move_direction.x * antler_rush_speed
				velocity.z = _move_direction.z * antler_rush_speed
				velocity.y -= 24.0 * delta
				move_and_slide()
			_stag_timer -= delta
			if _stag_timer <= 0.0:
				_resolve_current_move()
				_set_stag_state(StagState.RECOVERY)
				_stag_timer = stag_recovery_duration
		StagState.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, stag_chase_speed * 3.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, stag_chase_speed * 3.0 * delta)
			_stag_timer -= delta
			if _stag_timer <= 0.0:
				_begin_reposition()
		StagState.REPOSITION:
			velocity.x = _move_direction.x * stag_chase_speed * 0.8
			velocity.z = _move_direction.z * stag_chase_speed * 0.8
			move_and_slide()
			_stag_timer -= delta
			if _stag_timer <= 0.0:
				velocity.x = 0.0
				velocity.z = 0.0
				_set_stag_state(StagState.IDLE)

func _begin_next_move() -> void:
	current_move = _move_index % MOVE_NAMES.size()
	_move_index += 1
	_move_origin = global_position
	_move_consumed = false
	_last_move_hit = false
	_move_direction = target.global_position - global_position
	_move_direction.y = 0.0
	if _move_direction.length_squared() < 0.001:
		_move_direction = -global_transform.basis.z
	_move_direction = _move_direction.normalized()
	rotation.y = atan2(-_move_direction.x, -_move_direction.z)
	_position_telegraph()
	_show_telegraph(current_move)
	_stag_timer = stag_telegraph_duration
	_set_stag_state(StagState.TELEGRAPH)
	move_started.emit(MOVE_NAMES[current_move])

func _begin_attack() -> void:
	_hide_telegraphs()
	_set_stag_state(StagState.ATTACK)
	_stag_timer = antler_rush_duration if current_move == StagMove.ANTLER_RUSH else 0.18

func _begin_reposition() -> void:
	var away := -_move_direction
	var lateral := Vector3(-away.z, 0.0, away.x)
	_move_direction = (away * 0.35 + lateral * 0.65).normalized()
	_stag_timer = 0.28
	_set_stag_state(StagState.REPOSITION)

func _resolve_current_move() -> void:
	if _move_consumed or stag_state == StagState.DEAD:
		return
	_move_consumed = true
	_hide_telegraphs()
	var shape: Shape3D
	var shape_transform := Transform3D.IDENTITY
	match current_move:
		StagMove.ANTLER_RUSH:
			var rush_box := BoxShape3D.new()
			var travelled := Vector2(global_position.x - _move_origin.x, global_position.z - _move_origin.z).length()
			rush_box.size = Vector3(2.2, 2.0, maxf(travelled + 1.0, 1.2))
			shape = rush_box
			shape_transform = _oriented_transform(_move_origin + _move_direction * (travelled * 0.5), _move_direction)
		StagMove.GROUND_REND:
			var rend_sphere := SphereShape3D.new()
			rend_sphere.radius = 2.8
			shape = rend_sphere
			shape_transform.origin = _move_origin + _move_direction * 1.6
		StagMove.BRANCH_SWEEP:
			var sweep_box := BoxShape3D.new()
			sweep_box.size = Vector3(6.2, 2.0, 2.1)
			shape = sweep_box
			shape_transform = _oriented_transform(_move_origin + _move_direction * 1.8, _move_direction)
		StagMove.PREDATORS_CIRCLE:
			var circle_sphere := SphereShape3D.new()
			circle_sphere.radius = 4.2
			shape = circle_sphere
			shape_transform.origin = _move_origin
	var hit := _apply_shape_damage(shape, shape_transform)
	_last_move_hit = hit
	move_finished.emit(MOVE_NAMES[current_move], hit)
	attack_resolved.emit(hit)

func _apply_shape_damage(shape: Shape3D, shape_transform: Transform3D) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = shape_transform
	query.collision_mask = 2
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	var hits := get_world_3d().direct_space_state.intersect_shape(query, 16)
	var did_hit := false
	for result in hits:
		var actor := result.get("collider") as Node3D
		if actor == null or not is_instance_valid(actor):
			continue
		var hp := actor.get_node_or_null("HealthComponent") as HealthComponent
		if hp == null or hp.is_dead:
			continue
		var dodge := actor.get_node_or_null("DodgeController") as DodgeController
		if dodge != null and dodge.is_protected_window_active():
			var mastery_runtime := actor.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
			if mastery_runtime != null:
				mastery_runtime.grant_dodge_counter()
			continue
		var reduction := get_outgoing_damage_reduction(actor)
		var mastery := actor.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
		if mastery != null:
			reduction += mastery.get_incoming_damage_reduction(self)
		reduction = minf(reduction, MasteryCombatRules.ENEMY_OUTGOING_REDUCTION_CAP)
		var damage := stag_attack_damage * (1.0 - reduction)
		if hp.apply_damage(DamagePacket.new(damage, DamagePacket.DamageType.PHYSICAL, self)):
			did_hit = true
	return did_hit

func _oriented_transform(origin: Vector3, direction: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, atan2(-direction.x, -direction.z)), origin)

func _position_telegraph() -> void:
	var rush := _tell_nodes[0]
	var rend := _tell_nodes[1]
	var sweep := _tell_nodes[2]
	var circle := _tell_nodes[3]
	rush.global_position = _move_origin + _move_direction * 3.5 + Vector3.UP * 0.045
	rush.global_rotation.y = atan2(-_move_direction.x, -_move_direction.z)
	rend.global_position = _move_origin + _move_direction * 1.6 + Vector3.UP * 0.05
	sweep.global_position = _move_origin + _move_direction * 1.8 + Vector3.UP * 0.055
	sweep.global_rotation.y = atan2(-_move_direction.x, -_move_direction.z)
	circle.global_position = _move_origin + Vector3.UP * 0.06

func _show_telegraph(move: int) -> void:
	_hide_telegraphs()
	_tell_nodes[move].visible = true

func _hide_telegraphs() -> void:
	for tell in _tell_nodes:
		tell.visible = false

func _create_telegraphs() -> void:
	var rush_mesh := BoxMesh.new()
	rush_mesh.size = Vector3(2.2, 0.035, 7.0)
	_add_tell("AntlerRushTell", rush_mesh, Color(0.95, 0.62, 0.16, 0.68))
	var rend_mesh := CylinderMesh.new()
	rend_mesh.top_radius = 2.8
	rend_mesh.bottom_radius = 2.8
	rend_mesh.height = 0.04
	_add_tell("GroundRendTell", rend_mesh, Color(0.78, 0.28, 0.16, 0.68))
	var sweep_mesh := BoxMesh.new()
	sweep_mesh.size = Vector3(6.2, 0.04, 2.1)
	_add_tell("BranchSweepTell", sweep_mesh, Color(0.35, 0.72, 0.32, 0.68))
	var circle_mesh := CylinderMesh.new()
	circle_mesh.top_radius = 4.2
	circle_mesh.bottom_radius = 4.2
	circle_mesh.height = 0.045
	_add_tell("PredatorsCircleTell", circle_mesh, Color(0.42, 0.42, 0.82, 0.68))

func _add_tell(node_name: String, mesh: Mesh, tint: Color) -> void:
	var tell := MeshInstance3D.new()
	tell.name = node_name
	tell.mesh = mesh
	tell.top_level = true
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 0.65
	tell.material_override = material
	tell.visible = false
	add_child(tell)
	_tell_nodes.append(tell)

func _set_stag_state(next_state: StagState) -> void:
	if stag_state == next_state:
		return
	var previous := stag_state
	stag_state = next_state
	stag_state_changed.emit(previous, next_state)

func _on_died(source: Node) -> void:
	_hide_telegraphs()
	_set_stag_state(StagState.DEAD)
	super._on_died(source)

func get_move_name() -> String:
	return String(MOVE_NAMES[current_move])
