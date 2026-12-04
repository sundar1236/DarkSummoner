class_name DodgeController
extends Node
## Isolated M1 dodge state machine, travel velocity, cooldown, and protected-window timer.
## Exposes clear states and signals for future combat integration without implementing damage/hitboxes.

enum State {
	READY,
	DODGING,
	COOLDOWN,
}

signal dodge_started(direction: Vector3)
signal dodge_ended
signal cooldown_started(duration: float)
signal cooldown_finished
signal protected_window_started(duration: float)
signal protected_window_ended

@export_range(0.5, 8.0, 0.1) var dodge_distance: float = 2.5
@export_range(0.05, 1.0, 0.01) var dodge_duration: float = 0.30
@export_range(0.1, 10.0, 0.1) var dodge_cooldown: float = 2.0
@export_range(0.0, 1.0, 0.01) var protected_window_duration: float = 0.18

var _state: State = State.READY
var _dodge_direction: Vector3 = Vector3.FORWARD
var _dodge_time_remaining: float = 0.0
var _cooldown_remaining: float = 0.0
var _protected_window_remaining: float = 0.0


## Attempts to start a dodge along a ground-plane direction. Returns true on transition.
func try_start_dodge(direction: Vector3) -> bool:
	if not is_dodge_available():
		return false

	var flat_dir: Vector3 = Vector3(direction.x, 0.0, direction.z)
	if flat_dir.length_squared() < 0.0001:
		return false

	_dodge_direction = flat_dir.normalized()
	_state = State.DODGING
	_dodge_time_remaining = maxf(dodge_duration, 0.01)
	_protected_window_remaining = clampf(protected_window_duration, 0.0, _dodge_time_remaining)

	dodge_started.emit(_dodge_direction)
	if _protected_window_remaining > 0.0:
		protected_window_started.emit(_protected_window_remaining)
	return true


## Computes exact frame-clamped dodge velocity for this physics tick so total unobstructed
## travel matches dodge_distance without frame-rate rounding overshoot.
func get_frame_dodge_velocity(delta: float) -> Vector3:
	if _state != State.DODGING or delta <= 0.0:
		return Vector3.ZERO
	var base_speed: float = dodge_distance / maxf(dodge_duration, 0.01)
	var active_fraction: float = clampf(_dodge_time_remaining / delta, 0.0, 1.0)
	return _dodge_direction * (base_speed * active_fraction)


## Advances dodge, protected-window, and cooldown timers synchronously with physics ticks.
func step(delta: float) -> void:
	if delta <= 0.0:
		return

	match _state:
		State.DODGING:
			if _protected_window_remaining > 0.0:
				_protected_window_remaining -= delta
				if _protected_window_remaining <= 0.0001:
					_protected_window_remaining = 0.0
					protected_window_ended.emit()

			_dodge_time_remaining -= delta
			if _dodge_time_remaining <= 0.0001:
				_dodge_time_remaining = 0.0
				if _protected_window_remaining > 0.0:
					_protected_window_remaining = 0.0
					protected_window_ended.emit()

				dodge_ended.emit()
				if dodge_cooldown > 0.0:
					_state = State.COOLDOWN
					_cooldown_remaining = dodge_cooldown
					cooldown_started.emit(_cooldown_remaining)
				else:
					_state = State.READY
					_cooldown_remaining = 0.0
					cooldown_finished.emit()
		State.COOLDOWN:
			_cooldown_remaining -= delta
			if _cooldown_remaining <= 0.0001:
				_cooldown_remaining = 0.0
				_state = State.READY
				cooldown_finished.emit()
		State.READY:
			pass


## Clears transient dodge/cooldown state when a dead player is restored at a checkpoint.
func reset_state() -> void:
	if is_protected_window_active():
		protected_window_ended.emit()
	if _state == State.DODGING:
		dodge_ended.emit()
	_state = State.READY
	_dodge_time_remaining = 0.0
	_cooldown_remaining = 0.0
	_protected_window_remaining = 0.0

func is_dodge_available() -> bool:
	return _state == State.READY


func is_dodging() -> bool:
	return _state == State.DODGING


func is_on_cooldown() -> bool:
	return _state == State.COOLDOWN


func is_protected_window_active() -> bool:
	return _state == State.DODGING and _protected_window_remaining > 0.0


func get_state() -> State:
	return _state


func get_state_name() -> String:
	match _state:
		State.READY:
			return "READY"
		State.DODGING:
			return "DODGING"
		State.COOLDOWN:
			return "COOLDOWN"
	return "UNKNOWN"


func get_dodge_direction() -> Vector3:
	return _dodge_direction


func get_dodge_time_remaining() -> float:
	return _dodge_time_remaining


func get_cooldown_remaining() -> float:
	return _cooldown_remaining


func get_protected_window_remaining() -> float:
	return _protected_window_remaining
