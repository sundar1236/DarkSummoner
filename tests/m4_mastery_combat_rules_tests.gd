extends SceneTree
## M4 mastery shared combat-rule tests. Run headlessly with Godot 4.7.2.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var damage_sources: Array[float] = [0.08, 0.10, 0.15, 0.10]
	_assert(is_equal_approx(MasteryCombatRules.get_capped_damage_reduction(damage_sources), 0.35), "Player mitigation contributions share the 35% ceiling")
	var enemy_sources: Array[float] = [0.15, 0.10, 0.10]
	_assert(is_equal_approx(MasteryCombatRules.get_capped_damage_reduction(enemy_sources, MasteryCombatRules.ENEMY_OUTGOING_REDUCTION_CAP), 0.35), "Enemy outgoing debuffs share the 35% ceiling")
	_assert(is_equal_approx(MasteryCombatRules.get_total_critical_chance(0.20, 0.80, 0.20), 0.50), "Equipment crit is capped before total crit reaches 50%")
	_assert(is_equal_approx(MasteryCombatRules.get_total_critical_chance(0.10, 0.20, 0.10), 0.40), "Critical chance preserves values below cap")
	var damage_bonuses: Array[float] = [0.15, 0.15, 0.20]
	_assert(is_equal_approx(MasteryCombatRules.get_ability_mastery_damage_bonus(damage_bonuses), 0.30), "Ability mastery damage bonuses add and cap at 30%")
	_assert(is_equal_approx(MasteryCombatRules.get_total_cooldown_efficiency(0.10, 0.08, 0.10), 0.20), "Cooldown sources share the 20% ceiling")
	_assert(MasteryCombatRules.get_mastery_energy_cost(20.0, 0.10) == 18, "Energy cost applies 10% reduction")
	_assert(MasteryCombatRules.get_mastery_energy_cost(25.0, 0.10) == 23, "Energy cost rounds up after reduction")
	_assert(MasteryCombatRules.get_mastery_energy_cost(25.0, 0.50) == 22, "Mastery energy reduction cannot exceed 15%")
	var health := HealthComponent.new()
	get_root().add_child(health)
	await process_frame
	health.set_damage_reduction(&"shared_resolve", 0.08)
	health.set_damage_reduction(&"soul_intercept", 0.10)
	health.set_damage_reduction(&"unseen_passage", 0.15)
	health.set_damage_reduction(&"equipment", 0.20)
	_assert(is_equal_approx(health.get_total_damage_reduction(), 0.35), "HealthComponent clamps combined mitigation at 35%")
	health.apply_damage(DamagePacket.new(100.0))
	_assert(is_equal_approx(health.current_health, 65.0), "Percentage mitigation applies before health loss")
	health.set_barrier(10.0, 4.0)
	health.apply_damage(DamagePacket.new(20.0))
	_assert(is_equal_approx(health.barrier_health, 0.0), "Finite barrier absorbs after percentage mitigation")
	_assert(is_equal_approx(health.current_health, 51.0), "Remaining damage reaches health after mitigation and barrier")
	health.set_damage_reduction(&"shared_resolve", 0.04)
	_assert(is_equal_approx(health.get_total_damage_reduction(), 0.35), "Reapplying a named source replaces rather than stacks it")
	health.queue_free()
	await process_frame
	_finish()

func _assert(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("[M4 mastery rules PASS] ", description)
	else:
		failed += 1
		printerr("[M4 mastery rules FAIL] ", description)

func _finish() -> void:
	print("[M4 mastery rules] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
