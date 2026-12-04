class_name AbilityDefinition
extends Resource
## Data contract for one equipped ability. Concrete occupation effects are supplied separately.

enum Slot {
	ACTIVE_1,
	ACTIVE_2,
	ACTIVE_3,
	ULTIMATE,
}

@export var ability_id: StringName = &""
@export var display_name: String = ""
@export var slot: Slot = Slot.ACTIVE_1
@export_range(0.0, 120.0, 0.05) var cooldown_seconds: float = 0.0
@export_range(0.0, 1000.0, 0.5) var energy_cost: float = 0.0


func is_valid() -> bool:
	return (
		not ability_id.is_empty()
		and not display_name.strip_edges().is_empty()
		and slot >= Slot.ACTIVE_1
		and slot <= Slot.ULTIMATE
		and is_finite(cooldown_seconds)
		and cooldown_seconds >= 0.0
		and is_finite(energy_cost)
		and energy_cost >= 0.0
	)
