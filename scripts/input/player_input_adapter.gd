class_name PlayerInputAdapter
extends Node
## Centralized cross-platform input adapter for player locomotion and dodge.
## Normalizes keyboard, gamepad left stick, and virtual touch controls behind one contract.

const SOURCE_NONE: String = "none"
const SOURCE_KEYBOARD: String = "keyboard"
const SOURCE_GAMEPAD: String = "gamepad"
const SOURCE_TOUCH: String = "touch"

const ACTION_MOVE_LEFT: StringName = &"move_left"
const ACTION_MOVE_RIGHT: StringName = &"move_right"
const ACTION_MOVE_UP: StringName = &"move_up"
const ACTION_MOVE_DOWN: StringName = &"move_down"
const ACTION_DODGE: StringName = &"dodge"
const ACTION_INTERACT: StringName = &"interact"

@export_range(0.05, 0.5, 0.01) var gamepad_deadzone: float = 0.20

var _touch_move_vector: Vector2 = Vector2.ZERO
var _touch_active: bool = false
var _touch_dodge_queued: bool = false
var _touch_interact_queued: bool = false

var _test_override_enabled: bool = false
var _test_move_vector: Vector2 = Vector2.ZERO
var _test_dodge_queued: bool = false
var _test_interact_queued: bool = false

var _active_source: String = SOURCE_NONE
var _last_source: String = SOURCE_NONE
var _last_hardware_source: String = SOURCE_KEYBOARD


func _ready() -> void:
	ensure_input_actions()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if _is_movement_or_dodge_event(key_event):
				_last_hardware_source = SOURCE_KEYBOARD
	elif event is InputEventJoypadButton:
		var btn_event: InputEventJoypadButton = event as InputEventJoypadButton
		if btn_event.pressed and _is_movement_or_dodge_event(btn_event):
			_last_hardware_source = SOURCE_GAMEPAD
	elif event is InputEventJoypadMotion:
		var motion_event: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(motion_event.axis_value) >= gamepad_deadzone:
			if motion_event.axis == JOY_AXIS_LEFT_X or motion_event.axis == JOY_AXIS_LEFT_Y:
				_last_hardware_source = SOURCE_GAMEPAD


## Ensures default InputMap bindings exist even when instantiated outside the main project flow.
static func ensure_input_actions() -> void:
	_ensure_action(ACTION_MOVE_LEFT, [
		_make_key_event(KEY_A),
		_make_key_event(KEY_LEFT),
		_make_joy_axis_event(JOY_AXIS_LEFT_X, -1.0),
	], 0.2)
	_ensure_action(ACTION_MOVE_RIGHT, [
		_make_key_event(KEY_D),
		_make_key_event(KEY_RIGHT),
		_make_joy_axis_event(JOY_AXIS_LEFT_X, 1.0),
	], 0.2)
	_ensure_action(ACTION_MOVE_UP, [
		_make_key_event(KEY_W),
		_make_key_event(KEY_UP),
		_make_joy_axis_event(JOY_AXIS_LEFT_Y, -1.0),
	], 0.2)
	_ensure_action(ACTION_MOVE_DOWN, [
		_make_key_event(KEY_S),
		_make_key_event(KEY_DOWN),
		_make_joy_axis_event(JOY_AXIS_LEFT_Y, 1.0),
	], 0.2)
	_ensure_action(ACTION_DODGE, [
		_make_key_event(KEY_SPACE),
		_make_joy_button_event(JOY_BUTTON_A),
	], 0.2)
	_ensure_action(ACTION_INTERACT, [
		_make_key_event(KEY_E),
		_make_joy_button_event(JOY_BUTTON_X),
	], 0.2)


