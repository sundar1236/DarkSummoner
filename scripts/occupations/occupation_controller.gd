class_name OccupationController
extends Node
## Enforces one occupation selection per campaign. The Chapter 2 flow must explicitly unlock it.

signal selection_unlocked
signal occupation_selected(occupation: OccupationDefinition)

const DEFINITION_PATHS: Array[String] = [
	"res://resources/occupations/soul_binder.tres",
	"res://resources/occupations/shadow_assassin.tres",
	"res://resources/occupations/shadow_mage.tres",
]

var selection_is_unlocked: bool = false
var selected_occupation: OccupationDefinition = null
var _available_occupations: Array[OccupationDefinition] = []


func _ready() -> void:
	_load_occupations()


func unlock_selection() -> bool:
	if selected_occupation != null or selection_is_unlocked:
		return false
	selection_is_unlocked = true
	selection_unlocked.emit()
	return true


func select_occupation(occupation_id: int) -> bool:
	if not selection_is_unlocked or selected_occupation != null:
		return false
	var definition: OccupationDefinition = get_occupation_definition(occupation_id)
	if definition == null:
		return false
	selected_occupation = definition
	occupation_selected.emit(selected_occupation)
	return true


func get_occupation_definition(occupation_id: int) -> OccupationDefinition:
	for definition in _available_occupations:
		if definition.occupation_id == occupation_id:
			return definition
	return null


func get_available_occupations() -> Array[OccupationDefinition]:
	return _available_occupations.duplicate()


func reset_for_new_campaign() -> void:
	selected_occupation = null
	selection_is_unlocked = false


func export_campaign_state() -> Dictionary:
	return {"selection_unlocked": selection_is_unlocked, "selected_occupation_id": selected_occupation.occupation_id if selected_occupation != null else -1}

func validate_campaign_state(data: Dictionary) -> bool:
	if not data.has("selection_unlocked") or not data.has("selected_occupation_id"):
		return false
	var selected_id := int(data["selected_occupation_id"])
	if selected_id == -1:
		return true
	return bool(data["selection_unlocked"]) and get_occupation_definition(selected_id) != null

func restore_campaign_state(data: Dictionary) -> bool:
	if not validate_campaign_state(data):
		return false
	selected_occupation = null
	selection_is_unlocked = bool(data["selection_unlocked"])
	var selected_id := int(data["selected_occupation_id"])
	if selected_id >= 0 and not select_occupation(selected_id):
		return false
	return true

func is_occupation_locked() -> bool:
	return selected_occupation != null


func _load_occupations() -> void:
	_available_occupations.clear()
	for definition_path in DEFINITION_PATHS:
		var definition := load(definition_path) as OccupationDefinition
		if definition != null and definition.is_valid():
			_available_occupations.append(definition)
