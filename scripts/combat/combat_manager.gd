class_name CombatManager
extends Node2D

const MAX_ENEMIES_PER_WAVE: int = 16
const FloorOneEncounterDirectorClass = preload("res://scripts/combat/floor_one_encounter_director.gd")
const ENEMIES_PER_SPAWN_BATCH: int = 2
const SPAWN_BATCH_DELAY: float = 0.32

# Manages arena combat flow, wave progression, enemy spawning,
# boss encounters, and HUD announcement coordination.

signal combat_finished(is_victory: bool)

@export var player: PlayerController
@export var boss_health_bar: ProgressBar
@export var boss_title_label: Label

var enemies_remaining: int = 0
var current_wave: int = 1
var total_waves: int = 2
var arena_bounds := Rect2(40, 100, 640, 1000)

var hud_ref: CombatHUD = null
var encounter_completed: bool = false
var memory_trial_active: bool = false
var memory_trial_layer: CanvasLayer

func _ready() -> void:
	GameManager.is_combat_active = true
	hud_ref = get_node_or_null("HUDLayer/CombatHUD") as CombatHUD
	var arena_background := get_node_or_null("Background") as ArenaBackground
	if arena_background:
		arena_background.set_floor_theme(GameManager.floor_number)
	_setup_arena_boundaries()
	_start_encounter()

func _setup_arena_boundaries() -> void:
	var static_body := StaticBody2D.new()
	static_body.collision_layer = 16 # Layer 5: Walls
	static_body.collision_mask = 0
	add_child(static_body)
	
	var walls := [
		Rect2(Vector2(20, 60), Vector2(680, 20)), # Top
		Rect2(Vector2(20, 1160), Vector2(680, 20)), # Bottom
		Rect2(Vector2(20, 60), Vector2(20, 1120)), # Left
		Rect2(Vector2(680, 60), Vector2(20, 1120)) # Right
	]
	
	for r in walls:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		col.shape = shape
		col.position = r.position + r.size * 0.5
		static_body.add_child(col)

func _start_encounter() -> void:
	var floor_num := GameManager.floor_number
	var level_num := GameManager.level_number
	var enc_type := GameManager.current_encounter_type
	var arena_background := get_node_or_null("Background") as ArenaBackground
	if arena_background:
		var theme_name := arena_background.set_floor_theme(floor_num)
		if hud_ref:
			hud_ref.set_floor_theme_name(theme_name)
	var room_layout := get_node_or_null("RoomLayout") as ArenaRoomLayout
	if room_layout:
		room_layout.set_room_context(floor_num, level_num, enc_type)
	
	if level_num == 5 or enc_type == "boss":
		_spawn_boss_encounter(floor_num)
	else:
		_spawn_wave_encounter(floor_num, level_num, enc_type)

func _spawn_wave_encounter(floor_num: int, level_num: int, enc_type: String) -> void:
	if AudioManager:
		AudioManager.play_music("combat")
	if boss_health_bar:
		boss_health_bar.visible = false
	if boss_title_label:
		boss_title_label.visible = false

	current_wave = 1
	total_waves = 2
	encounter_completed = false
	_spawn_wave_group(floor_num, level_num, enc_type)

func _spawn_wave_group(floor_num: int, level_num: int, enc_type: String) -> void:
	var floor_one_plan: Array[String] = FloorOneEncounterDirectorClass.get_wave_plan(level_num, current_wave, enc_type) if floor_num == 1 else []
	var enemy_count: int = floor_one_plan.size() if floor_num == 1 else _get_wave_enemy_count(level_num, current_wave)
	enemies_remaining = enemy_count
	var is_elite_room: bool = (enc_type == "elite")

	if hud_ref:
		hud_ref.update_wave_progress(current_wave, total_waves, enemies_remaining)
		if floor_num == 1:
			var chamber_title := "%s — WAVE %d/%d" % [_get_floor_one_chamber_title(level_num), current_wave, total_waves]
			if is_elite_room:
				chamber_title += " — ELITE"
			hud_ref.show_announcement(chamber_title, 2.2, Color(0.76, 0.62, 1.0))
		elif is_elite_room:
			hud_ref.show_announcement("⚠ ELITE HORDE — WAVE %d/%d ⚠" % [current_wave, total_waves], 1.8, Color(1.0, 0.45, 0.2))
		else:
			hud_ref.show_announcement("✦ WAVE %d/%d — DEFEAT THE ABYSSAL SWARM ✦" % [current_wave, total_waves], 1.6, Color(0.4, 0.85, 1.0))

	for i in range(enemy_count):
		var enemy := EnemyController.new()
		add_child(enemy)
		var spawn_position := _get_random_arena_edge_pos()
		var room_layout := get_node_or_null("RoomLayout") as ArenaRoomLayout
		if room_layout:
			spawn_position = room_layout.get_safe_spawn_position(spawn_position)
		enemy.global_position = spawn_position

		var enemy_type: String = floor_one_plan[i] if floor_num == 1 and i < floor_one_plan.size() else _get_wave_enemy_type(i, is_elite_room)
		enemy.setup(enemy_type, floor_num)
		enemy.enemy_defeated.connect(_on_enemy_defeated)

		# Stagger reinforcements so waves feel like an encounter instead of a single spawn burst.
		if (i + 1) % ENEMIES_PER_SPAWN_BATCH == 0 and i + 1 < enemy_count and is_inside_tree():
			await get_tree().create_timer(SPAWN_BATCH_DELAY).timeout
			if not is_inside_tree() or encounter_completed:
				return

