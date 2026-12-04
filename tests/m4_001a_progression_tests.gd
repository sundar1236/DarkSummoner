extends SceneTree
## M4-001A tests for XP thresholds, first-clear claims and level-up skill points.

var passed := 0
var failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/player/player.tscn") as PackedScene
	_assert(packed != null, "Player scene loads with progression component")
	if packed == null:
		_finish()
		return

	var player := packed.instantiate() as PlayerController
	get_root().add_child(player)
	await process_frame

	var progression := player.get_node_or_null("CharacterProgression") as CharacterProgression
	var mastery := player.get_node_or_null("OccupationAbilityRuntime") as OccupationAbilityRuntime
	var occupation := player.get_node_or_null("OccupationController") as OccupationController
	_assert(progression != null and mastery != null and occupation != null, "Progression and mastery components are present")
	if progression == null or mastery == null or occupation == null:
		player.queue_free()
		_finish()
		return

	_assert(progression.current_level == 1 and progression.total_xp == 0, "Campaign starts at Level 1 with zero XP")
	_assert(not progression.claim_xp(&"", 100), "Empty XP source is rejected")
	_assert(not progression.claim_xp(&"invalid_amount", 0), "Non-positive XP award is rejected")

	var chapter_xp: Array[int] = [850, 1150, 1250, 1400, 1500, 1650, 1655, 1700]
	for index in range(chapter_xp.size()):
		_assert(progression.claim_xp(StringName("chapter_%d" % (index + 1)), chapter_xp[index]), "Chapter %d first-clear XP is claimed" % (index + 1))
	_assert(progression.total_xp == 11155, "Main-story XP budget totals exactly 11,155")
	_assert(progression.current_level == 24, "Main-story XP reaches exactly Level 24")
	_assert(mastery.get_available_skill_points() == 23, "Pre-occupation level-ups bank 23 mastery points")
	_assert(progression.get_xp_progress_in_current_level() == 0, "Level 24 begins with zero XP progress")
	_assert(progression.get_xp_remaining_for_next_level() == 850, "Level 24 next threshold is 850 XP")
	_assert(not progression.claim_xp(&"chapter_1", 850), "A completed chapter cannot grant XP twice")

	_assert(occupation.unlock_selection(), "Chapter 2 occupation selection unlocks")
	_assert(occupation.select_occupation(OccupationDefinition.OccupationId.SOUL_BINDER), "Occupation selection succeeds after Chapter 1 progression")
	_assert(mastery.get_available_skill_points() == 23, "Selecting occupation preserves banked skill points")

	_assert(progression.claim_xp(&"optional_side_missions", 2400), "Optional side-mission XP is claimed")
	_assert(progression.claim_xp(&"optional_exploration", 1500), "Optional exploration XP is claimed")
	_assert(progression.claim_xp(&"optional_elites", 975), "Optional elite XP is claimed")
	_assert(progression.total_xp == 16030, "Full-campaign XP budget totals exactly 16,030")
	_assert(progression.current_level == 29, "Full-campaign XP reaches exactly Level 29")
	_assert(mastery.get_available_skill_points() == 28, "Level 29 grants exactly 28 mastery points")
	_assert(not progression.claim_xp(&"optional_elites", 975), "Optional first-clear source cannot be claimed twice")

	_assert(progression.claim_xp(&"post_campaign_long_tail", 1200), "Level 30 long-tail XP can be claimed")
	_assert(progression.total_xp == CharacterProgression.MAX_CAMPAIGN_XP, "Level 30 cumulative XP cap is 17,230")
	_assert(progression.current_level == 30, "An additional 1,200 XP reaches Level 30")
	_assert(mastery.get_available_skill_points() == 29, "Level 30 grants the twenty-ninth level-up point")
	_assert(progression.get_xp_required_for_next_level() == 0, "Level cap has no next-level threshold")
	_assert(progression.get_xp_remaining_for_next_level() == 0, "Level cap has no remaining XP requirement")

	_assert(progression.claim_xp(&"post_cap_reward", 5000), "A new first-clear source is recorded at level cap")
	_assert(progression.total_xp == 17230 and progression.current_level == 30, "XP beyond cap is not stored")
	_assert(progression.get_claimed_source_count() == 13, "All unique valid reward sources are tracked")

	player.queue_free()
	await process_frame
	_finish()


func _assert(ok: bool, message: String) -> void:
	if ok:
		passed += 1
		print("[M4-001A PASS] ", message)
	else:
		failed += 1
		printerr("[M4-001A FAIL] ", message)


func _finish() -> void:
	print("[M4-001A] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
