extends SceneTree
## M6-002A scene composition and checkpoint bootstrap tests.

const SCENE_PATH := "res://scenes/campaign/ashenbrook_slice.tscn"
const TEST_SAVE_PATH := "user://m6_002a_ashenbrook_test.json"

var passed := 0
var failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_cleanup_save()
	var packed := load(SCENE_PATH) as PackedScene
	_check(packed != null, "Ashenbrook slice PackedScene loads")
	if packed == null:
		_finish()
		return
	var fixture := packed.instantiate() as Node3D
	_check(fixture != null, "Ashenbrook slice instantiates as Node3D")
	if fixture == null:
		_finish()
		return
	_check(fixture.get_node_or_null("Player") is PlayerController, "Reusable PlayerController is composed")
	_check(fixture.get_node_or_null("FollowCamera") is FollowCamera, "FollowCamera is composed")
	_check(fixture.get_node_or_null("PlayerInputAdapter") is PlayerInputAdapter, "Central input adapter is composed")
	_check(fixture.get_node_or_null("TouchControls") is TouchControls, "TouchControls are composed")
	var marker := fixture.get_node_or_null("CheckpointAshenbrookEntry") as CheckpointSpawnMarker
	_check(marker != null, "Ashenbrook entry checkpoint marker is authored")
	if marker != null:
		_check(marker.checkpoint_id == &"ashenbrook_entry", "Checkpoint uses stable Ashenbrook identity")
		_check(marker.spawn_id == &"entry", "Checkpoint uses stable entry spawn identity")
	_check(fixture.get_node_or_null("Ground/CollisionShape3D") is CollisionShape3D, "Connected route has a collidable ground plane")
	_check(fixture.get_node_or_null("BoundaryNorth/CollisionShape3D") is CollisionShape3D, "North boundary collision exists")
	_check(fixture.get_node_or_null("BoundarySouth/CollisionShape3D") is CollisionShape3D, "South boundary collision exists")
	_check(fixture.get_node_or_null("BoundaryWest/CollisionShape3D") is CollisionShape3D, "West boundary collision exists")
	_check(fixture.get_node_or_null("BoundaryEast/CollisionShape3D") is CollisionShape3D, "East boundary collision exists")
	var west_boundary := fixture.get_node_or_null("BoundaryWest/CollisionShape3D") as CollisionShape3D
	var east_boundary := fixture.get_node_or_null("BoundaryEast/CollisionShape3D") as CollisionShape3D
	_check(west_boundary != null and west_boundary.shape is BoxShape3D, "West perimeter uses a box collision shape")
	_check(east_boundary != null and east_boundary.shape is BoxShape3D, "East perimeter uses a box collision shape")
	if west_boundary != null and east_boundary != null and west_boundary.shape is BoxShape3D and east_boundary.shape is BoxShape3D:
		var west_size := (west_boundary.shape as BoxShape3D).size
		var east_size := (east_boundary.shape as BoxShape3D).size
		_check(west_size == Vector3(1, 2, 76) and east_size == west_size, "Both side boundaries cover the complete 76m route length")
		_check(east_boundary.rotation.is_zero_approx(), "East side boundary uses the same unrotated axis-aligned collider as west")
	_check(fixture.get_node_or_null("MainTrail") is MeshInstance3D, "Main trail visual links settlement and woodland route")
	_check(fixture.get_node_or_null("SettlementPlaza") is MeshInstance3D, "Settlement plaza visual exists")
	fixture.free()

	var runtime := root.get_node_or_null("CampaignRuntime") as CampaignRuntimeController
	_check(runtime != null, "CampaignRuntime autoload is present")
	if runtime == null:
		_finish()
		return
	runtime.set_save_path_for_testing(TEST_SAVE_PATH)
	# Re-arm the isolated bootstrap so the test is independent of the project main-scene autoload order.
	runtime._campaign_initialized = false
	runtime._load_blocked = false
	var transition := change_scene_to_file(SCENE_PATH)
	_check(transition == OK, "Ashenbrook campaign scene transition starts")
	await scene_changed
	await process_frame
	await process_frame
	var active_marker := current_scene.get_node_or_null("CheckpointAshenbrookEntry") as CheckpointSpawnMarker
	var player := current_scene.get_node_or_null("Player") as PlayerController
	_check(player != null, "Campaign scene binds the player")
	_check(active_marker != null, "Campaign scene registers its authored spawn marker")
	if active_marker != null:
		_check(runtime.get_checkpoint_manager().last_checkpoint_id == &"ashenbrook_entry", "New Ashenbrook campaign activates the Ashenbrook entry checkpoint")
		_check(runtime.get_checkpoint_manager().last_scene_path == SCENE_PATH, "Saved checkpoint targets the Ashenbrook scene")
		_check(runtime.get_checkpoint_manager().last_spawn_id == &"entry", "Saved checkpoint uses the entry spawn")
		_check(runtime.get_checkpoint_manager().has_last_spawn_marker(), "Active checkpoint resolves its current scene marker")
	if player != null and active_marker != null:
		_check(player.global_position.distance_to(active_marker.global_position) < 0.1, "Player starts at the authored entry checkpoint")
	_cleanup_save()
	_finish()


func _cleanup_save() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH + suffix))


func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M6-002A PASS] ", message)
	else:
		failed += 1
		printerr("[M6-002A FAIL] ", message)


func _finish() -> void:
	_cleanup_save()
	print("[M6-002A] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
