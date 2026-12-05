class_name PlayerInteractionController
extends Node
## Finds the nearest facing-valid interactable and routes input into reusable presentation.

signal interaction_committed(event_id: StringName, objective_type: int, target_id: StringName)

@export var input_adapter_path: NodePath
@export_range(0.5, 5.0, 0.1) var interaction_range: float = 2.5
@export_range(-1.0, 1.0, 0.05) var minimum_facing_dot: float = -0.25

var _player: PlayerController
var _input_adapter: PlayerInputAdapter
var _presenter: DialoguePresenter
var _current_target: Interactable

func _ready() -> void:
	_player = get_parent() as PlayerController
	if not input_adapter_path.is_empty():
		_input_adapter = get_node_or_null(input_adapter_path) as PlayerInputAdapter
	_resolve_presenter()

func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player) or _input_adapter == null:
		return
	_resolve_presenter()
	_current_target = _find_best_target()
	if _presenter != null:
		_presenter.show_interaction_prompt(_prompt_for_target(_current_target))
	if not _input_adapter.consume_interact_pressed():
		return
	if _presenter != null and _presenter.is_dialogue_open():
		_presenter.advance_dialogue()
		return
	if _current_target == null or not _current_target.activate():
		return
	if _presenter != null and not _current_target.dialogue_lines.is_empty():
		_presenter.present_dialogue(_current_target.dialogue_lines)
	interaction_committed.emit(_current_target.event_id, _current_target.objective_type, _current_target.target_id)

func _find_best_target() -> Interactable:
	var best: Interactable
	var best_distance := interaction_range
	for node in get_tree().get_nodes_in_group("interactables"):
		if not node is Interactable:
			continue
		var candidate := node as Interactable
		if not candidate.is_valid_interactable():
			continue
		var offset := candidate.global_position - _player.global_position
		var distance := Vector2(offset.x, offset.z).length()
		if distance > interaction_range or distance >= best_distance:
			continue
		var direction := Vector3(offset.x, 0.0, offset.z).normalized()
		if direction.length_squared() > 0.0 and _player.get_facing_direction().dot(direction) < minimum_facing_dot:
			continue
		best = candidate
		best_distance = distance
	return best

func _prompt_for_target(target: Interactable) -> String:
	if target == null:
		return ""
	return "[E] %s" % target.prompt_text

func _resolve_presenter() -> void:
	if _presenter == null or not is_instance_valid(_presenter):
		_presenter = get_tree().get_first_node_in_group("interaction_presenters") as DialoguePresenter
