class_name HealthComponent
extends Node
## Reusable health receiver with finite, replace-on-recast barrier absorption.
signal health_changed(current: float, maximum: float, amount_lost: float)
signal died(source: Node)
signal barrier_changed(current: float, maximum: float, seconds_remaining: float)
signal barrier_absorbed(amount: float, source: Node, is_periodic: bool)
@export_range(1.0, 10000.0, 1.0) var max_health: float = 100.0
var current_health: float
var is_dead: bool = false
var barrier_health: float = 0.0
var barrier_maximum: float = 0.0
var barrier_seconds_remaining: float = 0.0
var _damage_reduction_sources: Dictionary = {}
var _damage_reduction_timers: Dictionary = {}
func _ready() -> void:
	current_health = max_health
func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	for source_id in _damage_reduction_timers.keys():
		var remaining := maxf(float(_damage_reduction_timers[source_id]) - delta, 0.0)
		if remaining <= 0.0:
			_damage_reduction_timers.erase(source_id)
			_damage_reduction_sources.erase(source_id)
		else:
			_damage_reduction_timers[source_id] = remaining
	if barrier_seconds_remaining > 0.0:
		barrier_seconds_remaining = maxf(barrier_seconds_remaining - delta, 0.0)
		if barrier_seconds_remaining <= 0.0:
			clear_barrier()
		else:
			barrier_changed.emit(barrier_health, barrier_maximum, barrier_seconds_remaining)
func apply_damage(packet: DamagePacket) -> bool:
	if is_dead or packet == null or not is_finite(packet.amount) or packet.amount <= 0.0:
		return false
	var remaining_damage := packet.amount * (1.0 - get_total_damage_reduction())
	if barrier_health > 0.0:
		var absorbed := minf(barrier_health, remaining_damage)
		barrier_health = maxf(barrier_health - absorbed, 0.0)
		remaining_damage = maxf(remaining_damage - absorbed, 0.0)
		barrier_changed.emit(barrier_health, barrier_maximum, barrier_seconds_remaining)
		if absorbed > 0.0:
			barrier_absorbed.emit(absorbed, packet.source, packet.is_periodic)
	var previous := current_health
	if remaining_damage > 0.0:
		current_health = maxf(current_health - remaining_damage, 0.0)
	var lost := previous - current_health
	if lost > 0.0:
		health_changed.emit(current_health, max_health, lost)
	if current_health <= 0.0 and not is_dead:
		is_dead = true
		clear_barrier()
		died.emit(packet.source)
	return lost > 0.0 or remaining_damage < packet.amount
## Adds or replaces one named percentage-mitigation contribution. Contributions add
## together and are clamped to the approved 35% player-wide ceiling.
func set_damage_reduction(source_id: StringName, fraction: float, duration: float = -1.0) -> void:
	if source_id == &"" or not is_finite(fraction) or fraction <= 0.0:
		_damage_reduction_sources.erase(source_id)
		_damage_reduction_timers.erase(source_id)
		return
	_damage_reduction_sources[source_id] = clampf(fraction, 0.0, 1.0)
	if duration > 0.0:
		_damage_reduction_timers[source_id] = duration
	else:
		_damage_reduction_timers.erase(source_id)


func clear_damage_reduction(source_id: StringName) -> void:
	_damage_reduction_sources.erase(source_id)
	_damage_reduction_timers.erase(source_id)


func get_total_damage_reduction() -> float:
	var total := 0.0
	for contribution in _damage_reduction_sources.values():
		total += maxf(float(contribution), 0.0)
	return minf(total, MasteryCombatRules.PLAYER_DAMAGE_REDUCTION_CAP)


func set_barrier(amount: float, duration: float) -> bool:
	if is_dead or not is_finite(amount) or not is_finite(duration) or amount <= 0.0 or duration <= 0.0:
		return false
	barrier_maximum = amount
	barrier_health = amount
	barrier_seconds_remaining = duration
	barrier_changed.emit(barrier_health, barrier_maximum, barrier_seconds_remaining)
	return true
func clear_barrier() -> void:
	if barrier_health <= 0.0 and barrier_seconds_remaining <= 0.0:
		return
	barrier_health = 0.0
	barrier_maximum = 0.0
	barrier_seconds_remaining = 0.0
	barrier_changed.emit(0.0, 0.0, 0.0)
func heal(amount: float) -> float:
	if is_dead or not is_finite(amount) or amount <= 0.0:
		return 0.0
	var previous := current_health
	current_health = minf(current_health + amount, max_health)
	return current_health - previous
func reset_health() -> void:
	is_dead = false
	current_health = max_health
	clear_barrier()
	health_changed.emit(current_health, max_health, 0.0)
