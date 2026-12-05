class_name TouchControls
extends CanvasLayer
## Android touch overlay with a left virtual joystick and a right-side dodge button.
## Respects safe areas, adapts to landscape aspect ratios, and stays hidden on desktop by default.

@export var input_adapter_path: NodePath
@export var dodge_controller_path: NodePath
@export_range(40.0, 120.0, 2.0) var joystick_radius: float = 72.0
@export_range(0.0, 0.4, 0.02) var inner_deadzone: float = 0.12
@export var base_margin: float = 28.0
@export var allow_mouse_preview: bool = false

@onready var _root: Control = $SafeRoot
@onready var _joystick_zone: Control = $SafeRoot/JoystickZone
@onready var _joystick_base: Panel = $SafeRoot/JoystickZone/JoystickBase
@onready var _joystick_knob: Panel = $SafeRoot/JoystickZone/JoystickBase/JoystickKnob
@onready var _dodge_button_panel: Panel = $SafeRoot/DodgeZone/DodgeButtonPanel
@onready var _dodge_zone: Control = $SafeRoot/DodgeZone
@onready var _dodge_label: Label = $SafeRoot/DodgeZone/DodgeButtonPanel/DodgeLabel

var _input_adapter: PlayerInputAdapter = null
var _dodge_controller: DodgeController = null
var _interact_button: Button

var _force_visible_for_test: bool = false
var _joystick_touch_index: int = -1
var _dodge_touch_index: int = -1
var _joystick_center: Vector2 = Vector2.ZERO
var _current_move_vector: Vector2 = Vector2.ZERO
var _mouse_dragging_joystick: bool = false
var _last_viewport_size: Vector2 = Vector2.ZERO
var _last_safe_area: Rect2i = Rect2i()


func _ready() -> void:
	_resolve_dependencies()
	_check_cli_preview_flag()
	_refresh_visibility()
	_apply_safe_area_layout()
	_create_interact_button()


func _process(_delta: float) -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	if vp_size != _last_viewport_size or safe_area != _last_safe_area:
		_apply_safe_area_layout()
	_update_dodge_visual()


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventScreenTouch:
		_handle_screen_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event as InputEventScreenDrag)
	elif allow_mouse_preview:
		_handle_mouse_preview(event)


## Enables or disables forced desktop preview without altering default desktop-hidden behavior.
func set_force_visible_for_test(enabled: bool) -> void:
	_force_visible_for_test = enabled
	_refresh_visibility()
	if not visible:
		_reset_joystick()
		_dodge_touch_index = -1


func is_touch_platform_default() -> bool:
	return OS.has_feature("android") or OS.get_name() == "Android"


func is_touch_ui_visible() -> bool:
	return visible


func get_safe_margins_px() -> Dictionary:
	var vp_rect: Rect2 = get_viewport().get_visible_rect()
	var vp_size: Vector2 = vp_rect.size
	var screen_size: Vector2i = DisplayServer.window_get_size()
	var safe_area: Rect2i = DisplayServer.get_display_safe_area()

	var left_inset: float = 0.0
	var right_inset: float = 0.0
	var top_inset: float = 0.0
	var bottom_inset: float = 0.0

	if screen_size.x > 0 and screen_size.y > 0 and safe_area.size.x > 0 and safe_area.size.y > 0:
		var scale_x: float = vp_size.x / float(screen_size.x)
		var scale_y: float = vp_size.y / float(screen_size.y)
		left_inset = maxf(0.0, float(safe_area.position.x) * scale_x)
		top_inset = maxf(0.0, float(safe_area.position.y) * scale_y)
		right_inset = maxf(0.0, float(screen_size.x - (safe_area.position.x + safe_area.size.x)) * scale_x)
		bottom_inset = maxf(0.0, float(screen_size.y - (safe_area.position.y + safe_area.size.y)) * scale_y)

	return {
		"left": left_inset + base_margin,
		"right": right_inset + base_margin,
		"top": top_inset + base_margin,
		"bottom": bottom_inset + base_margin,
	}


func get_joystick_rect() -> Rect2:
	return _joystick_zone.get_global_rect() if _joystick_zone != null else Rect2()


func get_dodge_rect() -> Rect2:
	return _dodge_zone.get_global_rect() if _dodge_zone != null else Rect2()