func _get_floor_one_chamber_title(level_num: int) -> String:
	var titles: Array[String] = [
		"THE BROKEN THRESHOLD",
		"THE SUNDERED NAVE",
		"THE OATHLESS GALLERY",
		"THE CRACKED RELIQUARY",
		"THE FIRST SEAL"
	]
	return titles[clampi(level_num - 1, 0, titles.size() - 1)]

func _get_wave_enemy_count(level_num: int, wave_num: int) -> int:
	if GameManager.floor_number == 1:
		return FloorOneEncounterDirectorClass.get_wave_plan(level_num, wave_num, GameManager.current_encounter_type).size()
	return mini(MAX_ENEMIES_PER_WAVE, 4 + (level_num * 2) + ((wave_num - 1) * 2))

func _get_wave_enemy_type(index: int, is_elite_room: bool) -> String:
	if is_elite_room and index == 0:
		return "mini_boss" if current_wave == 1 else "elite"

	# Each floor has a deliberate encounter rhythm instead of a single enemy type
	# being selected by a repeating modulo rule. Wave two shifts the pattern so
	# the player faces different combinations and pressure.
	var floor_patterns: Array = [
		["swarmer", "cultist", "swarmer", "charger", "cultist", "swarmer"],
		["charger", "swarmer", "cultist", "charger", "swarmer", "elite"],
		["cultist", "charger", "swarmer", "cultist", "elite", "swarmer"],
		["swarmer", "elite", "charger", "cultist", "charger", "swarmer"],
		["charger", "cultist", "elite", "swarmer", "cultist", "charger"]
	]
	var floor_theme_index := posmod(maxi(GameManager.floor_number, 1) - 1, floor_patterns.size())
	var pattern: Array = floor_patterns[floor_theme_index]
	var wave_offset := 2 if current_wave > 1 else 0
	return str(pattern[posmod(index + wave_offset, pattern.size())])
func _start_next_wave() -> void:
	if encounter_completed or current_wave >= total_waves:
		return
	current_wave += 1
	if hud_ref:
		hud_ref.show_announcement("⚔ INCOMING — WAVE %d ⚔" % current_wave, 1.6, Color(1.0, 0.72, 0.3))
	_spawn_wave_group(GameManager.floor_number, GameManager.level_number, GameManager.current_encounter_type)

func _spawn_boss_encounter(floor_num: int) -> void:
	if boss_health_bar:
		boss_health_bar.visible = true
	var boss_display_name := FloorOneEncounterDirectorClass.get_boss_title(floor_num)
	if boss_title_label:
		boss_title_label.visible = true
		boss_title_label.text = boss_display_name
		
	if hud_ref:
		hud_ref.update_wave_progress(1, 1, 1)
		hud_ref.show_announcement("⚠ BOSS ENCOUNTER: %s ⚠" % boss_display_name, 3.0, Color(1.0, 0.25, 0.35))
		
	var boss := BossController.new()
	add_child(boss)
	boss.global_position = Vector2(360, 300)
	boss.setup(floor_num)
	
	if boss_health_bar:
		boss.boss_hp_changed.connect(func(curr: float, max_v: float):
			boss_health_bar.max_value = max_v
			boss_health_bar.value = curr
		)
		
	boss.boss_defeated.connect(func():
		if boss_health_bar: boss_health_bar.visible = false
		if boss_title_label: boss_title_label.visible = false
		if hud_ref:
			hud_ref.show_announcement("✦ BOSS VANQUISHED! FLOOR CLEARED ✦", 2.6, Color(1.0, 0.88, 0.3))
		if is_instance_valid(player) and player.has_method("trigger_victory"):
			player.trigger_victory()
		combat_finished.emit(true)
	)

func _get_random_arena_edge_pos() -> Vector2:
	var side := randi() % 4
	match side:
		0: return Vector2(randf_range(80, 640), 140) # Top
		1: return Vector2(randf_range(80, 640), 1080) # Bottom
		2: return Vector2(80, randf_range(160, 1000)) # Left
		_: return Vector2(640, randf_range(160, 1000)) # Right

