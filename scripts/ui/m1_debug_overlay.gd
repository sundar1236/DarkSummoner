extends CanvasLayer
## Lightweight M1 debug readout for verifying locomotion, input source, camera, dodge, and UI state.

@export var player_path: NodePath
@export var camera_rig_path: NodePath
@export var touch_controls_path: NodePath

@onready var _panel: PanelContainer = $PanelContainer
@onready var _label: Label = $PanelContainer/MarginContainer/DebugLabel

var _player: PlayerController = null
var _camera_rig: FollowCamera = null
var _touch_controls: TouchControls = null


func _ready() -> void:
	_resolve_nodes()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			if key_ev.keycode == KEY_F3 and _panel != null:
				_panel.visible = not _panel.visible
			elif key_ev.keycode == KEY_F2 and _touch_controls != null:
				var next_state: bool = not _touch_controls.is_touch_ui_visible()
				_touch_controls.allow_mouse_preview = next_state
				_touch_controls.set_force_visible_for_test(next_state)


func _process(_delta: float) -> void:
	if _label == null or not _panel.visible:
		return

	if _player == null:
		_resolve_nodes()
		if _player == null:
			return

	var adapter: PlayerInputAdapter = _player.get_input_adapter()
	var dodge: DodgeController = _player.get_dodge_controller()
	var move_vec: Vector2 = adapter.get_move_vector() if adapter != null else Vector2.ZERO
	var vp_size: Vector2 = get_viewport().get_visible_rect().size

	var cam_info: String = "N/A"
	if _camera_rig != null:
		cam_info = "Pitch %.1f° | Smooth %.2fs | Dist %.2fm | Occl=%s" % [
			_camera_rig.pitch_degrees,
			_camera_rig.follow_smooth_time,
			_camera_rig.get_effective_distance(),
			str(_camera_rig.is_occluded()),
		]

	var touch_vis: bool = _touch_controls.is_touch_ui_visible() if _touch_controls != null else false

	_label.text = (
		"M1 Locomotion & Camera Debug (F2: Touch Preview | F3: Hide)\n"
		+ "Pos: (%.2f, %.2f, %.2f) | Floor: %s\n"
		+ "Speed: %.2f m/s | VelXZ: (%.2f, %.2f)\n"
		+ "Input: %s (last: %s) | Vec: (%.2f, %.2f)\n"
		+ "Dodge: %s | CD: %.2fs | Protected: %s (%.2fs)\n"
		+ "Camera: %s\n"
		+ "Viewport: %.0fx%.0f (%s) | TouchUI: %s"
	) % [
		_player.global_position.x,
		_player.global_position.y,
		_player.global_position.z,
		str(_player.is_on_floor()),
		_player.get_horizontal_speed(),
		_player.velocity.x,
		_player.velocity.z,
		adapter.get_active_input_source() if adapter != null else "none",
		adapter.get_last_input_source() if adapter != null else "none",
		move_vec.x,
		move_vec.y,
		dodge.get_state_name() if dodge != null else "N/A",
		dodge.get_cooldown_remaining() if dodge != null else 0.0,
		str(dodge.is_protected_window_active()) if dodge != null else "false",
		dodge.get_protected_window_remaining() if dodge != null else 0.0,
		cam_info,
		vp_size.x,
		vp_size.y,
		"Landscape" if vp_size.x > vp_size.y else "Portrait",
		str(touch_vis),
	]


func _resolve_nodes() -> void:
	if not player_path.is_empty():
		var p: Node = get_node_or_null(player_path)
		if p is PlayerController:
			_player = p as PlayerController
	if not camera_rig_path.is_empty():
		var c: Node = get_node_or_null(camera_rig_path)
		if c is FollowCamera:
			_camera_rig = c as FollowCamera
	if not touch_controls_path.is_empty():
		var t: Node = get_node_or_null(touch_controls_path)
		if t is TouchControls:
			_touch_controls = t as TouchControls
