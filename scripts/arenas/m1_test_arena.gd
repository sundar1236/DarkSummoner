extends Node3D
## M1 greybox test arena coordinator.
## Wires the reusable player, follow camera, centralized input adapter, touch controls, and debug readout.

@onready var _input_adapter: PlayerInputAdapter = $PlayerInputAdapter
@onready var _player: PlayerController = $Player
@onready var _camera_rig: FollowCamera = $FollowCamera
@onready var _touch_controls: TouchControls = $TouchControls


func _ready() -> void:
	if _player != null:
		_player.set_input_adapter(_input_adapter)
		_player.set_camera_rig(_camera_rig)
	if _camera_rig != null and _player != null:
		_camera_rig.set_target(_player)
	if _touch_controls != null and _player != null:
		_touch_controls.input_adapter_path = _touch_controls.get_path_to(_input_adapter)
		_touch_controls.dodge_controller_path = _touch_controls.get_path_to(_player.get_dodge_controller())