## Returns normalized movement input on the XZ ground UI axes:
## x = right(+1)/left(-1), y = down(+1)/up(-1), length clamped <= 1.0.
func get_move_vector() -> Vector2:
	if _test_override_enabled:
		var clamped_test: Vector2 = _clamp_radial(_test_move_vector)
		_active_source = SOURCE_KEYBOARD if clamped_test.length_squared() > 0.0 else SOURCE_NONE
		if _active_source != SOURCE_NONE:
			_last_source = _active_source
		return clamped_test

	if _touch_active and _touch_move_vector.length() > 0.001:
		var clamped_touch: Vector2 = _clamp_radial(_touch_move_vector)
		_active_source = SOURCE_TOUCH
		_last_source = SOURCE_TOUCH
		return clamped_touch

	var raw_input: Vector2 = Input.get_vector(
		ACTION_MOVE_LEFT,
		ACTION_MOVE_RIGHT,
		ACTION_MOVE_UP,
		ACTION_MOVE_DOWN,
		gamepad_deadzone
	)
	var clamped_input: Vector2 = _clamp_radial(raw_input)
	if clamped_input.length_squared() > 0.0001:
		_active_source = _last_hardware_source
		_last_source = _active_source
	else:
		_active_source = SOURCE_NONE
	return clamped_input


## Returns true once per dodge press from keyboard, gamepad, virtual touch, or test hook.
func consume_dodge_pressed() -> bool:
	if _test_dodge_queued:
		_test_dodge_queued = false
		_last_source = SOURCE_KEYBOARD
		return true

	if _touch_dodge_queued:
		_touch_dodge_queued = false
		_last_source = SOURCE_TOUCH
		return true

	if Input.is_action_just_pressed(ACTION_DODGE):
		_last_source = _last_hardware_source
		return true

	return false


func consume_interact_pressed() -> bool:
	if _test_interact_queued:
		_test_interact_queued = false
		_last_source = SOURCE_KEYBOARD
		return true
	if _touch_interact_queued:
		_touch_interact_queued = false
		_last_source = SOURCE_TOUCH
		return true
	if Input.is_action_just_pressed(ACTION_INTERACT):
		_last_source = _last_hardware_source
		return true
	return false


func trigger_touch_interact() -> void:
	_touch_interact_queued = true
	_last_source = SOURCE_TOUCH


func trigger_test_interact() -> void:
	_test_interact_queued = true


func set_touch_move_vector(vec: Vector2, active: bool) -> void:
	_touch_active = active
	_touch_move_vector = _clamp_radial(vec) if active else Vector2.ZERO
	if active:
		_last_source = SOURCE_TOUCH


func trigger_touch_dodge() -> void:
	_touch_dodge_queued = true
	_last_source = SOURCE_TOUCH


func set_test_override(enabled: bool, move_vec: Vector2 = Vector2.ZERO) -> void:
	_test_override_enabled = enabled
	_test_move_vector = _clamp_radial(move_vec)


func trigger_test_dodge() -> void:
	_test_dodge_queued = true


func get_active_input_source() -> String:
	return _active_source


func get_last_input_source() -> String:
	return _last_source


static func _clamp_radial(vec: Vector2) -> Vector2:
	if vec.length_squared() > 1.0:
		return vec.normalized()
	return vec


func _is_movement_or_dodge_event(event: InputEvent) -> bool:
	return (
		event.is_action(ACTION_MOVE_LEFT)
		or event.is_action(ACTION_MOVE_RIGHT)
		or event.is_action(ACTION_MOVE_UP)
		or event.is_action(ACTION_MOVE_DOWN)
		or event.is_action(ACTION_DODGE)
		or event.is_action(ACTION_INTERACT)
	)


static func _ensure_action(action_name: StringName, events: Array[InputEvent], deadzone: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, deadzone)
		for ev in events:
			InputMap.action_add_event(action_name, ev)


static func _make_key_event(keycode: Key) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.device = -1
	ev.physical_keycode = keycode
	return ev


static func _make_joy_axis_event(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var ev := InputEventJoypadMotion.new()
	ev.device = -1
	ev.axis = axis
	ev.axis_value = value
	return ev


static func _make_joy_button_event(button: JoyButton) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.device = -1
	ev.button_index = button
	return ev
