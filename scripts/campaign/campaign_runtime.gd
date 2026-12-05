class_name CampaignRuntimeController
extends Node
## Persistent campaign orchestration for save restore and checkpoint death recovery.
## Add checkpoint definitions here as new campaign scenes are authored.
const INITIAL_CHECKPOINT_ID: StringName = &"m2_arena_start"
const INITIAL_CHECKPOINT_SCENE := "res://scenes/arenas/m2_combat_arena.tscn"
const INITIAL_CHECKPOINT_SPAWN: StringName = &"start"
const ASHENBROOK_CHECKPOINT_ID: StringName = &"ashenbrook_entry"
const ASHENBROOK_CHECKPOINT_SCENE := "res://scenes/campaign/ashenbrook_slice.tscn"
const ASHENBROOK_CHECKPOINT_SPAWN: StringName = &"entry"

var mission_definitions: Array[MissionDefinition] = []
var _save_path_override := ""
var _save_manager: SaveManager
var _mission_manager: MissionManager
var _checkpoint_manager: CheckpointManager
var _player: PlayerController
var _health: HealthComponent
var _campaign_initialized := false
var _mission_registry_registered := false
var _recovery_in_progress := false
var _load_blocked := false

func _ready() -> void:
	_save_manager = SaveManager.new()
	_save_manager.name = "SaveManager"
	add_child(_save_manager)
	_mission_manager = MissionManager.new()
	_mission_manager.name = "MissionManager"
	add_child(_mission_manager)
	_checkpoint_manager = CheckpointManager.new()
	_checkpoint_manager.name = "CheckpointManager"
	add_child(_checkpoint_manager)
	if not get_tree().node_added.is_connected(_on_runtime_node_added):
		get_tree().node_added.connect(_on_runtime_node_added)
	if not get_tree().scene_changed.is_connected(_on_scene_changed):
		get_tree().scene_changed.connect(_on_scene_changed)
	call_deferred("_on_scene_changed")

## Allows isolated runtime tests to use a disposable save path before the first scene binds.
func set_save_path_for_testing(path: String) -> void:
	if path.strip_edges().is_empty():
		return
	_save_path_override = path
	if _save_manager != null:
		_save_manager.save_path = path

## Supplies authored mission resources before the first gameplay scene is bound.
func set_mission_definitions(definitions: Array[MissionDefinition]) -> bool:
	if _mission_registry_registered:
		return false
	mission_definitions = definitions.duplicate()
	return true

func get_mission_manager() -> MissionManager:
	return _mission_manager

func get_checkpoint_manager() -> CheckpointManager:
	return _checkpoint_manager

## SceneTree.scene_changed emits no arguments; always resolve the current scene here.
func _on_scene_changed() -> void:
	_bind_current_scene()

func _bind_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var player_node := get_tree().get_first_node_in_group("players")
	if not player_node is PlayerController:
		return
	_player = player_node as PlayerController
	var progression := _player.get_node_or_null("CharacterProgression") as CharacterProgression
	var occupation := _player.get_node_or_null("OccupationController") as OccupationController
	var mastery := _player.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
	_health = _player.get_node_or_null("HealthComponent") as HealthComponent
	if progression == null or occupation == null or mastery == null or _health == null:
		push_error("CampaignRuntime: Player campaign components are incomplete.")
		return
	if _save_path_override != "":
		_save_manager.save_path = _save_path_override
	_save_manager.configure(progression, occupation, mastery, _mission_manager, _checkpoint_manager)
	_mission_manager.configure(progression, _save_manager)
	if not _mission_registry_registered:
		if not _mission_manager.register_missions(mission_definitions):
			push_error("CampaignRuntime: Authored mission registry failed validation.")
			return
		_mission_registry_registered = true
	var m2_checkpoint := CheckpointDefinition.new()
	m2_checkpoint.checkpoint_id = INITIAL_CHECKPOINT_ID
	m2_checkpoint.scene_path = INITIAL_CHECKPOINT_SCENE
	m2_checkpoint.spawn_id = INITIAL_CHECKPOINT_SPAWN
	var ashenbrook_checkpoint := CheckpointDefinition.new()
	ashenbrook_checkpoint.checkpoint_id = ASHENBROOK_CHECKPOINT_ID
	ashenbrook_checkpoint.scene_path = ASHENBROOK_CHECKPOINT_SCENE
	ashenbrook_checkpoint.spawn_id = ASHENBROOK_CHECKPOINT_SPAWN
	var definitions: Array[CheckpointDefinition] = [m2_checkpoint, ashenbrook_checkpoint]
	if not _checkpoint_manager.register_checkpoints(definitions):
		push_error("CampaignRuntime: Checkpoint definitions failed validation.")
		return
	_checkpoint_manager.configure(_save_manager)
	for marker_node in get_tree().get_nodes_in_group("checkpoint_spawn_markers"):
		if marker_node is CheckpointSpawnMarker:
			var marker := marker_node as CheckpointSpawnMarker
			_checkpoint_manager.register_spawn_marker(marker.checkpoint_id, marker.spawn_id, marker)
	# Bind enemies that were already in the scene before CampaignRuntime finished binding.
	for enemy_node in get_tree().get_nodes_in_group("enemies"):
		_bind_enemy_defeat_events(enemy_node)
	if not _health.died.is_connected(_on_player_died):
		_health.died.connect(_on_player_died)
	var interaction_controller := _player.get_node_or_null("InteractionController") as PlayerInteractionController
	if interaction_controller != null and not interaction_controller.interaction_committed.is_connected(_on_player_interaction_committed):
		interaction_controller.interaction_committed.connect(_on_player_interaction_committed)
	if not _player.tree_exiting.is_connected(_on_player_tree_exiting):
		_player.tree_exiting.connect(_on_player_tree_exiting)
	if not _campaign_initialized:
		_initialize_campaign(scene.scene_file_path)
		return
	if _recovery_in_progress or _checkpoint_manager.last_scene_path == scene.scene_file_path:
		_apply_last_checkpoint()

