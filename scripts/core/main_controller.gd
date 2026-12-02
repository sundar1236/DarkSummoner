class_name MainController
extends Control

# Master screen and game loop coordinator for Abyssal Altar.
# Integrates Intro, MainMenu, Character Selection, Sanctuary/Progression, Combat Arena,
# Altar/Backpack Inventory, Bazaar Shop, Rewards, Game Over / Retry, and Audio Settings.

@export var intro_screen: IntroScreen
@export var story_intro: StoryIntro
@export var main_menu: MainMenu
@export var main_shell: MainShellUI = null
@export var character_select_view: CharacterSelectView
@export var progression_view: ProgressionView
@export var inventory_view: InventoryView
@export var shop_view: ShopView
@export var reward_view: RewardView
@export var game_over_view: GameOverView
@export var settings_modal: SettingsModal
@export var player_name_setup_modal: PlayerNameSetupModal
@export var combat_container: Node2D

var current_arena: CombatManager = null
var is_inventory_from_pause: bool = false
var _pre_pause_time_scale: float = 1.0
var _sanctuary_tour_layer: CanvasLayer = null
var _sanctuary_tour_step: int = 0

func _ready() -> void:
	get_tree().set_auto_accept_quit(false)
	get_tree().set_quit_on_go_back(false)
	_connect_subsystems()
	if SaveManager and not SaveManager.active_character_id.is_empty():
		GameManager.current_character = CharacterDatabase.get_character(SaveManager.active_character_id)
	if intro_screen:
		_show_screen("intro")
	elif story_intro:
		_show_screen("story_intro")
		story_intro.start_story()
	else:
		_show_after_story()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back_navigation()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if SaveManager:
			SaveManager.save_profile()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if SaveManager:
			SaveManager.save_profile()
		AudioServer.set_bus_mute(0, true)
		if GameManager and GameManager.is_combat_active and is_instance_valid(current_arena) and current_arena.visible and not get_tree().paused:
			_pause_combat()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if AudioManager:
			AudioManager.apply_volumes()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK)):
		if handle_back_navigation():
			get_viewport().set_input_as_handled()


## Routes Escape / Android hardware back across active modals, combat pause, and meta screens.
func handle_back_navigation() -> bool:
	if _sanctuary_tour_layer and is_instance_valid(_sanctuary_tour_layer):
		_finish_sanctuary_tour()
		return true
	if player_name_setup_modal and player_name_setup_modal.visible:
		return true

	if settings_modal and settings_modal.visible:
		if settings_modal.is_confirming_abandon:
			settings_modal._reset_confirm_state()
		else:
			settings_modal.resume_requested.emit()
		return true

	if inventory_view and inventory_view.visible:
		if inventory_view.is_move_mode:
			inventory_view.cancel_move_mode()
		elif is_inventory_from_pause:
			_on_inventory_closed()
		elif settings_modal:
			if settings_modal.has_method("set_context"):
				settings_modal.set_context(false)
			_show_modal("settings")
		return true

	if reward_view and reward_view.visible:
		if settings_modal:
			if settings_modal.has_method("set_context"):
				settings_modal.set_context(false)
			_show_modal("settings")
		return true

	if shop_view and shop_view.visible:
		shop_view.leave_shop_requested.emit()
		return true

	if game_over_view and game_over_view.visible:
		game_over_view.sanctuary_requested.emit()
		return true

	if character_select_view and character_select_view.visible:
		if not character_select_view.is_initial_selection:
			character_select_view.back_requested.emit()
		return true

	if progression_view and progression_view.visible:
		progression_view.back_requested.emit()
		return true

	if story_intro and story_intro.visible:
		if story_intro.has_method("skip_story"):
			story_intro.skip_story()
		return true

	if intro_screen and intro_screen.visible:
		if intro_screen.has_method("skip_intro"):
			intro_screen.skip_intro()
		return true

	if main_shell and main_shell.visible:
		if main_shell.has_method("handle_back_navigation") and main_shell.handle_back_navigation():
			return true
		if settings_modal:
			if settings_modal.has_method("set_context"):
				settings_modal.set_context(false)
			_show_modal("settings")
		return true

	if is_instance_valid(current_arena) and current_arena.visible:
		var draft := current_arena.get_node_or_null("HUDLayer/CombatHUD/SkillDraftModal") as SkillDraftModal
		if draft and draft.visible:
			if draft.learned_drawer and draft.learned_drawer.visible and draft.has_method("close_learned_drawer"):
				draft.close_learned_drawer()
			return true
		_pause_combat()
		return true

	if main_menu and main_menu.visible and settings_modal:
		if settings_modal.has_method("set_context"):
			settings_modal.set_context(false)
		_show_modal("settings")
		return true

	return false

