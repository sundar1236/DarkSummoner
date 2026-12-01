class_name SafeAreaHelper
extends RefCounted

# Provides responsive Safe Area Insets for modern mobile displays (notches, hole-punches, home indicator pill).
# Uses DisplayServer.get_display_safe_area() when running on mobile, and maps hardware cutouts into the
# expanded canvas coordinate space without distorting aspect ratio.

static func compute_safe_margins(win_size: Vector2i, safe_area: Rect2i, viewport_size: Vector2, is_mobile: bool = false) -> Dictionary:
	var vp_w := maxf(1.0, viewport_size.x)
	var vp_h := maxf(1.0, viewport_size.y)
	var top := 0.0
	var bottom := 0.0
	var left := 0.0
	var right := 0.0

	var has_cutout := (
		win_size.x > 0 and win_size.y > 0 and
		safe_area.size.x > 0 and safe_area.size.y > 0 and
		(safe_area.position.y > 0 or safe_area.size.y < win_size.y or safe_area.position.x > 0 or safe_area.size.x < win_size.x)
	)
	if has_cutout:
		var scale_x := vp_w / float(win_size.x)
		var scale_y := vp_h / float(win_size.y)
		top = float(maxi(0, safe_area.position.y)) * scale_y
		bottom = float(maxi(0, win_size.y - (safe_area.position.y + safe_area.size.y))) * scale_y
		left = float(maxi(0, safe_area.position.x)) * scale_x
		right = float(maxi(0, win_size.x - (safe_area.position.x + safe_area.size.x))) * scale_x

	# Mobile devices keep generous status-bar and gesture-pill minimums; desktop/short windows stay compact.
	var min_top := 44.0 if (is_mobile or has_cutout) else clampf(vp_h * 0.018, 10.0, 26.0)
	var min_bottom := 24.0 if (is_mobile or has_cutout) else clampf(vp_h * 0.014, 10.0, 20.0)
	var min_side := clampf(vp_w * 0.018, 10.0, 16.0)

	return {
		"top": maxf(top, min_top),
		"bottom": maxf(bottom, min_bottom),
		"left": maxf(left, min_side),
		"right": maxf(right, min_side)
	}

static func get_safe_margins(viewport_size: Vector2 = Vector2.ZERO) -> Dictionary:
	var vp := viewport_size
	if vp.x <= 0.0 or vp.y <= 0.0:
		var tree := Engine.get_main_loop() as SceneTree
		if tree and tree.root:
			vp = tree.root.get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(720.0, 1280.0)
	var win_size := DisplayServer.window_get_size()
	var safe_area := DisplayServer.get_display_safe_area()
	var is_mobile := OS.has_feature("android") or OS.has_feature("ios")
	return compute_safe_margins(win_size, safe_area, vp, is_mobile)

## Allows touch/mouse drags inside a ScrollContainer to bubble past non-interactive
## child panels, icons, labels, and progress bars without blocking buttons or text inputs.
static func enable_touch_scroll_passthrough(root: Node) -> void:
	if root == null:
		return
	for child in root.get_children():
		if child is Control:
			var ctrl := child as Control
			if not (ctrl is BaseButton or ctrl is LineEdit or ctrl is TextEdit or (ctrl is Range and not (ctrl is ProgressBar)) or ctrl is ScrollBar):
				if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
					ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
			enable_touch_scroll_passthrough(ctrl)
		else:
			enable_touch_scroll_passthrough(child)
