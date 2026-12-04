class_name AbilityDefinition
extends Resource
## Data contract for one occupation ability and its deterministic greybox combat payload.

enum Slot { ACTIVE_1, ACTIVE_2, ACTIVE_3, ULTIMATE }

@export var ability_id: StringName = &""
@export var display_name: String = ""
@export var slot: Slot = Slot.ACTIVE_1
@export_range(0.0, 120.0, 0.05) var cooldown_seconds: float = 0.0
@export_range(0.0, 1000.0, 0.5) var energy_cost: float = 0.0
@export var effect_kind: StringName = &"single_damage"
@export_range(0.0, 1000.0, 0.5) var damage: float = 0.0
@export_range(0.0, 30.0, 0.1) var radius: float = 0.0
@export_range(0.0, 30.0, 0.1) var range_meters: float = 0.0
@export_range(0.0, 30.0, 0.1) var duration_seconds: float = 0.0


func is_valid() -> bool:
	return (
		not ability_id.is_empty()
		and not display_name.strip_edges().is_empty()
		and slot >= Slot.ACTIVE_1
		and slot <= Slot.ULTIMATE
		and is_finite(cooldown_seconds) and cooldown_seconds >= 0.0
		and is_finite(energy_cost) and energy_cost >= 0.0
		and is_finite(damage) and damage >= 0.0
		and is_finite(radius) and radius >= 0.0
		and is_finite(range_meters) and range_meters >= 0.0
		and is_finite(duration_seconds) and duration_seconds >= 0.0
		and not effect_kind.is_empty()
	)