## SceneTree.node_added also catches enemies spawned after the current scene is bound.
func _on_runtime_node_added(node: Node) -> void:
	_bind_enemy_defeat_events(node)

func _bind_enemy_defeat_events(node: Node) -> void:
	if not node is EnemyController:
		return
	var enemy := node as EnemyController
	if not enemy.defeat_event_committed.is_connected(_on_enemy_defeat_event_committed):
		enemy.defeat_event_committed.connect(_on_enemy_defeat_event_committed)

func _on_enemy_defeat_event_committed(event_id: StringName, objective_type: int, target_id: StringName) -> void:
	if _mission_manager != null:
		_mission_manager.record_objective_event_once(event_id, objective_type, target_id)

func _on_player_interaction_committed(event_id: StringName, objective_type: int, target_id: StringName) -> void:
	if _mission_manager != null:
		_mission_manager.record_objective_event_once(event_id, objective_type, target_id)

func _initial_checkpoint_for_scene(scene_path: String) -> StringName:
	return ASHENBROOK_CHECKPOINT_ID if scene_path == ASHENBROOK_CHECKPOINT_SCENE else INITIAL_CHECKPOINT_ID

func _initialize_campaign(current_scene_path: String) -> void:
	var initial_checkpoint_id := _initial_checkpoint_for_scene(current_scene_path)
	var save_exists := FileAccess.file_exists(_save_manager.save_path) or FileAccess.file_exists(_save_manager.save_path + SaveManager.BACKUP_SUFFIX)
	if _save_manager.load_campaign():
		_campaign_initialized = true
		if _checkpoint_manager.last_checkpoint_id == &"":
			_checkpoint_manager.activate_checkpoint(initial_checkpoint_id)
		if _checkpoint_manager.last_scene_path != current_scene_path:
			_recovery_in_progress = true
			call_deferred("_route_to_saved_checkpoint_scene")
			return
		_apply_last_checkpoint()
		return
	if save_exists:
		_load_blocked = true
		push_error("CampaignRuntime: Existing campaign save is invalid; refusing to overwrite it with a new campaign.")
		return
	_campaign_initialized = true
	if not _checkpoint_manager.activate_checkpoint(initial_checkpoint_id):
		push_error("CampaignRuntime: Could not create the initial campaign checkpoint.")
		return
	_apply_last_checkpoint()

func _route_to_saved_checkpoint_scene() -> void:
	if _checkpoint_manager.last_scene_path == "":
		_recovery_in_progress = false
		return
	var error := get_tree().change_scene_to_file(_checkpoint_manager.last_scene_path)
	if error != OK:
		_recovery_in_progress = false
		push_error("CampaignRuntime: Could not route to the saved checkpoint scene (error %s)." % error)

## Capture player-owned ledgers before change_scene_to_file frees the outgoing tree.
func _on_player_tree_exiting() -> void:
	if _save_manager != null:
		_save_manager.capture_player_state_for_transition()

func _on_player_died(_source: Node) -> void:
	if _recovery_in_progress or _load_blocked or not _campaign_initialized:
		return
	_recovery_in_progress = true
	call_deferred("_recover_player_at_checkpoint")

func _recover_player_at_checkpoint() -> void:
	var target_scene := _checkpoint_manager.last_scene_path
	if target_scene == "":
		_recovery_in_progress = false
		push_error("CampaignRuntime: Player died before a valid checkpoint was activated.")
		return
	var current_scene := get_tree().current_scene.scene_file_path if get_tree().current_scene != null else ""
	if target_scene != current_scene:
		var error := get_tree().change_scene_to_file(target_scene)
		if error != OK:
			_recovery_in_progress = false
			push_error("CampaignRuntime: Checkpoint scene transition failed (error %s)." % error)
		return
	await get_tree().process_frame
	await _clear_checkpoint_transients()
	if not _apply_last_checkpoint():
		_recovery_in_progress = false
		return
	_recovery_in_progress = false

func _apply_last_checkpoint() -> bool:
	if _player == null or _health == null or not is_instance_valid(_player) or not is_instance_valid(_health):
		return false
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path != _checkpoint_manager.last_scene_path:
		return false
	if not _checkpoint_manager.has_last_spawn_marker():
		push_error("CampaignRuntime: Saved checkpoint spawn marker is not registered in the active scene.")
		return false
	_player.global_transform = _checkpoint_manager.resolve_last_spawn_transform()
	_player.velocity = Vector3.ZERO
	_player.get_dodge_controller().reset_state()
	_health.reset_health()
	_recovery_in_progress = false
	return true


## Remove temporary encounter actors before restoring a same-scene checkpoint.
## Only nodes explicitly marked checkpoint_transients are cleared; player, mission
## state, authored scene geometry and permanent scene actors remain untouched.
func _clear_checkpoint_transients() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	for transient in get_tree().get_nodes_in_group("checkpoint_transients"):
		if is_instance_valid(transient) and scene.is_ancestor_of(transient):
			transient.queue_free()
	await get_tree().process_frame
