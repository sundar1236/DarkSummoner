extends SceneTree
## M3-001 tests for one-time occupation selection and the shared ability activation contract.

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var player_scene := load("res://scenes/player/player.tscn") as PackedScene
	_assert(player_scene != null, "Player scene loads")
	if player_scene == null:
		_finish()
		return

	var player := player_scene.instantiate() as PlayerController
	get_root().add_child(player)
	await process_frame

	var occupation := player.get_node_or_null("OccupationController") as OccupationController
	var abilities := player.get_node_or_null("AbilityController") as AbilityController
	var health := player.get_node_or_null("HealthComponent") as HealthComponent
	var dodge := player.get_node_or_null("DodgeController") as DodgeController
	_assert(occupation != null, "Player has an occupation controller")
	_assert(abilities != null, "Player has an ability controller")
	_assert(health != null and dodge != null, "Ability dependencies are present")
	if occupation == null or abilities == null or health == null or dodge == null:
		player.queue_free()
		_finish()
		return

	var options := occupation.get_available_occupations()
	_assert(options.size() == 3, "Exactly three occupation definitions are available")
	for option in options:
		_assert(option.is_valid() and option.mastery_branches.size() == 3, "Occupation definition has three unique mastery branches")

	_assert(not occupation.select_occupation(OccupationDefinition.OccupationId.SOUL_BINDER), "Occupation cannot be selected before Chapter 2 unlock")
	_assert(occupation.unlock_selection(), "Chapter 2 flow can unlock occupation selection")
	_assert(occupation.select_occupation(OccupationDefinition.OccupationId.SOUL_BINDER), "First occupation selection succeeds")
	_assert(occupation.is_occupation_locked(), "Selected occupation is locked for this campaign")
	_assert(not occupation.select_occupation(OccupationDefinition.OccupationId.SHADOW_MAGE), "Occupation cannot be switched after selection")
	_assert(not occupation.unlock_selection(), "Selection cannot be unlocked again after selection")

	var active := AbilityDefinition.new()
	active.ability_id = &"m3_test_active"
	active.display_name = "M3 Test Active"
	active.slot = AbilityDefinition.Slot.ACTIVE_1
	active.cooldown_seconds = 1.0
	active.energy_cost = 5.0
	_assert(abilities.set_energy(10.0, 10.0), "Ability energy can be configured without hard-coded balance")
	_assert(abilities.configure_loadout([active]), "Valid ability loadout is accepted")
	var activation_events: Dictionary = {"count": 0}
	abilities.activation_requested.connect(func(_definition: AbilityDefinition, _target: Node3D) -> void: activation_events["count"] += 1)
	_assert(abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Equipped ability activates")
	_assert(activation_events["count"] == 1, "Activation request emits once")
	_assert(is_equal_approx(abilities.current_energy, 5.0), "Ability cost is consumed once")
	_assert(not abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Ability cooldown prevents immediate reactivation")
	_assert(is_equal_approx(abilities.get_cooldown_remaining(AbilityDefinition.Slot.ACTIVE_1), 1.0), "Ability cooldown is tracked per slot")
	abilities._process(1.1)
	_assert(abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Ability can reactivate after cooldown")
	_assert(not abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Insufficient energy prevents activation")
	abilities._process(1.1)

	_assert(abilities.add_energy(5.0) > 0.0, "Energy can be restored by an external combat/progression system")
	_assert(dodge.try_start_dodge(Vector3.FORWARD), "Dodge starts for ability integration test")
	_assert(not abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Abilities cannot activate during dodge")
	dodge.step(1.0)
	_assert(abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Ability becomes available after dodge ends")

	var duplicate := active.duplicate() as AbilityDefinition
	duplicate.ability_id = &"m3_duplicate_slot"
	_assert(not abilities.configure_loadout([active, duplicate]), "Duplicate ability slots are rejected atomically")
	_assert(abilities.get_ability(AbilityDefinition.Slot.ACTIVE_1) == active, "Invalid loadout does not replace the current loadout")

	health.apply_damage(DamagePacket.new(1000.0, DamagePacket.DamageType.PHYSICAL, null))
	_assert(health.is_dead, "Lethal damage marks the player dead")
	_assert(not abilities.try_activate(AbilityDefinition.Slot.ACTIVE_1), "Dead player cannot activate abilities")

	player.queue_free()
	await process_frame
	_finish()


func _assert(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("[M3 PASS] ", description)
	else:
		_failed += 1
		printerr("[M3 FAIL] ", description)


func _finish() -> void:
	print("[M3Tests] passed=", _passed, " failed=", _failed)
	quit(1 if _failed > 0 else 0)
