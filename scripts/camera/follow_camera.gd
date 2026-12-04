class_name FollowCamera
extends Node3D
## Fixed-yaw angled top-down follow camera with frame-rate-independent smoothing
## and sphere-cast occlusion protection to avoid clipping through arena geometry.

@export var target_path: NodePath
@export_range(50.0, 55.0, 0.5) var pitch_degrees: float = 52.5
@export var yaw_degrees: float = 0.0
@export_range(4.0, 24.0, 0.5) var follow_distance: float = 11.5
@export_range(1.5, 8.0, 0.25) var min_distance: float = 2.5
@export_range(0.12, 0.20, 0.01) var follow_smooth_time: float = 0.16
@export var pivot_height_offset: float = 1.1
@export_range(30.0, 80.0, 1.0) var camera_fov: float = 50.0
@export_flags_3d_physics var occlusion_collision_mask: int = 1
@export_range(0.1, 0.8, 0.05) var occlusion_probe_radius: float = 0.35

@onready var _camera: Camera3D = $Camera3D

var _target: Node3D = null
var _smoothed_pivot: Vector3 = Vector3.ZERO
var _effective_distance: float = 11.5
var _is_occluded: bool = false
var _probe_shape: SphereShape3D = null


func _ready() -> void:
	_probe_shape = SphereShape3D.new()
	_probe_shape.radius = occlusion_probe_radius
	_resolve_target()
	_apply_camera_settings()
	snap_to_target()


func _physics_process(delta: float) -> void:
	if _target == null:
		_resolve_target()
		if _target == null:
			return

	var desired_pivot: Vector3 = _target.global_position + Vector3(0.0, pivot_height_offset, 0.0)
	var alpha: float = 1.0 - exp(-delta / maxf(follow_smooth_time, 0.001))
	_smoothed_pivot = _smoothed_pivot.lerp(desired_pivot, alpha)
	_update_camera_transform()


func set_target(target_node: Node3D) -> void:
	_target = target_node
	snap_to_target()


func snap_to_target() -> void:
	if _target == null:
		_resolve_target()
	if _target == null:
		return
	_smoothed_pivot = _target.global_position + Vector3(0.0, pivot_height_offset, 0.0)
	_update_camera_transform()


## Returns the fixed-yaw horizontal ground basis used for camera-relative movement.
func get_ground_basis() -> Basis:
	return Basis(Vector3.UP, deg_to_rad(yaw_degrees))


func get_camera() -> Camera3D:
	return _camera


func get_effective_distance() -> float:
	return _effective_distance


func is_occluded() -> bool:
	return _is_occluded


func _resolve_target() -> void:
	if not target_path.is_empty():
		var node: Node = get_node_or_null(target_path)
		if node is Node3D:
			_target = node as Node3D


func _apply_camera_settings() -> void:
	if _camera == null:
		return
	_camera.fov = camera_fov
	_camera.current = true
	_camera.global_rotation_degrees = Vector3(-pitch_degrees, yaw_degrees, 0.0)


func _update_camera_transform() -> void:
	if _camera == null:
		return

	var pitch_rad: float = deg_to_rad(pitch_degrees)
	var yaw_rad: float = deg_to_rad(yaw_degrees)
	var local_arm: Vector3 = Vector3(0.0, sin(pitch_rad), cos(pitch_rad))
	var arm_dir: Vector3 = (Basis(Vector3.UP, yaw_rad) * local_arm).normalized()

	var target_distance: float = follow_distance
	_is_occluded = false

	var world: World3D = get_world_3d()
	if world != null and world.direct_space_state != null and _probe_shape != null:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = _probe_shape
		query.transform = Transform3D(Basis.IDENTITY, _smoothed_pivot)
		query.motion = arm_dir * follow_distance
		query.collision_mask = occlusion_collision_mask
		if _target is CollisionObject3D:
			query.exclude = [(_target as CollisionObject3D).get_rid()]

		var result: PackedFloat32Array = world.direct_space_state.cast_motion(query)
		if result.size() >= 2 and result[0] < 0.999:
			_is_occluded = true
			target_distance = clampf(follow_distance * result[0], min_distance, follow_distance)

	_effective_distance = target_distance
	global_position = _smoothed_pivot
	_camera.global_position = _smoothed_pivot + arm_dir * _effective_distance
	_camera.global_rotation_degrees = Vector3(-pitch_degrees, yaw_degrees, 0.0)
