extends SceneTree
## M6-002B focused interaction input, selection and mission bridge tests.
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	PlayerInputAdapter.ensure_input_actions()
	_check(InputMap.has_action(PlayerInputAdapter.ACTION_INTERACT), "Shared interact action is registered")
	var adapter := PlayerInputAdapter.new()
	root.add_child(adapter)
	adapter.trigger_test_interact()
	_check(adapter.consume_interact_pressed(), "Test interaction press is consumed once")
	_check(not adapter.consume_interact_pressed(), "Consumed interaction press cannot repeat")
	adapter.trigger_touch_interact()
	_check(adapter.consume_interact_pressed(), "Touch interaction press uses the shared input contract")
	_check(not adapter.consume_interact_pressed(), "Touch interaction press is edge-triggered")
	var interactable := Interactable.new()
	interactable.interaction_id = &"test_contact"
	interactable.event_id = &"interaction:test_contact:01"
	interactable.target_id = &"test_contact"
	root.add_child(interactable)
	var activated := [0]
	interactable.interaction_activated.connect(func(_item: Interactable) -> void: activated[0] += 1)
	_check(interactable.is_valid_interactable(), "Stable interaction identity validates")
	_check(interactable.activate(), "Valid interactable activates")
	_check(activated[0] == 1, "Activation emits one explicit interaction signal")
	interactable.event_id = &""
	_check(not interactable.activate(), "Interactable without a stable event ID is rejected")
	interactable.event_id = &"interaction:test_contact:01"
	interactable.interaction_id = &""
	_check(not interactable.activate(), "Interactable without stable interaction identity is rejected")
	_check(not interactable.is_valid_interactable(), "Invalid interaction identity is not selectable")
	interactable.queue_free()
	adapter.queue_free()
	await process_frame
	print("[M6-002B Interaction] passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("[M6-002B Interaction PASS] ", message)
	else:
		failed += 1
		printerr("[M6-002B Interaction FAIL] ", message)