func _connect_subsystems() -> void:
	# 1. Intro Screen Signal -> transitions to Story Prologue
	if intro_screen:
		intro_screen.intro_completed.connect(func():
			if story_intro:
				_show_screen("story_intro")
				story_intro.start_story()
			else:
				_show_after_story()
		)

	# 1b. Story Intro Signal -> first-time character draft, then the hub.
	if story_intro:
		story_intro.story_completed.connect(_show_after_story)

	# 1c. Main Shell Signals (Chrome Hub)
	if main_shell:
		main_shell.start_run_requested.connect(func(floor_number: int):
			var char_id: String = GameManager.current_character.id if GameManager.current_character else "kael_varyn"
			_on_start_run_requested(char_id, floor_number)
		)
		if main_shell.has_signal("settings_requested"):
			main_shell.settings_requested.connect(func():
				if settings_modal and settings_modal.has_method("set_context"):
					settings_modal.set_context(false)
				_show_modal("settings")
			)

	# 2. Main Menu Signals
	if main_menu:
		main_menu.play_pressed.connect(func():
			if main_shell:
				_show_screen("shell")
				main_shell._switch_to_tab(2)
			else:
				_show_screen("character_select")
		)
		main_menu.continue_pressed.connect(_on_continue_pressed)
		main_menu.characters_pressed.connect(func():
			if main_shell:
				_show_screen("shell")
				main_shell._switch_to_tab(1)
				if main_shell.screen_loadout:
					main_shell.screen_loadout._switch_subtab(0)
			else:
				_show_screen("character_select")
		)
		main_menu.sanctuary_pressed.connect(func():
			_show_screen("progression")
			if progression_view: progression_view._switch_tab("upgrades")
		)
		main_menu.prologue_pressed.connect(func():
			if story_intro:
				_show_screen("story_intro")
				story_intro.start_story()
		)
		main_menu.settings_pressed.connect(func():
			if settings_modal and settings_modal.has_method("set_context"):
				settings_modal.set_context(false)
			_show_modal("settings")
		)

	# 3. Character Select Signals
	if character_select_view:
		character_select_view.start_run_requested.connect(_on_character_selection_confirmed)
		character_select_view.back_requested.connect(func(): _show_screen("shell" if main_shell else "menu"))

	# First-time profile identity is required before entering the hub.
	if player_name_setup_modal:
		player_name_setup_modal.name_confirmed.connect(_on_player_name_confirmed)

	# 4. Progression View Signals (Sanctuary)
	if progression_view:
		progression_view.start_run_requested.connect(_on_start_run_requested)
		progression_view.back_requested.connect(func(): _show_screen("menu"))

	# 5. Game Manager Signals
	GameManager.level_started.connect(_on_level_started)
	GameManager.level_completed.connect(func(_f: int, _l: int): _on_encounter_won(false))
	GameManager.boss_defeated.connect(func(_f: int): _on_encounter_won(true))
	GameManager.player_defeated.connect(_on_player_defeated)

	# 6. Inventory View Signals
	if inventory_view:
		inventory_view.close_requested.connect(_on_inventory_closed)
		if inventory_view.has_signal("settings_requested"):
			inventory_view.settings_requested.connect(func():
				if settings_modal and settings_modal.has_method("set_context"):
					settings_modal.set_context(is_inventory_from_pause)
				_show_modal("settings")
			)

	# 7. Shop Signals
	if shop_view:
		shop_view.leave_shop_requested.connect(func():
			_show_screen("inventory")
		)
		if shop_view.has_signal("settings_requested"):
			shop_view.settings_requested.connect(func():
				if settings_modal and settings_modal.has_method("set_context"):
					settings_modal.set_context(false)
				_show_modal("settings")
			)

	# 8. Reward Signals
	if reward_view:
		reward_view.reward_claimed_and_continue.connect(func():
			_show_screen("inventory")
		)
		if reward_view.has_signal("victory_return_requested"):
			reward_view.victory_return_requested.connect(func():
				if SaveManager and GameManager:
					SaveManager.record_floor_stars(GameManager.floor_number, SaveManager.difficulty)
				_abandon_active_run_and_return("shell" if main_shell else "menu")
			)
		if reward_view.has_signal("settings_requested"):
			reward_view.settings_requested.connect(func():
				if settings_modal and settings_modal.has_method("set_context"):
					settings_modal.set_context(false)
				_show_modal("settings")
			)

	# 9. Game Over Signals
	if game_over_view:
		game_over_view.retry_requested.connect(func():
			Engine.time_scale = 1.0
			get_tree().paused = false
			is_inventory_from_pause = false
			GameManager.retry_current_floor()
		)
		game_over_view.sanctuary_requested.connect(func():
			_abandon_active_run_and_return("shell" if main_shell else "menu")
		)
		game_over_view.revive_requested.connect(func():
			Engine.time_scale = 1.0
			get_tree().paused = false
			is_inventory_from_pause = false
			_show_screen("combat")
			if not is_instance_valid(current_arena):
				_spawn_combat_arena()
		)

	# 10. Settings Modal Signals
	if settings_modal:
		settings_modal.resume_requested.connect(_on_settings_resumed)
		settings_modal.inventory_requested.connect(func():
			is_inventory_from_pause = true
			settings_modal.visible = false
			_show_screen("inventory")
		)
		settings_modal.abandon_run_requested.connect(func():
			_abandon_active_run_and_return("shell" if main_shell else "menu")
		)
		if settings_modal.has_signal("main_menu_requested"):
			settings_modal.main_menu_requested.connect(func():
				get_tree().paused = false
				Engine.time_scale = 1.0
				settings_modal.visible = false
				_show_screen("menu")
			)

