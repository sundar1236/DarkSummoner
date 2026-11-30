class_name CombatCamera
extends Camera2D

# 2.5D fixed arena camera centered permanently on the bounded 720x1280 combat field
# with subtle combat impact response and screen shake.

@export var target: Node2D
var shake_intensity: float = 0.0
var shake_timer: float = 0.0
var shake_duration: float = 0.0
var shake_offset: Vector2 = Vector2.ZERO

const ARENA_CENTER := Vector2(360.0, 640.0)
const SHAKE_RETURN_SPEED := 18.0

func _ready() -> void:
	position_smoothing_enabled = false
	global_position = ARENA_CENTER
	limit_left = 0
	limit_top = 0
	limit_right = 720
	limit_bottom = 1280

func _process(delta: float) -> void:
	# Keep the authored fixed arena framing; only the camera offset carries impact.
	global_position = ARENA_CENTER
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
		var envelope := shake_timer / maxf(shake_duration, 0.001)
		var amplitude := shake_intensity * envelope * envelope
		var target_offset := Vector2(
			randf_range(-amplitude, amplitude),
			randf_range(-amplitude, amplitude)
		)
		shake_offset = shake_offset.lerp(target_offset, clampf(delta * SHAKE_RETURN_SPEED, 0.0, 1.0))
	else:
		shake_offset = shake_offset.move_toward(Vector2.ZERO, maxf(shake_intensity, 1.0) * SHAKE_RETURN_SPEED * delta)
		if shake_offset.length_squared() < 0.01:
			shake_offset = Vector2.ZERO
			shake_intensity = 0.0
	offset = shake_offset

func apply_critical_impact() -> void:
	apply_impact(2.4, 0.09)

func apply_boss_attack_impact() -> void:
	apply_impact(6.0, 0.18)

func apply_boss_phase_impact() -> void:
	apply_impact(7.5, 0.28)

func apply_boss_defeat_impact() -> void:
	apply_impact(9.5, 0.42)

func apply_impact(intensity: float = 4.5, duration: float = 0.12) -> void:
	if SaveManager and (not bool(SaveManager.settings_data.get("screen_shake", true)) or bool(SaveManager.settings_data.get("reduced_motion", false))):
		shake_intensity = 0.0
		shake_timer = 0.0
		shake_duration = 0.0
		shake_offset = Vector2.ZERO
		offset = Vector2.ZERO
		return
	shake_intensity = maxf(shake_intensity, maxf(intensity, 0.0))
	shake_duration = maxf(duration, 0.0)
	shake_timer = shake_duration

