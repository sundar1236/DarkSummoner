class_name DamagePacket
extends RefCounted
## Immutable-by-convention payload shared by all M2 damage sources.

enum DamageType { PHYSICAL, SHADOW, SPIRIT, PURE }

var amount: float
var damage_type: DamageType
var source: Node
var is_periodic: bool = false


func _init(p_amount: float, p_damage_type: DamageType = DamageType.PHYSICAL, p_source: Node = null, p_is_periodic: bool = false) -> void:
	amount = p_amount
	damage_type = p_damage_type
	source = p_source
	is_periodic = p_is_periodic