func _show_after_story() -> void:
	if SaveManager and not SaveManager.has_completed_initial_character_selection and character_select_view:
		character_select_view.set_initial_selection_mode(true)
		_show_screen("character_select")
		return
	if SaveManager and not SaveManager.has_set_player_name:
		_open_player_name_setup()
		return
	_show_screen("shell" if main_shell else "menu")
	_maybe_start_sanctuary_tour()

func _open_player_name_setup() -> void:
	_show_screen("shell" if main_shell else "menu")
	if not player_name_setup_modal:
		push_error("Player name setup modal is missing; onboarding cannot be completed.")
		return
	var champion_name := ""
	if GameManager.current_character:
		champion_name = str(GameManager.current_character.name)
	elif SaveManager:
		var saved_character = CharacterDatabase.get_character(SaveManager.active_character_id)
		if saved_character:
			champion_name = str(saved_character.name)
	player_name_setup_modal.open_modal(champion_name, false)

func _on_player_name_confirmed(_confirmed_name: String) -> void:
	_show_screen("shell" if main_shell else "menu")
	_maybe_start_sanctuary_tour()


# A short, skippable first-visit guide. The completion flag is stored in the
# existing profile settings dictionary so older saves migrate without a reset.
func _maybe_start_sanctuary_tour() -> void:
	if not SaveManager or bool(SaveManager.settings_data.get("sanctuary_tour_completed", false)):
		return
	if _sanctuary_tour_layer and is_instance_valid(_sanctuary_tour_layer):
		return
	_sanctuary_tour_step = 0
	_sanctuary_tour_layer = CanvasLayer.new()
	_sanctuary_tour_layer.layer = 120
	_sanctuary_tour_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_sanctuary_tour_layer)
	_render_sanctuary_tour_step()

