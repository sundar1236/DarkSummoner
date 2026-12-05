class_name Interactable
extends Node3D
## Reusable authored interaction point. IDs, not display text, drive mission progression.

signal interaction_activated(interactable: Interactable)

@export var interaction_id: StringName = &""
@export var event_id: StringName = &""
@export var objective_type: int = MissionObjectiveDefinition.ObjectiveType.INTERACT
@export var target_id: StringName = &""
@export var prompt_text: String = "Interact"
@export var dialogue_lines: Array[String] = []

func _ready() -> void:
	add_to_group("interactables")

func is_valid_interactable() -> bool:
	return interaction_id != &"" and event_id != &"" and is_inside_tree()

func activate() -> bool:
	if not is_valid_interactable():
		return false
	interaction_activated.emit(self)
	return true