func _refresh_visibility() -> void:
	visible = is_touch_platform_default() or _force_visible_for_test
	if _interact_button != null:
		_interact_button.visible = visible


func _check_cli_preview_flag() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--touch-ui":
			_force_visible_for_test = true
			allow_mouse_preview = true


func _apply_safe_area_layout() -> void:
	if _root == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	_last_viewport_size = vp_size
	_last_safe_area = DisplayServer.get_display_safe_area()

	var margins: Dictionary = get_safe_margins_px()
	var left_m: float = float(margins["left"])
	var top_m: float = float(margins["top"])
	var right_m: float = float(margins["right"])
	var bottom_m: float = float(margins["bottom"])

	_root.offset_left = left_m
	_root.offset_top = top_m
	_root.offset_right = -right_m
	_root.offset_bottom = -bottom_m

	var safe_size: Vector2 = Vector2(
		maxf(0.0, vp_size.x - left_m - right_m),
		maxf(0.0, vp_size.y - top_m - bottom_m)
	)

	var min_dim: float = minf(vp_size.x, vp_size.y)
	var ui_scale: float = clampf(min_dim / 720.0, 0.75, 1.35)
	var joy_diameter: float = joystick_radius * 2.0 * ui_scale
	var zone_size: float = joy_diameter + 48.0 * ui_scale

	if _joystick_zone != null:
		_joystick_zone.custom_minimum_size = Vector2(zone_size, zone_size)
		_joystick_zone.size = Vector2(zone_size, zone_size)
		_joystick_zone.position = Vector2(0.0, maxf(0.0, safe_size.y - zone_size))

	if _joystick_base != null:
		_joystick_base.size = Vector2(joy_diameter, joy_diameter)
		_joystick_base.position = (Vector2(zone_size, zone_size) - _joystick_base.size) * 0.5
		_joystick_center = _joystick_base.position + _joystick_base.size * 0.5
		_center_knob()

	if _interact_button != null:
		_interact_button.scale = Vector2.ONE * ui_scale
		_interact_button.position = Vector2(maxf(0.0, safe_size.x - 132.0 * ui_scale), maxf(0.0, safe_size.y - 244.0 * ui_scale))
	var dodge_size: float = 112.0 * ui_scale
	if _dodge_zone != null:
		_dodge_zone.custom_minimum_size = Vector2(dodge_size, dodge_size)
		_dodge_zone.size = Vector2(dodge_size, dodge_size)
		_dodge_zone.position = Vector2(
			maxf(0.0, safe_size.x - dodge_size),
			maxf(0.0, safe_size.y - dodge_size)
		)
	if _dodge_button_panel != null:
		_dodge_button_panel.size = Vector2(dodge_size, dodge_size)


func _handle_screen_touch(ev: InputEventScreenTouch) -> void:
	if ev.pressed:
		if _dodge_zone != null and _dodge_zone.get_global_rect().has_point(ev.position) and _dodge_touch_index == -1:
			_dodge_touch_index = ev.index
			_trigger_dodge()
			return

		if _joystick_zone != null and _joystick_zone.get_global_rect().has_point(ev.position) and _joystick_touch_index == -1:
			_joystick_touch_index = ev.index
			_update_joystick_from_global_pos(ev.position)
	else:
		if ev.index == _joystick_touch_index:
			_reset_joystick()
		elif ev.index == _dodge_touch_index:
			_dodge_touch_index = -1


func _handle_screen_drag(ev: InputEventScreenDrag) -> void:
	if ev.index == _joystick_touch_index:
		_update_joystick_from_global_pos(ev.position)


