extends Node3D
## M2 combat test composition. M1 arena remains the untouched regression scene.

@onready var _player: PlayerController = $Player
@onready var _camera: FollowCamera = $FollowCamera
@onready var _adapter: PlayerInputAdapter = $PlayerInputAdapter
@onready var _touch: TouchControls = $TouchControls


func _ready() -> void:
	_player.set_input_adapter(_adapter)
	_player.set_camera_rig(_camera)
	_camera.set_target(_player)
	_touch.input_adapter_path = _touch.get_path_to(_adapter)
	_touch.dodge_controller_path = _touch.get_path_to(_player.get_dodge_controller())
