class_name PlayerController
extends CharacterBody3D
## Reusable M1 3D player controller with camera-relative 360-degree movement,
## acceleration/deceleration, gravity/floor handling, collision safety, and dodge delegation.

@export_range(1.0, 15.0, 0.1) var move_speed: float = 5.0
@export_range(1.0, 100.0, 0.5) var acceleration: float = 34.0
@export_range(1.0, 100.0, 0.5) var deceleration: float = 38.0
@export_range(1.0, 30.0, 0.5) var turn_speed: float = 16.0
@export_range(1.0, 60.0, 0.5) var gravity: float = 24.0

@export var input_adapter_path: NodePath
@export var camera_rig_path: NodePath

@onready var _visual_root: Node3D = $VisualRoot
@onready var _dodge_controller: DodgeController = $DodgeController
@onready var _local_input_adapter: PlayerInputAdapter = $LocalInputAdapter

var _input_adapter: PlayerInputAdapter = null
var _camera_rig: Node3D = null
var _facing_direction: Vector3 = Vector3.FORWARD
var _health_component: HealthComponent = null
var _temporary_speed_multiplier := 1.0
var _temporary_speed_remaining := 0.0


func _ready() -> void:
	floor_snap_length = 0.25
	floor_max_angle = deg_to_rad(46.0)
	floor_stop_on_slope = true
	add_to_group("players")
	_health_component = get_node_or_null("HealthComponent") as HealthComponent
	_resolve_dependencies()


func _physics_process(delta: float) -> void:
	_temporary_speed_remaining = maxf(_temporary_speed_remaining - delta, 0.0)
	if _temporary_speed_remaining <= 0.0:
		_temporary_speed_multiplier = 1.0
	if _health_component != null and _health_component.is_dead:
		velocity = Vector3.ZERO
		_dodge_controller.step(delta)
		move_and_slide()
		return
	var adapter: PlayerInputAdapter = get_input_adapter()
	var move_input: Vector2 = adapter.get_move_vector()
	var desired_dir: Vector3 = compute_camera_relative_direction(move_input)

	if adapter.consume_dodge_pressed():
		var dodge_dir: Vector3 = desired_dir.normalized() if desired_dir.length_squared() > 0.001 else _facing_direction
		if _dodge_controller.try_start_dodge(dodge_dir):
			_facing_direction = dodge_dir
			_snap_visual_facing(_facing_direction)

	var was_dodging: bool = _dodge_controller.is_dodging()
	if was_dodging:
		var dodge_vel: Vector3 = _dodge_controller.get_frame_dodge_velocity(delta)
		velocity.x = dodge_vel.x
		velocity.z = dodge_vel.z
	else:
		var target_xz: Vector2 = Vector2(desired_dir.x, desired_dir.z) * get_current_move_speed()
		var current_xz: Vector2 = Vector2(velocity.x, velocity.z)
		var rate: float = acceleration if desired_dir.length_squared() > 0.0001 else deceleration
		var next_xz: Vector2 = current_xz.move_toward(target_xz, rate * delta)
		velocity.x = next_xz.x
		velocity.z = next_xz.y

		if desired_dir.length_squared() > 0.001:
			_facing_direction = desired_dir.normalized()
			_rotate_visual_toward(_facing_direction, delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	move_and_slide()

	if was_dodging:
		_dodge_controller.step(delta)
		if not _dodge_controller.is_dodging():
			# Clear burst dodge velocity so movement stops cleanly at intended travel distance.
			velocity.x = desired_dir.x * move_speed if desired_dir.length_squared() > 0.0001 else 0.0
			velocity.z = desired_dir.z * move_speed if desired_dir.length_squared() > 0.0001 else 0.0
	else:
		_dodge_controller.step(delta)


## Converts 2D normalized movement input (x=right, y=down) into camera-relative ground-plane direction.
## Magnitude is preserved up to 1.0 so analog sticks scale smoothly while diagonals remain normalized.
func compute_camera_relative_direction(move_input: Vector2) -> Vector3:
	if move_input.length_squared() < 0.0001:
		return Vector3.ZERO

	var clamped_input: Vector2 = move_input.normalized() if move_input.length_squared() > 1.0 else move_input
	var basis: Basis = _get_reference_ground_basis()

	var cam_forward: Vector3 = -basis.z
	cam_forward.y = 0.0
	cam_forward = cam_forward.normalized() if cam_forward.length_squared() > 0.0001 else Vector3.FORWARD

	var cam_right: Vector3 = basis.x
	cam_right.y = 0.0
	cam_right = cam_right.normalized() if cam_right.length_squared() > 0.0001 else Vector3.RIGHT

	return (cam_right * clamped_input.x) + (cam_forward * -clamped_input.y)


func set_input_adapter(adapter: PlayerInputAdapter) -> void:
	_input_adapter = adapter


func get_input_adapter() -> PlayerInputAdapter:
	if _input_adapter == null:
		_resolve_dependencies()
	return _input_adapter


func set_camera_rig(camera_rig: Node3D) -> void:
	_camera_rig = camera_rig


func get_dodge_controller() -> DodgeController:
	return _dodge_controller


func apply_temporary_move_speed_multiplier(multiplier: float, duration: float) -> void:
	if not is_finite(multiplier) or not is_finite(duration) or multiplier <= 1.0 or duration <= 0.0:
		return
	_temporary_speed_multiplier = maxf(_temporary_speed_multiplier, multiplier)
	_temporary_speed_remaining = maxf(_temporary_speed_remaining, duration)


func get_current_move_speed() -> float:
	return move_speed * _temporary_speed_multiplier


func get_horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


func get_facing_direction() -> Vector3:
	return _facing_direction


func face_toward(world_direction: Vector3) -> void:
	var flat_direction := Vector3(world_direction.x, 0.0, world_direction.z)
	if flat_direction.length_squared() < 0.0001:
		return
	_facing_direction = flat_direction.normalized()
	_snap_visual_facing(_facing_direction)


func _resolve_dependencies() -> void:
	if not input_adapter_path.is_empty():
		var resolved_input: Node = get_node_or_null(input_adapter_path)
		if resolved_input is PlayerInputAdapter:
			_input_adapter = resolved_input as PlayerInputAdapter
	if _input_adapter == null:
		_input_adapter = _local_input_adapter

	if not camera_rig_path.is_empty():
		var resolved_cam: Node = get_node_or_null(camera_rig_path)
		if resolved_cam is Node3D:
			_camera_rig = resolved_cam as Node3D


func _get_reference_ground_basis() -> Basis:
	if _camera_rig != null and _camera_rig.has_method("get_ground_basis"):
		return _camera_rig.call("get_ground_basis") as Basis
	var active_cam: Camera3D = get_viewport().get_camera_3d()
	if active_cam != null:
		return active_cam.global_transform.basis
	return Basis.IDENTITY


func _rotate_visual_toward(direction: Vector3, delta: float) -> void:
	if _visual_root == null or direction.length_squared() < 0.0001:
		return
	var target_yaw: float = atan2(-direction.x, -direction.z)
	_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))


func _snap_visual_facing(direction: Vector3) -> void:
	if _visual_root == null or direction.length_squared() < 0.0001:
		return
	_visual_root.rotation.y = atan2(-direction.x, -direction.z)