func _handle_mouse_preview(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _dodge_zone != null and _dodge_zone.get_global_rect().has_point(mb.position):
					_trigger_dodge()
				elif _joystick_zone != null and _joystick_zone.get_global_rect().has_point(mb.position):
					_mouse_dragging_joystick = true
					_update_joystick_from_global_pos(mb.position)
			elif _mouse_dragging_joystick:
				_mouse_dragging_joystick = false
				_reset_joystick()
	elif event is InputEventMouseMotion and _mouse_dragging_joystick:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_joystick_from_global_pos(mm.position)


func _update_joystick_from_global_pos(global_pos: Vector2) -> void:
	if _joystick_zone == null or _joystick_base == null:
		return
	var local_in_zone: Vector2 = global_pos - _joystick_zone.global_position
	var delta_vec: Vector2 = local_in_zone - _joystick_center
	var max_radius: float = maxf(_joystick_base.size.x * 0.5, 1.0)
	var clamped_offset: Vector2 = delta_vec
	if clamped_offset.length() > max_radius:
		clamped_offset = clamped_offset.normalized() * max_radius

	if _joystick_knob != null:
		_joystick_knob.position = (_joystick_base.size * 0.5) + clamped_offset - (_joystick_knob.size * 0.5)

	var norm: Vector2 = clamped_offset / max_radius
	if norm.length() < inner_deadzone:
		_current_move_vector = Vector2.ZERO
	else:
		var rescaled_len: float = clampf((norm.length() - inner_deadzone) / maxf(1.0 - inner_deadzone, 0.01), 0.0, 1.0)
		_current_move_vector = norm.normalized() * rescaled_len

	var adapter: PlayerInputAdapter = _get_adapter()
	if adapter != null:
		adapter.set_touch_move_vector(_current_move_vector, true)


func _reset_joystick() -> void:
	_joystick_touch_index = -1
	_current_move_vector = Vector2.ZERO
	_center_knob()
	var adapter: PlayerInputAdapter = _get_adapter()
	if adapter != null:
		adapter.set_touch_move_vector(Vector2.ZERO, false)


func _center_knob() -> void:
	if _joystick_base == null or _joystick_knob == null:
		return
	_joystick_knob.position = (_joystick_base.size - _joystick_knob.size) * 0.5


func _create_interact_button() -> void:
	_interact_button = Button.new()
	_interact_button.name = "InteractButton"
	_interact_button.text = "INTERACT"
	_interact_button.custom_minimum_size = Vector2(116.0, 52.0)
	_interact_button.size = _interact_button.custom_minimum_size
	_interact_button.anchor_left = 0.0
	_interact_button.anchor_top = 0.0
	_interact_button.anchor_right = 0.0
	_interact_button.anchor_bottom = 0.0
	_interact_button.focus_mode = Control.FOCUS_NONE
	_interact_button.pressed.connect(_trigger_interact)
	_root.add_child(_interact_button)
	_interact_button.visible = visible
	_apply_safe_area_layout()


func _trigger_interact() -> void:
	var adapter: PlayerInputAdapter = _get_adapter()
	if adapter != null:
		adapter.trigger_touch_interact()


func _trigger_dodge() -> void:
	var adapter: PlayerInputAdapter = _get_adapter()
	if adapter != null:
		adapter.trigger_touch_dodge()


func _update_dodge_visual() -> void:
	if _dodge_label == null or _dodge_button_panel == null:
		return
	var dc: DodgeController = _get_dodge_controller()
	if dc == null:
		_dodge_label.text = "DODGE"
		return

	if dc.is_dodging():
		_dodge_label.text = "DODGE\n%.2fs" % dc.get_dodge_time_remaining()
		_dodge_button_panel.modulate = Color(0.75, 0.95, 1.0, 0.95)
	elif dc.is_on_cooldown():
		_dodge_label.text = "%.1fs" % dc.get_cooldown_remaining()
		_dodge_button_panel.modulate = Color(0.55, 0.55, 0.62, 0.75)
	else:
		_dodge_label.text = "DODGE"
		_dodge_button_panel.modulate = Color(1.0, 1.0, 1.0, 0.95)


func _resolve_dependencies() -> void:
	if not input_adapter_path.is_empty():
		var node: Node = get_node_or_null(input_adapter_path)
		if node is PlayerInputAdapter:
			_input_adapter = node as PlayerInputAdapter
	if not dodge_controller_path.is_empty():
		var dc_node: Node = get_node_or_null(dodge_controller_path)
		if dc_node is DodgeController:
			_dodge_controller = dc_node as DodgeController


func _get_adapter() -> PlayerInputAdapter:
	if _input_adapter == null:
		_resolve_dependencies()
	return _input_adapter


func _get_dodge_controller() -> DodgeController:
	if _dodge_controller == null:
		_resolve_dependencies()
	return _dodge_controller
