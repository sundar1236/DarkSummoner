extends SceneTree
## M3-002 tests for occupation loadouts and the mastery point ledger.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/player/player.tscn") as PackedScene
	_assert(packed != null, "Player scene loads")
	if packed == null:
		_finish()
		return
	for occupation_id in range(3):
		var player := packed.instantiate() as PlayerController
		get_root().add_child(player)
		await process_frame
		var occupation := player.get_node("OccupationController") as OccupationController
		var abilities := player.get_node("AbilityController") as AbilityController
		var mastery := player.get_node("OccupationAbilityRuntime") as OccupationAbilityRuntime
		_assert(occupation.unlock_selection(), "Selection gate unlocks")
		_assert(occupation.select_occupation(occupation_id), "Occupation selection succeeds")
		for slot in range(4):
			_assert(abilities.get_ability(slot) != null, "Occupation %d slot %d configured" % [occupation_id, slot])
		_assert(mastery.get_mastery_branch_names().size() == 3, "Three branches available")
		for branch in range(3):
			_assert(mastery.get_mastery_node_names(branch).size() == 4, "Four nodes in branch %d" % branch)
		_assert(not mastery.purchase_mastery_node(0, 1), "Cannot skip branch prerequisite")
		_assert(mastery.grant_skill_points(9), "Progression can grant points")
		for node in range(4):
			_assert(mastery.purchase_mastery_node(0, node), "Sequential mastery node %d purchased" % node)
		_assert(mastery.get_spent_skill_points() == 9, "Branch costs exactly nine points")
		_assert(mastery.get_available_skill_points() == 0, "Point balance deducted")
		_assert(not mastery.purchase_mastery_node(0, 3), "Duplicate purchase rejected")
		player.queue_free()
		await process_frame
	_finish()

func _assert(ok: bool, message: String) -> void:
	if ok:
		passed += 1
		print("[M3-002 PASS] ", message)
	else:
		failed += 1
		printerr("[M3-002 FAIL] ", message)

func _finish() -> void:
	print("[M3-002] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