func _render_sanctuary_tour_step() -> void:
	if not _sanctuary_tour_layer:
		return
	for child in _sanctuary_tour_layer.get_children():
		child.queue_free()
	var steps: Array[Dictionary] = [
		{"title": "WELCOME TO THE SANCTUARY", "body": "Your safe place between expeditions. Permanent progress, equipment and currencies are kept here."},
		{"title": "CHOOSE YOUR HUNTER", "body": "Open Heroes to inspect your roster, select an unlocked hunter and work toward unlocking others. Each hunter has a distinct combat style."},
		{"title": "PREPARE YOUR BUILD", "body": "Gear is permanent. Runes, monster cores and Soul Echoes are run-specific. Compare equipment before replacing a piece."},
		{"title": "BEGIN THE EXPEDITION", "body": "Campaign is the main path. Floor 1 is your recommended start. Normal is the baseline difficulty; the Tower should be replayable without Energy."}
	]
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.012, 0.03, 0.84)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_sanctuary_tour_layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 22
	center.offset_right = -22
	center.offset_top = 30
	center.offset_bottom = -30
	shade.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(300, 300)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.065, 0.12, 0.99)
	style.border_color = Color(0.72, 0.54, 0.27, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	card.add_child(content)
	var step_label := Label.new()
	step_label.text = "SANCTUARY GUIDE  •  %d / %d" % [_sanctuary_tour_step + 1, steps.size()]
	step_label.add_theme_color_override("font_color", Color(0.82, 0.68, 0.42))
	step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(step_label)
	var title := Label.new()
	title.text = str(steps[_sanctuary_tour_step]["title"])
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.57))
	content.add_child(title)
	var body := Label.new()
	body.text = str(steps[_sanctuary_tour_step]["body"])
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", Color(0.88, 0.86, 0.93))
	content.add_child(body)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	content.add_child(actions)
	var skip := Button.new()
	skip.text = "SKIP"
	skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skip.pressed.connect(_finish_sanctuary_tour)
	actions.add_child(skip)
	var next := Button.new()
	next.text = "NEXT" if _sanctuary_tour_step < steps.size() - 1 else "ENTER SANCTUARY"
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next.pressed.connect(_advance_sanctuary_tour)
	actions.add_child(next)

func _advance_sanctuary_tour() -> void:
	_sanctuary_tour_step += 1
	if _sanctuary_tour_step >= 4:
		_finish_sanctuary_tour()
	else:
		_render_sanctuary_tour_step()

func _finish_sanctuary_tour() -> void:
	if _sanctuary_tour_layer and is_instance_valid(_sanctuary_tour_layer):
		_sanctuary_tour_layer.queue_free()
	_sanctuary_tour_layer = null
	if SaveManager:
		SaveManager.settings_data["sanctuary_tour_completed"] = true
		SaveManager.save_profile()

func _on_character_selection_confirmed(char_id: String) -> void:
	if character_select_view and character_select_view.is_initial_selection:
		GameManager.current_character = CharacterDatabase.get_character(char_id)
		character_select_view.set_initial_selection_mode(false)
		if SaveManager and not SaveManager.has_set_player_name:
			_open_player_name_setup()
		else:
			_show_screen("shell" if main_shell else "menu")
		return
	_on_start_run_requested(char_id)

func _show_screen(screen_name: String) -> void:
	# A hub modal must never remain visible when navigating to another root screen.
	if main_shell and main_shell.has_method("close_all_modals"):
		main_shell.close_all_modals()
	_set_active_root_screen(screen_name)
	if inventory_view:
		inventory_view.process_mode = Node.PROCESS_MODE_ALWAYS if screen_name == "inventory" and is_inventory_from_pause else Node.PROCESS_MODE_INHERIT
		if inventory_view.has_method("set_pause_mode"):
			inventory_view.set_pause_mode(screen_name == "inventory" and is_inventory_from_pause)
	if settings_modal: settings_modal.visible = false
	
	if is_instance_valid(current_arena):
		current_arena.visible = (screen_name == "combat")
		var hud_layer = current_arena.get_node_or_null("HUDLayer") as CanvasLayer
		if hud_layer:
			hud_layer.visible = (screen_name == "combat")
	
	if screen_name == "inventory" and inventory_view:
		inventory_view.refresh_inventory_ui()


func _pause_combat() -> void:
	_pre_pause_time_scale = Engine.time_scale
	Engine.time_scale = 1.0
	get_tree().paused = true
	if settings_modal and settings_modal.has_method("set_context"):
		settings_modal.set_context(true)
	_show_modal("settings")


