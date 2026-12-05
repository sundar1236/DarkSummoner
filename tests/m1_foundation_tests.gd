extends SceneTree
## Automated integration and behavioral test suite for M1-001.
## Exercises the real m1_test_arena.tscn, PlayerController, FollowCamera, DodgeController,
## PlayerInputAdapter, and TouchControls across physics ticks and simulated inputs.

const ARENA_SCENE_PATH: String = "res://scenes/arenas/m1_test_arena.tscn"

var _failures: Array[String] = []
var _passed: int = 0


func _init() -> void:
	call_deferred("_run_all_tests")


func _run_all_tests() -> void:
	print("[M1Tests] Starting M1-001 verification suite...")

	var packed: PackedScene = load(ARENA_SCENE_PATH) as PackedScene
	_assert_true(packed != null, "Arena scene loads cleanly")
	if packed == null:
		_finish()
		return

	var arena: Node3D = packed.instantiate() as Node3D
	_assert_true(arena != null, "Arena scene instantiates as Node3D")
	get_root().add_child(arena)
	await _step_physics(2)

	var player: PlayerController = arena.get_node_or_null("Player") as PlayerController
	var camera_rig: FollowCamera = arena.get_node_or_null("FollowCamera") as FollowCamera
	var adapter: PlayerInputAdapter = arena.get_node_or_null("PlayerInputAdapter") as PlayerInputAdapter
	var touch_ui: TouchControls = arena.get_node_or_null("TouchControls") as TouchControls
	var dodge: DodgeController = player.get_dodge_controller() if player != null else null

	_assert_true(player != null, "PlayerController node present")
	_assert_true(camera_rig != null, "FollowCamera node present")
	_assert_true(adapter != null, "PlayerInputAdapter node present")
	_assert_true(touch_ui != null, "TouchControls node present")
	_assert_true(dodge != null, "DodgeController node present")

	# 1. InputMap contract
	for action_name in [&"move_left", &"move_right", &"move_up", &"move_down", &"dodge"]:
		_assert_true(InputMap.has_action(action_name), "InputMap contains action '%s'" % action_name)

	# 2. Desktop touch UI hidden by default; landscape viewport & safe layout
	if not touch_ui.is_touch_platform_default():
		_assert_true(not touch_ui.is_touch_ui_visible(), "TouchControls hidden by default on desktop")
	touch_ui.set_force_visible_for_test(true)
	await _step_physics(1)
	_assert_true(touch_ui.is_touch_ui_visible(), "TouchControls visible when test override enabled")
	var joy_rect: Rect2 = touch_ui.get_joystick_rect()
	var dodge_rect: Rect2 = touch_ui.get_dodge_rect()
	_assert_true(joy_rect.position.x < dodge_rect.position.x, "Virtual joystick is on left and dodge button on right")

	# Exercise real screen touch & drag events on TouchControls
	await process_frame
	joy_rect = touch_ui.get_joystick_rect()
	dodge_rect = touch_ui.get_dodge_rect()
	_assert_true(joy_rect.position.x < dodge_rect.position.x, "Safe-area layout places joystick left of dodge button")
	var joy_center: Vector2 = joy_rect.position + joy_rect.size * 0.5
	_send_screen_touch(touch_ui, 0, true, joy_center)
	_send_screen_drag(touch_ui, 0, joy_center + Vector2(150.0, -150.0))
	await process_frame
	await _step_physics(2)
	_assert_true(adapter.get_active_input_source() == PlayerInputAdapter.SOURCE_TOUCH, "Screen drag activates SOURCE_TOUCH")
	_assert_true(absf(adapter.get_move_vector().length() - 1.0) < 0.02, "Touch joystick diagonal drag is normalized to 1.0")
	# Also verify simultaneous multi-touch dodge tap while holding joystick
	var dodge_center: Vector2 = dodge_rect.position + dodge_rect.size * 0.5
	_send_screen_touch(touch_ui, 1, true, dodge_center)
	await process_frame
	await _step_physics(2)
	_assert_true(dodge.is_dodging(), "Multi-touch dodge button triggers dodge while joystick held")
	_send_screen_touch(touch_ui, 1, false, dodge_center)
	_send_screen_touch(touch_ui, 0, false, joy_center)
	await _step_physics(145) # Wait out dodge + 2.0s cooldown before later dodge tests

	touch_ui.set_force_visible_for_test(false)
	await _step_physics(1)
	if not touch_ui.is_touch_platform_default():
		_assert_true(not touch_ui.is_touch_ui_visible(), "TouchControls hidden again after disabling preview")

	# 3. Keyboard & Gamepad InputEvent parity via InputMap
	_reset_player(player, camera_rig, Vector3(0.0, 0.0, 0.0))
	_send_key(KEY_W, true)
	_send_key(KEY_D, true)
	await _step_physics(2)
	_assert_true(adapter.get_active_input_source() == PlayerInputAdapter.SOURCE_KEYBOARD, "WASD activates SOURCE_KEYBOARD")
	_assert_true(absf(adapter.get_move_vector().length() - 1.0) < 0.01, "Keyboard diagonal W+D input is normalized")
	_send_key(KEY_W, false)
	_send_key(KEY_D, false)
	await _step_physics(2)

	_send_joy_axis(JOY_AXIS_LEFT_X, 0.8)
	_send_joy_axis(JOY_AXIS_LEFT_Y, -0.8)
	await _step_physics(2)
	_assert_true(adapter.get_active_input_source() == PlayerInputAdapter.SOURCE_GAMEPAD, "Gamepad left stick activates SOURCE_GAMEPAD")
	_assert_true(absf(adapter.get_move_vector().length() - 1.0) < 0.01, "Gamepad diagonal stick input is clamped/normalized")
	_send_joy_axis(JOY_AXIS_LEFT_X, 0.0)
	_send_joy_axis(JOY_AXIS_LEFT_Y, 0.0)
	await _step_physics(20)

	# 4. Camera config and framing
	_assert_true(is_equal_approx(camera_rig.pitch_degrees, 52.5), "Camera pitch is 52.5 degrees")
	_assert_true(is_equal_approx(camera_rig.follow_smooth_time, 0.16), "Camera follow smooth time is 0.16s")
	var cam: Camera3D = camera_rig.get_camera()
	_assert_true(cam != null and cam.current, "FollowCamera Camera3D is current")
	_assert_true(is_equal_approx(cam.global_rotation_degrees.x, -52.5), "Camera3D actual pitch equals -52.5 deg")
	_assert_true(is_equal_approx(cam.global_rotation_degrees.y, 0.0), "Camera3D yaw fixed at 0.0 deg")

	# 5. Camera-relative 360-degree direction & diagonal normalization
	var dir_up: Vector3 = player.compute_camera_relative_direction(Vector2(0.0, -1.0))
	_assert_true(dir_up.is_equal_approx(Vector3.FORWARD), "Input up maps to camera forward (-Z)")
	var dir_diag: Vector3 = player.compute_camera_relative_direction(Vector2(1.0, -1.0))
	_assert_true(absf(dir_diag.length() - 1.0) < 0.001, "Diagonal movement direction is normalized to 1.0")
	var dir_angle: Vector3 = player.compute_camera_relative_direction(Vector2(0.5, -0.8660254))
	_assert_true(absf(dir_angle.length() - 1.0) < 0.001, "Arbitrary 360-degree input preserves unit magnitude")

	# 6. Acceleration, speed cap on diagonal, and deceleration to stop
	_reset_player(player, camera_rig, Vector3(0.0, 0.0, 0.0))
	adapter.set_test_override(true, Vector2(1.0, -1.0))
	await _step_physics(30)
	var diag_speed: float = player.get_horizontal_speed()
	_assert_true(absf(diag_speed - 5.0) < 0.15, "Diagonal input caps at 5.0 m/s (got %.3f)" % diag_speed)

	adapter.set_test_override(true, Vector2.ZERO)
	await _step_physics(25)
	var stop_speed: float = player.get_horizontal_speed()
	_assert_true(stop_speed < 0.05, "Player decelerates cleanly to stop on input release (got %.4f)" % stop_speed)

	# 7. Collision-safe movement against static obstacle (ObstaclePillarNW at (-6, 1.5, -5), size 2x3x2)
	_reset_player(player, camera_rig, Vector3(-6.0, 0.0, -1.5))
	adapter.set_test_override(true, Vector2(0.0, -1.0))
	await _step_physics(45)
	_assert_true(player.global_position.z > -4.0 + 0.35, "Player collides with ObstaclePillarNW without passing through (z=%.3f)" % player.global_position.z)
	adapter.set_test_override(true, Vector2.ZERO)
	await _step_physics(15)

	# 8. Ramp & elevated platform traversal (WestRamp x=4.5..9.0, z=-8.0 -> ElevatedPlatform y=1.5)
	_reset_player(player, camera_rig, Vector3(3.5, 0.0, -8.0))
	adapter.set_test_override(true, Vector2(1.0, 0.0))
	await _step_physics(90)
	_assert_true(player.is_on_floor(), "Player stays grounded on elevated platform/ramp")
	_assert_true(player.global_position.y > 1.35, "Player climbs WestRamp onto ElevatedPlatform (y=%.3f)" % player.global_position.y)
	adapter.set_test_override(true, Vector2.ZERO)
	await _step_physics(15)

	# 9. Camera anti-clipping behind TallOcclusionWall at (0, 3, 6.5)
	_reset_player(player, camera_rig, Vector3(0.0, 0.0, 2.5))
	await _step_physics(10)
	_assert_true(camera_rig.is_occluded(), "Camera detects TallOcclusionWall occlusion")
	_assert_true(camera_rig.get_effective_distance() < camera_rig.follow_distance - 0.5, "Camera pulls closer to prevent wall clipping (dist=%.2f)" % camera_rig.get_effective_distance())

	# 10. Dodge duration, travel, protected-window, cooldown, and collision safety
	_reset_player(player, camera_rig, Vector3(0.0, 0.0, -10.0))
	var sig_counts: Dictionary = {
		"dodge_started": 0,
		"dodge_ended": 0,
		"prot_started": 0,
		"prot_ended": 0,
	}
	dodge.dodge_started.connect(func(_d: Vector3) -> void: sig_counts["dodge_started"] += 1)
	dodge.dodge_ended.connect(func() -> void: sig_counts["dodge_ended"] += 1)
	dodge.protected_window_started.connect(func(_dur: float) -> void: sig_counts["prot_started"] += 1)
	dodge.protected_window_ended.connect(func() -> void: sig_counts["prot_ended"] += 1)

	var start_pos: Vector3 = player.global_position
	adapter.set_test_override(true, Vector2(1.0, 0.0))
	adapter.trigger_test_dodge()
	await _step_physics(2) # Wait until at least 1 _physics_process tick executes
	adapter.set_test_override(true, Vector2.ZERO)
	_assert_true(dodge.is_dodging(), "Dodge transitions to DODGING on trigger")
	_assert_true(dodge.is_protected_window_active(), "Protected window is active at dodge start")
	_assert_true(not dodge.try_start_dodge(Vector3.RIGHT), "Cannot restart dodge while already DODGING")

	# Wait until 0.15s total (7 more ticks -> ~8 ticks = 0.133s < 0.18s)
	await _step_physics(7)
	_assert_true(dodge.is_dodging() and dodge.is_protected_window_active(), "Protected window remains active mid-window")

	# Wait past 0.18s (5 more ticks -> ~13 ticks = 0.217s > 0.18s, < 0.30s)
	await _step_physics(5)
	_assert_true(dodge.is_dodging() and not dodge.is_protected_window_active(), "Protected window expires at ~0.18s while dodge continues")

	# Wait past 0.30s (7 more ticks -> ~20 ticks = 0.333s > 0.30s)
	await _step_physics(7)
	var dodge_travel: float = (player.global_position - start_pos).length()
	_assert_true(dodge.is_on_cooldown(), "Dodge enters COOLDOWN after 0.30s (state=%s)" % dodge.get_state_name())
	_assert_true(absf(dodge_travel - 2.5) < 0.10, "Unobstructed dodge travels ~2.5m (got %.3fm)" % dodge_travel)
	_assert_true(not dodge.try_start_dodge(Vector3.RIGHT), "Cannot dodge during cooldown")
	_assert_true(
		sig_counts["dodge_started"] == 1 and sig_counts["dodge_ended"] == 1,
		"Dodge start/end signals fired once (start=%d end=%d)" % [sig_counts["dodge_started"], sig_counts["dodge_ended"]]
	)
	_assert_true(
		sig_counts["prot_started"] == 1 and sig_counts["prot_ended"] == 1,
		"Protected window start/end signals fired once (start=%d end=%d)" % [sig_counts["prot_started"], sig_counts["prot_ended"]]
	)

	# Step through 2.0s cooldown (125 ticks) -> READY again
	await _step_physics(125)
	_assert_true(dodge.is_dodge_available(), "Dodge becomes READY again after 2.0s cooldown")

	# Collision-safe dodge directly into WallNorth (z = -20.0)
	_reset_player(player, camera_rig, Vector3(0.0, 0.0, -19.2))
	adapter.set_test_override(true, Vector2(0.0, -1.0))
	adapter.trigger_test_dodge()
	await _step_physics(22)
	_assert_true(player.global_position.z > -20.0 + 0.35, "Dodge into WallNorth stops collision-safely (z=%.3f)" % player.global_position.z)

	adapter.set_test_override(false)
	arena.queue_free()
	_finish()


func _reset_player(player: PlayerController, camera_rig: FollowCamera, pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	camera_rig.snap_to_target()


func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame


func _send_key(keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _send_joy_axis(axis: JoyAxis, value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	Input.parse_input_event(ev)


func _send_screen_touch(touch_ui: TouchControls, index: int, pressed: bool, pos: Vector2) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.pressed = pressed
	ev.position = pos
	if DisplayServer.window_get_size() == Vector2i.ZERO:
		touch_ui._input(ev)
	else:
		Input.parse_input_event(ev)


func _send_screen_drag(touch_ui: TouchControls, index: int, pos: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = pos
	if DisplayServer.window_get_size() == Vector2i.ZERO:
		touch_ui._input(ev)
	else:
		Input.parse_input_event(ev)


func _assert_true(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  [PASS] ", label)
	else:
		_failures.append(label)
		printerr("  [FAIL] ", label)


func _finish() -> void:
	print("[M1Tests] Summary: passed=", _passed, " failed=", _failures.size())
	if _failures.size() > 0:
		quit(1)
	else:
		quit(0)