func _on_enemy_defeated(_enemy: Node2D) -> void:
	if encounter_completed or enemies_remaining <= 0:
		return
	enemies_remaining -= 1
	if hud_ref:
		hud_ref.update_wave_progress(current_wave, total_waves, enemies_remaining)
	if enemies_remaining > 0:
		return
	if memory_trial_active:
		if current_wave < total_waves:
			current_wave += 1
			_spawn_memory_trial_wave()
		else:
			_complete_memory_trial()
		return
	if current_wave < total_waves:
		_start_next_wave()
		return
	if GameManager.floor_number == 1 and GameManager.level_number == 3 and not GameManager.floor_one_memory_trial_resolved:
		_show_memory_trial_offer()
		return
	_finish_combat_encounter()

func _finish_combat_encounter() -> void:
	if encounter_completed:
		return
	encounter_completed = true
	if hud_ref:
		hud_ref.show_announcement("✦ VICTORY! ENCOUNTER CLEARED ✦", 2.2, Color(0.4, 1.0, 0.6))
	if is_instance_valid(player) and player.has_method("trigger_victory"):
		player.trigger_victory()
	GameManager.complete_current_level()
	combat_finished.emit(true)

func _show_memory_trial_offer() -> void:
	if is_instance_valid(memory_trial_layer):
		return
	memory_trial_layer = CanvasLayer.new()
	memory_trial_layer.name = "ValkyrieMemoryTrialOffer"
	memory_trial_layer.layer = 30
	add_child(memory_trial_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	memory_trial_layer.add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.04, 0.84)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -250
	panel.offset_right = 250
	panel.offset_top = -225
	panel.offset_bottom = 225
	root.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(180, 150)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = TextureLoader.get_texture("res://assets/art/ui_reference/card_full_frost_valkyrie.png")
	content.add_child(portrait)
	var title := Label.new()
	title.text = "FROST VALKYRIE — MEMORY TRIAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	content.add_child(title)
	var description := Label.new()
	description.text = "A fallen guardian tests the resolve of the Soulbound. Accept a short, optional trial to earn a defensive Soul Echo, or leave the memory undisturbed."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(description)
	var accept := Button.new()
	accept.text = "ACCEPT THE OATH"
	accept.custom_minimum_size = Vector2(0, 52)
	accept.pressed.connect(_accept_memory_trial)
	content.add_child(accept)
	var decline := Button.new()
	decline.text = "LEAVE THE MEMORY"
	decline.custom_minimum_size = Vector2(0, 48)
	decline.pressed.connect(_decline_memory_trial)
	content.add_child(decline)

func _close_memory_trial_offer() -> void:
	if is_instance_valid(memory_trial_layer):
		memory_trial_layer.queue_free()
	memory_trial_layer = null

func _decline_memory_trial() -> void:
	GameManager.floor_one_memory_trial_resolved = true
	_close_memory_trial_offer()
	_finish_combat_encounter()

func _accept_memory_trial() -> void:
	GameManager.floor_one_memory_trial_resolved = true
	_close_memory_trial_offer()
	memory_trial_active = true
	encounter_completed = false
	current_wave = 1
	total_waves = 2
	if hud_ref:
		hud_ref.show_announcement("THE VALKYRIE'S OATH — MEMORY TRIAL", 2.4, Color(0.55, 0.82, 1.0))
	_spawn_memory_trial_wave()

func _spawn_memory_trial_wave() -> void:
	var plan: Array[String] = ["swarmer", "cultist"] if current_wave == 1 else ["mini_boss"]
	enemies_remaining = plan.size()
	if hud_ref:
		hud_ref.update_wave_progress(current_wave, total_waves, enemies_remaining)
	for index in range(plan.size()):
		var enemy := EnemyController.new()
		add_child(enemy)
		var spawn := _get_random_arena_edge_pos()
		var room_layout := get_node_or_null("RoomLayout") as ArenaRoomLayout
		if room_layout:
			spawn = room_layout.get_safe_spawn_position(spawn)
		enemy.global_position = spawn
		enemy.setup(plan[index], 1)
		enemy.max_hp *= 0.62
		enemy.hp = enemy.max_hp
		enemy.contact_damage *= 0.5
		enemy.ranged_damage *= 0.5
		enemy.attack_cooldown *= 1.15
		if enemy.health_bar:
			enemy.health_bar.max_value = enemy.max_hp
			enemy.health_bar.value = enemy.hp
		enemy.enemy_defeated.connect(_on_enemy_defeated)

func _complete_memory_trial() -> void:
	memory_trial_active = false
	var current_reduction := float(GameManager.run_skill_modifiers.get("damage_reduction", 0.0))
	GameManager.run_skill_modifiers["damage_reduction"] = minf(0.75, current_reduction + 0.04)
	GameManager.run_skill_modifiers["bonus_hp"] = float(GameManager.run_skill_modifiers.get("bonus_hp", 0.0)) + 8.0
	GameManager.recalculate_stats_and_synergies()
	GameManager.heal_player(8.0)
	if hud_ref:
		hud_ref.show_announcement("✦ VALKYRIE'S ECHO BOUND — WARD +4%, VITALITY +8 ✦", 3.0, Color(0.55, 0.82, 1.0))
	_finish_combat_encounter()