func _on_settings_resumed() -> void:
	get_tree().paused = false
	if settings_modal:
		settings_modal.visible = false
	if is_instance_valid(current_arena) and current_arena.visible:
		var hud := current_arena.get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
		Engine.time_scale = hud.current_speed_scale if hud else _pre_pause_time_scale
	else:
		Engine.time_scale = 1.0


func _abandon_active_run_and_return(target_screen: String) -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	is_inventory_from_pause = false
	if settings_modal:
		settings_modal.visible = false
	_clear_arena()
	GameManager.abandon_run()
	_show_screen(target_screen)

# Root-screen visibility is owned here so transitions cannot leave overlapping screens.
func _set_active_root_screen(screen_name: String) -> void:
	var root_screens: Dictionary = {
		"intro": intro_screen,
		"story_intro": story_intro,
		"menu": main_menu,
		"shell": main_shell,
		"character_select": character_select_view,
		"progression": progression_view,
		"inventory": inventory_view,
		"shop": shop_view,
		"reward": reward_view,
		"game_over": game_over_view
	}
	for screen_key in root_screens:
		var screen := root_screens[screen_key] as Control
		if is_instance_valid(screen):
			screen.visible = (screen_key == screen_name)

func _show_modal(modal_name: String) -> void:
	if modal_name == "settings" and settings_modal:
		if is_instance_valid(current_arena):
			var hud := current_arena.get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
			if hud:
				hud.hide_announcement()
			var fb := current_arena.get_node_or_null("HUDLayer/CombatHUD/FeedbackBanner") as CanvasItem
			if fb:
				fb.visible = false
		settings_modal.visible = true

func _on_continue_pressed() -> void:
	if not GameManager.is_in_run:
		_show_screen("shell" if main_shell else "character_select")
		return
		
	if is_instance_valid(current_arena):
		_show_screen("combat")
	elif GameManager.current_encounter_type == "shop":
		_show_screen("shop")
	else:
		_show_screen("combat")
		_spawn_combat_arena()

func _on_start_run_requested(char_id: String, start_floor: int = 1) -> void:
	_clear_arena()
	Engine.time_scale = 1.0
	is_inventory_from_pause = false
	if shop_view and shop_view.has_method("reset_stock"):
		shop_view.reset_stock()
	GameManager.start_new_run(char_id, maxi(1, start_floor))

func _on_level_started(_floor_num: int, _level_num: int, encounter_type: String) -> void:
	_clear_arena()
	Engine.time_scale = 1.0
	is_inventory_from_pause = false
	
	if encounter_type == "shop":
		_show_screen("shop")
	else:
		_show_screen("combat")
		_spawn_combat_arena()

func _spawn_combat_arena() -> void:
	_clear_arena()
	var arena_scene := load("res://scenes/combat/combat_arena.tscn")
	if not arena_scene: return
	
	current_arena = arena_scene.instantiate() as CombatManager
	if combat_container:
		combat_container.add_child(current_arena)
		
	# Connect HUD pause button
	var hud := current_arena.get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
	if hud:
		hud.setup(current_arena.player)
		hud.pause_requested.connect(_pause_combat)

func _clear_arena() -> void:
	if is_instance_valid(current_arena):
		var hud_layer = current_arena.get_node_or_null("HUDLayer") as CanvasLayer
		if hud_layer:
			hud_layer.visible = false
		current_arena.visible = false
		current_arena.queue_free()
		current_arena = null
	if combat_container:
		for c in combat_container.get_children():
			if c is CanvasLayer:
				c.visible = false
			c.queue_free()

func _on_encounter_won(is_boss: bool) -> void:
	_clear_arena()
	_show_screen("reward")
	if reward_view:
		reward_view.setup(is_boss)

func _on_inventory_closed() -> void:
	if is_inventory_from_pause:
		is_inventory_from_pause = false
		if inventory_view:
			inventory_view.visible = false
			inventory_view.process_mode = Node.PROCESS_MODE_INHERIT
		_show_screen("combat")
		if settings_modal:
			settings_modal.visible = true
	else:
		# Advance to next level!
		GameManager.advance_to_next_level()

func _on_player_defeated(floor_num: int, level_num: int) -> void:
	_clear_arena()
	_show_screen("game_over")
	if game_over_view:
		game_over_view.setup(floor_num, level_num)
