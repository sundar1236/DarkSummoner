class_name HealthComponent
extends Node
## Reusable health receiver. All health mutation flows through apply_damage().

signal health_changed(current: float, maximum: float, amount_lost: float)
signal died(source: Node)

@export_range(1.0, 10000.0, 1.0) var max_health: float = 100.0

var current_health: float
var is_dead: bool = false


func _ready() -> void:
	current_health = max_health


func apply_damage(packet: DamagePacket) -> bool:
	if is_dead or packet == null or not is_finite(packet.amount) or packet.amount <= 0.0:
		return false
	var previous: float = current_health
	current_health = maxf(current_health - packet.amount, 0.0)
	var lost: float = previous - current_health
	if lost <= 0.0:
		return false
	health_changed.emit(current_health, max_health, lost)
	if current_health <= 0.0:
		is_dead = true
		died.emit(packet.source)
	return true


func heal(amount: float) -> float:
	if is_dead or not is_finite(amount) or amount <= 0.0:
		return 0.0
	var previous: float = current_health
	current_health = minf(current_health + amount, max_health)
	return current_health - previous


func reset_health() -> void:
	is_dead = false
	current_health = max_health
