extends Node3D
## Minimal M0 foundation 3D verification scene script.
## Confirms Godot 4.7.2 startup, Mobile renderer, landscape viewport, and 3D frame loop.

var _frame_count: int = 0
var _summary_printed: bool = false


func _ready() -> void:
	var version_info: Dictionary = Engine.get_version_info()
	var version_str: String = str(version_info.get("string", "unknown"))
	var rendering_method_cfg: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	var rendering_method_runtime: String = RenderingServer.get_current_rendering_method()
	var adapter_name: String = RenderingServer.get_video_adapter_name()
	var adapter_api: String = RenderingServer.get_video_adapter_api_version()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var orientation_cfg: int = int(ProjectSettings.get_setting("display/window/handheld/orientation"))
	var is_landscape: bool = viewport_size.x > viewport_size.y

	print("[M0Test3D] Engine=", version_str)
	print("[M0Test3D] RendererConfig=", rendering_method_cfg, " Runtime=", rendering_method_runtime)
	print("[M0Test3D] Adapter=", adapter_name, " API=", adapter_api)
	print("[M0Test3D] Viewport=", viewport_size, " Landscape=", is_landscape, " HandheldOrientation=", orientation_cfg)


func _process(_delta: float) -> void:
	_frame_count += 1
	if not _summary_printed and _frame_count >= 5:
		_summary_printed = true
		print("[M0Test3D] RenderedFrames=", _frame_count)
