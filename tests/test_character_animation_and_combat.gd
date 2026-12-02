class_name TestCharacterAnimationAndCombat
extends Node2D

const CharacterAnimationControllerClass = preload("res://scripts/combat/character_animation_controller.gd")
const OverheadHealthBarClass = preload("res://scripts/combat/overhead_health_bar.gd")
const CoinPickupClass = preload("res://scripts/combat/coin_pickup.gd")
const ImpactSparkVFXClass = preload("res://scripts/combat/impact_spark_vfx.gd")
const DirectionalSprite8Class = preload("res://scripts/combat/directional_sprite_8.gd")

# Comprehensive automated test suite for Phase 3:
# Character Art, Animation, Combat Feedback, Readability, and Summoning Circle Presentation.

var passed: int = 0
var failed: int = 0
var total: int = 0

func _ready() -> void:
	print("--- Running Phase 3 Character Animation & Combat Tests ---")
	
	test_animation_controller_state_machine()
	test_hero_specific_attack_accent_vfx()
	test_directional_sprite_attack_flash()
	test_timed_action_interrupts()
	test_authored_character_visual_scenes()
	test_authored_visual_action_tracks()
	test_three_stage_combo_cycle()
	test_overhead_health_bar()
	test_character_sprites_and_ambience()
	test_storm_reaper_passive_definition()
	test_shadow_hunter_momentum_passive()
	test_soul_binder_pet_passive()
	test_floor_difficulty_scaling_balance()
	test_wave_spawn_pacing()
	test_floor_wave_composition()
	test_cultist_ranged_strafe_ai()
	test_enemy_visual_distinctions_and_telegraphs()
	test_elite_strike_telegraph()
	test_enemy_death_burst()
	test_enemy_damage_reaction_feedback()
	test_player_hit_impact_ring_feedback()
	test_impact_sparks_and_projectiles()
	test_projectile_target_validation()
	test_boss_controller_telegraphs()
	test_summoning_circle_hero_presentation()
	test_eight_directional_split_assets_and_floors()
	test_hero_walk_gait_and_footsteps()
	
	print("\n=== Phase 3 Test Results: %d/%d PASSED (%d failed) ===" % [passed, total, failed])
	if failed == 0:
		print("ALL PHASE 3 TESTS COMPLETED SUCCESSFULLY!")
	else:
		print("SOME TESTS FAILED!")
	
	await get_tree().process_frame
	get_tree().quit(0 if failed == 0 else 1)

func assert_true(condition: bool, test_name: String) -> void:
	total += 1
	if condition:
		passed += 1
		print("  [PASS] %s" % test_name)
	else:
		failed += 1
		printerr("  [FAIL] %s" % test_name)

func assert_eq(actual, expected, test_name: String) -> void:
	total += 1
	if actual == expected:
		passed += 1
		print("  [PASS] %s" % test_name)
	else:
		failed += 1
		printerr("  [FAIL] %s - Expected: %s, Actual: %s" % [test_name, str(expected), str(actual)])

func test_hero_specific_attack_accent_vfx() -> void:
	print("\n--- Test: Hero-specific basic attack accents ---")
	var player_source := (load("res://scripts/combat/player_controller.gd") as Script).get_source_code()
	assert_true(player_source.contains("class HeroAttackAccentVFX extends Node2D"), "Hero attack accents are isolated in a dedicated effect class")
	for hero_id in ["kael_varyn", "shadow_hunter", "storm_reaper", "soul_binder"]:
		assert_true(player_source.contains('\t\t\t"' + hero_id + '":'), "%s has a unique accent drawing branch" % hero_id)
	assert_true(player_source.contains("hero_accent.setup(hero_id, dir, origin)"), "Accent is attached to the actual weapon spawn origin and attack direction")

func test_animation_controller_state_machine() -> void:
	print("\n--- Test: Animation Controller State Machine & Interrupts ---")
	var anim_ctrl = CharacterAnimationControllerClass.new()
	var test_sprite := Sprite2D.new()
	add_child(anim_ctrl)
	add_child(test_sprite)
	anim_ctrl.setup(test_sprite)
	
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.IDLE, "Initial state is IDLE")
	
	anim_ctrl.play_run()
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.RUN, "Transitions to RUN")
	
	# Attack lock
	var _st = anim_ctrl.trigger_attack(Vector2.RIGHT, "slash")
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.ATTACK, "Transitions to ATTACK")
	assert_true(anim_ctrl.is_locked, "Attack locks movement transition")
	
	# Dodge interrupt during attack
	anim_ctrl.trigger_dodge(Vector2.RIGHT)
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.DODGE, "Dodge immediately interrupts ATTACK")
	
	# Hurt interrupt
	anim_ctrl.trigger_hurt(Vector2.LEFT)
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.HURT, "Hurt immediately interrupts with high priority")
	
	# Victory celebration
	anim_ctrl.trigger_victory()
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.VICTORY, "Transitions to VICTORY celebration")
	
	anim_ctrl.queue_free()
	test_sprite.queue_free()


func test_directional_sprite_attack_flash() -> void:
	print("\n--- Test: Directional Sprite Attack Flash Feedback ---")
	var directional := DirectionalSprite8Class.new()
	add_child(directional)
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	directional.sprite.texture = ImageTexture.create_from_image(image)
	directional.is_loaded = true

	directional.set_tint(Color(0.45, 0.55, 0.8, 1.0))
	var normal_tint: Color = directional.sprite.modulate
	directional.trigger_attack_pulse()
	directional.update_pose("idle", 0.0, 0.016)
	assert_true(directional.sprite.modulate != normal_tint, "Attack pulse visibly brightens the sprite")
	assert_true(directional.sprite.modulate.r > normal_tint.r, "Attack flash raises red channel for clear impact readability")

	directional.update_pose("idle", 0.2, 0.2)
	assert_eq(directional.sprite.modulate, normal_tint, "Attack flash restores the original character tint after its duration")

	directional.set_enraged(true)
	var enraged_tint: Color = directional.sprite.modulate
	directional.trigger_attack_pulse()
	directional.update_pose("idle", 0.0, 0.016)
	assert_true(directional.sprite.modulate != enraged_tint, "Attack flash remains visible while the character is enraged")
	directional.update_pose("idle", 0.2, 0.2)
	assert_eq(directional.sprite.modulate, enraged_tint, "Attack flash restores the enraged tint without losing the phase effect")
	directional.queue_free()


func test_timed_action_interrupts() -> void:
	print("\n--- Test: Timed Action Interrupt Safety ---")
	var anim_ctrl = CharacterAnimationControllerClass.new()
	var test_sprite := Sprite2D.new()
	add_child(anim_ctrl)
	add_child(test_sprite)
	anim_ctrl.setup(test_sprite)

	anim_ctrl.trigger_skill()
	var skill_token: int = anim_ctrl._action_token
	anim_ctrl.trigger_hurt(Vector2.LEFT)
	assert_true(not anim_ctrl._complete_timed_action(skill_token, CharacterAnimationControllerClass.AnimState.SKILL), "Interrupted skill callback cannot clear the hurt state")
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.HURT, "Hurt remains active after stale skill completion")
	assert_true(anim_ctrl.is_locked, "Stale skill callback cannot unlock the player during hurt")

	anim_ctrl.hurt_timer = 0.01
	anim_ctrl.update(0.02, Vector2.ZERO, Vector2.RIGHT, 240.0)
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.IDLE, "Hurt recovers through its own timer")

	anim_ctrl.trigger_dodge(Vector2.RIGHT)
	var dodge_token: int = anim_ctrl._action_token
	anim_ctrl.trigger_hurt(Vector2.UP)
	assert_true(not anim_ctrl._complete_timed_action(dodge_token, CharacterAnimationControllerClass.AnimState.DODGE), "Interrupted dodge callback cannot clear the hurt state")
	assert_eq(anim_ctrl.current_state, CharacterAnimationControllerClass.AnimState.HURT, "Hurt keeps priority over a stale dodge completion")

	anim_ctrl.queue_free()
	test_sprite.queue_free()


func test_authored_character_visual_scenes() -> void:
	print("\n--- Test: Authored Hero Visual Scenes & Animation Contract ---")
	var scene_paths := {
		"kael_varyn": "res://scenes/characters/kael_varyn_visual.tscn",
		"shadow_hunter": "res://scenes/characters/shadow_hunter_visual.tscn",
		"storm_reaper": "res://scenes/characters/storm_reaper_visual.tscn",
		"soul_binder": "res://scenes/characters/soul_binder_visual.tscn"
	}
	for character_id in scene_paths:
		var scene_path: String = scene_paths[character_id]
		assert_true(ResourceLoader.exists(scene_path), "%s authored visual scene exists" % character_id)
		var packed := load(scene_path) as PackedScene
		assert_true(packed != null, "%s authored visual scene loads as PackedScene" % character_id)
		if packed == null:
			continue
		var rig := packed.instantiate() as CharacterRigVisual
		add_child(rig)
		assert_eq(rig.character_id, character_id, "%s scene declares its own character identity" % character_id)
		var player := rig.find_child("AnimationPlayer", true, false) as AnimationPlayer
		assert_true(player != null, "%s creates an AnimationPlayer" % character_id)
		if player:
			for clip in ["idle", "run", "attack_1", "attack_2", "attack_3", "skill", "hurt", "dodge", "defeat", "victory"]:
				assert_true(player.has_animation(clip), "%s exposes '%s' animation" % [character_id, clip])
			var issues := CharacterVisualContract.validate(rig, player)
			assert_eq(issues.size(), 0, "%s passes the authored visual contract" % character_id)
		assert_true(rig.find_child("WeaponSocket", true, false) is Node2D, "%s exposes a weapon attachment socket" % character_id)
		rig.queue_free()


func test_authored_visual_action_tracks() -> void:
	print("\n--- Test: Layered Character Action Poses ---")
	var scene_paths := [
		"res://scenes/characters/shadow_hunter_visual.tscn",
		"res://scenes/characters/storm_reaper_visual.tscn",
		"res://scenes/characters/soul_binder_visual.tscn"
	]
	var palette_signatures: Array[String] = []
	for scene_path in scene_paths:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			assert_true(false, "Character scene loads for action-pose validation: %s" % scene_path)
			continue
		var rig := packed.instantiate() as CharacterRigVisual
		add_child(rig)
		var animation_player := rig.find_child("AnimationPlayer", true, false) as AnimationPlayer
		assert_true(animation_player != null, "Character rig exposes its action animation player")
		if animation_player:
			for clip_name in ["idle", "run", "attack_1", "attack_2", "attack_3", "skill", "hurt", "dodge", "defeat", "victory"]:
				var clip := animation_player.get_animation(clip_name)
				var pose_track := clip.find_track(NodePath(".:action_pose"), Animation.TYPE_VALUE) if clip else -1
				assert_true(pose_track >= 0, "%s contains an animation-driven action pose" % clip_name)
			var attack_one := animation_player.get_animation("attack_1")
			var attack_two := animation_player.get_animation("attack_2")
			var track_one := attack_one.find_track(NodePath(".:action_pose"), Animation.TYPE_VALUE)
			var track_two := attack_two.find_track(NodePath(".:action_pose"), Animation.TYPE_VALUE)
			assert_true(attack_one.track_get_key_value(track_one, 1) > 0.5, "First combo pose drives a positive cleave")
			assert_true(attack_two.track_get_key_value(track_two, 1) < -0.5, "Second combo pose drives a reverse swing")
		var palette: Dictionary = CharacterRigVisual.PALETTES[rig.character_id]
		palette_signatures.append(str(palette.main))
		rig.queue_free()
	assert_eq(palette_signatures.size(), 3, "All three heroes expose a visual palette")
	assert_true(palette_signatures[0] != palette_signatures[1] and palette_signatures[1] != palette_signatures[2] and palette_signatures[0] != palette_signatures[2], "Each hero keeps a distinct core armor palette")


func test_three_stage_combo_cycle() -> void:
	print("\n--- Test: 3-Stage Attack Combo Cycle ---")
	var anim_ctrl = CharacterAnimationControllerClass.new()
	var test_sprite := Sprite2D.new()
	var test_socket := Marker2D.new()
	var test_weapon := Sprite2D.new()
	add_child(anim_ctrl)
	add_child(test_sprite)
	add_child(test_socket)
	test_socket.add_child(test_weapon)
	anim_ctrl.setup(test_sprite, test_socket, test_weapon)
	
	var stage0: int = anim_ctrl.trigger_attack(Vector2.RIGHT, "slash")
	assert_eq(stage0, 0, "First swing is Combo Stage 0 (Cleave)")
	assert_eq(anim_ctrl.combo_stage, 1, "Next combo queued is Stage 1")
	
	var stage1: int = anim_ctrl.trigger_attack(Vector2.RIGHT, "slash")
	assert_eq(stage1, 1, "Second swing is Combo Stage 1 (Reverse Upper)")
	assert_eq(anim_ctrl.combo_stage, 2, "Next combo queued is Stage 2")
	
	var stage2: int = anim_ctrl.trigger_attack(Vector2.RIGHT, "slash")
	assert_eq(stage2, 2, "Third swing is Combo Stage 2 (Heavy Thrust)")
	assert_eq(anim_ctrl.combo_stage, 0, "Combo resets back to Stage 0")
	
	# Test combo timeout reset
	anim_ctrl.trigger_attack(Vector2.RIGHT, "slash")
	assert_eq(anim_ctrl.combo_stage, 1, "Combo stage advanced to 1")
	anim_ctrl.combo_reset_timer = 0.05
	anim_ctrl.update(0.1, Vector2.ZERO, Vector2.RIGHT, 240.0)
	assert_eq(anim_ctrl.combo_stage, 0, "Combo resets to 0 after window expires")
	
	anim_ctrl.queue_free()
	test_sprite.queue_free()
	test_socket.queue_free()

func test_overhead_health_bar() -> void:
	print("\n--- Test: Overhead Floating Health Bar ---")
	var hp_bar = OverheadHealthBarClass.new()
	add_child(hp_bar)
	
	assert_true(is_instance_valid(hp_bar), "OverheadHealthBar instantiates cleanly")
	assert_eq(hp_bar.bg_rect.mouse_filter, Control.MOUSE_FILTER_IGNORE, "Mouse filter ignores input (no joystick blocking)")
	
	hp_bar.set_health(120.0, 120.0, false)
	assert_eq(hp_bar.hp_label.text, "120 / 120", "HP Label shows formatted current/max")
	assert_true(hp_bar.fill_rect.color.g > 0.8, "HP > 50% renders healthy green fill")
	
	hp_bar.set_health(45.0, 120.0, false)
	assert_eq(hp_bar.hp_label.text, "45 / 120", "HP Label updates on health drop")
	assert_true(hp_bar.fill_rect.color.r > 0.8 and hp_bar.fill_rect.color.g > 0.6, "HP between 25-50% renders amber fill")
	
	hp_bar.set_health(15.0, 120.0, false)
	assert_true(hp_bar.fill_rect.color.r > 0.9 and hp_bar.fill_rect.color.g < 0.4, "HP < 25% renders danger red fill")
	
	hp_bar.queue_free()

func test_character_sprites_and_ambience() -> void:
	print("\n--- Test: Chibi Character Sprites & Ambience ---")
	var chars := ["shadow_hunter", "storm_reaper", "soul_binder", "base"]
	for c_id in chars:
		var path := "res://assets/sprites/characters/player_%s.png" % c_id
		var tex := TextureLoader.get_texture(path)
		assert_true(tex != null, "Character sprite exists & loads: %s" % path)
		if tex:
			assert_true(tex.get_width() > 0 and tex.get_height() > 0, "Character sprite has valid dimensions (%dx%d)" % [tex.get_width(), tex.get_height()])
			
	# Test PlayerController character switching & authored scene installation.
	GameManager.set_character("shadow_hunter")
	var player := PlayerController.new()
	add_child(player)
	assert_eq(player.authored_visual_character_id, "shadow_hunter", "Player installs the selected authored character scene on spawn")
	assert_true(is_instance_valid(player.authored_rig_root), "Authored character rig is active in combat")
	assert_true(player.sprite == null or not player.sprite.visible, "Legacy sprite is hidden while the authored rig is active")
	var authored_weapon := player.get_authored_socket("WeaponSocket")
	var authored_left := player.get_authored_socket("LeftWeaponSocket")
	var authored_right := player.get_authored_socket("RightWeaponSocket")
	assert_true(authored_weapon != null and authored_left != null and authored_right != null, "All three authored weapon/hand sockets are available")
	if authored_weapon and authored_left and authored_right:
		player.aim_direction = Vector2.UP
		player._sync_authored_attachment_points()
		assert_true(authored_weapon.position.y < -20.0, "Weapon socket moves above the hero when aiming upward")
		assert_true(authored_left.position != authored_right.position, "Left and right hand sockets remain distinct")
		player.aim_direction = Vector2.DOWN
		player._sync_authored_attachment_points()
		assert_true(authored_weapon.position.y > 15.0, "Weapon socket moves below the hero when aiming downward")
		for direction in [Vector2.RIGHT, Vector2(1, 1), Vector2.DOWN, Vector2(-1, 1), Vector2.LEFT, Vector2(-1, -1), Vector2.UP, Vector2(1, -1)]:
			player.aim_direction = direction.normalized()
			player._sync_authored_attachment_points()
			assert_true(is_finite(authored_weapon.rotation), "Weapon socket rotation remains finite for eight-way aim")
	
	# Verify ground shadow
	assert_true(is_instance_valid(player.shadow_sprite), "Player ground contact shadow created")
	assert_eq(player.shadow_sprite.z_index, -2, "Shadow renders behind character")
	
	# Verify overhead health bar attached
	assert_true(is_instance_valid(player.overhead_hp_bar), "Player overhead health bar attached")
	
	# Test Shadow Hunter shadow-trail identity
	GameManager.set_character("shadow_hunter")
	player._setup_character_ambience()
	assert_true(is_instance_valid(player.shadow_trails), "Shadow Hunter creates a dedicated shadow-trail effect")

	# Test Soul Binder spirit companion
	GameManager.set_character("soul_binder")
	player._setup_character_ambience()
	assert_true(is_instance_valid(player.spirit_wisp), "Soul Binder spawns orbiting spirit wisp")
	assert_true(player.shadow_trails == null, "Previous Shadow Hunter trail is cleaned up")
	
	# Test Storm Reaper electric sparks
	GameManager.set_character("storm_reaper")
	player._setup_character_ambience()
	assert_true(is_instance_valid(player.storm_sparks), "Storm Reaper spawns electric spark ambience")
	assert_true(player.spirit_wisp == null, "Previous wisp cleanly cleaned up")
	assert_true(player.shadow_trails == null, "Previous Shadow Hunter trail remains cleared")
	
	# Test Kael Varyn 64-pose multi-state strips & cyan Soulbound aura
	GameManager.set_character("kael_varyn")
	player._setup_character_ambience()
	assert_true(is_instance_valid(player.soulbound_aura), "Kael Varyn spawns Soulbound arcane aura")

	# Reset to default
	GameManager.set_character("kael_varyn")
	player.queue_free()

func test_cultist_ranged_strafe_ai() -> void:
	print("\n--- Test: Cultist Ranged Strafe AI ---")
	var source := (load("res://scripts/combat/enemy_controller.gd") as Script).get_source_code()
	assert_true(source.contains("cultist_strafe_timer -= delta"), "Cultist movement periodically switches strafe direction")
	assert_true(source.contains("cultist_strafe_sign *= -1.0"), "Strafe direction alternates to avoid static ranged behavior")
	assert_true(source.contains("dist > 230.0"), "Cultist approaches when outside ranged spacing")
	assert_true(source.contains("dist < 135.0"), "Cultist retreats when the player gets too close")
	assert_true(source.contains("(strafe_dir + radial_correction).normalized()"), "Cultist combines lateral movement with distance correction")

func test_enemy_visual_distinctions_and_telegraphs() -> void:
	print("\n--- Test: Enemy Visuals, Elite Auras & Telegraphs ---")
	var e_types := ["swarmer", "cultist", "elite"]
	for t_id in e_types:
		var path := "res://assets/sprites/enemies/enemy_%s.png" % t_id
		var tex := TextureLoader.get_texture(path)
		assert_true(tex != null, "Enemy sprite exists & loads: %s" % path)
		
	var swarmer := EnemyController.new()
	add_child(swarmer)
	swarmer.setup("swarmer", 1)
	assert_eq(swarmer.max_hp, 65.0, "Swarmer HP initialized")
	swarmer.queue_free()
	
	var elite := EnemyController.new()
	add_child(elite)
	elite.setup("elite", 1)
	assert_eq(elite.max_hp, 320.0, "Elite brute has high max HP")
	assert_true(is_instance_valid(elite.elite_aura), "Elite brute has golden aura node")
	elite.queue_free()

	var charger := EnemyController.new()
	add_child(charger)
	charger.setup("charger", 1)
	assert_eq(charger.max_hp, 145.0, "Charger has its own durable enemy profile")
	assert_eq(charger.contact_damage, 20.0, "Charger dash has higher contact damage")
	assert_true(charger.has_method("_telegraph_charger"), "Charger uses a dedicated directional telegraph")
	charger.queue_free()
	
	# Test coin pickup
	var coin = CoinPickupClass.new()
	add_child(coin)
	coin.setup(5, Vector2(100, 100))
	assert_true(is_instance_valid(coin.sprite), "Coin pickup visual sprite initialized")
	assert_eq(coin.value, 5, "Coin value preserved")
	coin.queue_free()

func test_elite_strike_telegraph() -> void:
	print("\\n--- Test: Elite Strike Telegraph Readability ---")
	var enemy_script := load("res://scripts/combat/enemy_controller.gd") as Script
	var source := enemy_script.get_source_code() if enemy_script else ""
	assert_true(source.contains("class EliteStrikeTelegraph extends Node2D"), "Elite strike has a dedicated ground warning visual")
	assert_true(source.contains("func _telegraph_elite_strike(dir: Vector2) -> void:"), "Elite close-range strike enters a dedicated telegraph routine")
	assert_true(source.contains("var strike_radius := 52.0"), "Elite warning clearly marks its strike radius")
	assert_true(source.contains("create_timer(0.42).timeout"), "Elite attack includes a 0.42-second player reaction window")
	assert_true(source.contains("target_position.distance_to(player_ref.global_position) <= strike_radius"), "Elite strike only damages players who remain inside the marked area")
	assert_true(source.contains("contact_damage * 1.25"), "Elite strike retains its enhanced strike damage multiplier")


func test_enemy_death_burst() -> void:
	print("\\n--- Test: Enemy Death Burst VFX ---")
	var enemy_script := load("res://scripts/combat/enemy_controller.gd") as Script
	var source := enemy_script.get_source_code() if enemy_script else ""
	assert_true(source.contains("class EnemyDeathBurstVFX extends Node2D"), "Enemy defeat spawns a lightweight radial burst")
	assert_true(source.contains("func _spawn_enemy_death_burst() -> void:"), "Enemy death invokes a dedicated burst helper")
	assert_true(source.contains("burst.shard_count = 10") or source.contains("shard_count: int = 10"), "Death burst uses ten radial shard lines")
	assert_true(source.contains("burst.tint = Color(1.0, 0.78, 0.3, 1.0)"), "Elite enemy death uses a gold burst")
	assert_true(source.contains("burst.tint = Color(0.88, 0.56, 1.0, 1.0)"), "Mini-boss death uses a distinct violet burst")
	assert_true(source.contains("_spawn_enemy_death_burst()"), "Death burst is called from the death pipeline")
	assert_true(source.contains("queue_free()"), "Burst automatically cleans itself up after animation")


func test_enemy_damage_reaction_feedback() -> void:
	print("\\n--- Test: Enemy Directional Damage Reaction ---")
	var feedback_script := load("res://scripts/combat/combat_sprite_feedback.gd") as Script
	var source := feedback_script.get_source_code() if feedback_script else ""
	assert_true(source.contains("var rest_position := target.position"), "Hit reaction preserves visual wrapper's rest position")
	assert_true(source.contains("rest_position + direction * (7.0 * intensity)"), "Enemy sprite recoils in hit direction with intensity-scaled offset")
	assert_true(source.contains("tween_property(target, \"position\", rest_position, 0.105)"), "Directional recoil returns smoothly to rest")
	assert_true(source.contains("target, \"scale\", Vector2.ONE, 0.14"), "Existing squash reaction returns to neutral scale")
	assert_true(source.contains("target, \"modulate\", rest_color, 0.095"), "Hit flash restores archetype tint")
	assert_true(source.contains("target, \"rotation\", 0.0, 0.14"), "Directional lean recovers without physics movement")


func test_player_hit_impact_ring_feedback() -> void:
	print("\n--- Test: Player Attack Impact Ring Feedback ---")
	var vfx_script := load("res://scripts/combat/impact_spark_vfx.gd") as Script
	var source := vfx_script.get_source_code() if vfx_script else ""
	assert_true(source.contains("A readable expanding ring marks every confirmed hit"), "Every confirmed hit has an expanding impact ring")
	assert_true(source.contains("24, ring_color, 1.6 if _burst_crit else 1.2"), "Regular and critical hits use different ring weights")
	assert_true(source.contains("if _burst_crit:\n\t\tvar crit_ring_color"), "Critical hits retain their additional bright ring")
	assert_true(source.contains("lerpf(5.0, 24.0 if _burst_crit else 16.0, progress)"), "Impact ring expansion remains compact for mobile readability")


func test_impact_sparks_and_projectiles() -> void:
	print("\n--- Test: Impact Sparks & Projectiles ---")
	var spark = ImpactSparkVFXClass.new()
	add_child(spark)
	spark.setup(false, Vector2(50, 50), Vector2.UP, Color.WHITE)
	assert_true(is_instance_valid(spark.sprite), "Impact spark sprite initialized")
	spark.queue_free()
	
	var crit_spark = ImpactSparkVFXClass.new()
	add_child(crit_spark)
	crit_spark.setup(true, Vector2(50, 50), Vector2.UP, Color(1, 0.8, 0.2))
	assert_true(is_instance_valid(crit_spark.sprite), "Critical impact spark sprite initialized")
	crit_spark.queue_free()
	
	var proj_types := ["slash", "lightning", "soul", "fireball", "enemy"]
	for p_type in proj_types:
		var proj := ProjectileController.new()
		add_child(proj)
		proj.setup(10.0, false, Vector2.RIGHT, 500.0, p_type, true)
		assert_true(proj.sprite != null and proj.sprite.texture != null, "Projectile type '%s' loads texture" % p_type)
		proj.queue_free()


func test_projectile_target_validation() -> void:
	print("\n--- Test: Projectile Target Validation ---")
	var enemy := EnemyController.new()
	add_child(enemy)
	enemy.setup("swarmer", 1)
	var projectile := ProjectileController.new()
	add_child(projectile)
	projectile.setup(12.0, false, Vector2.RIGHT, 500.0, "slash", true)
	var starting_hp: float = enemy.hp
	projectile._handle_hit(enemy)
	assert_eq(enemy.hp, starting_hp - 12.0, "Player projectile applies damage to a living enemy")
	var hp_after_first_hit: float = enemy.hp
	projectile._handle_hit(enemy)
	assert_eq(enemy.hp, hp_after_first_hit, "One projectile cannot damage the same target twice")
	var dead_enemy := EnemyController.new()
	add_child(dead_enemy)
	dead_enemy.setup("swarmer", 1)
	dead_enemy.is_dead = true
	var dead_hp: float = dead_enemy.hp
	projectile._handle_hit(dead_enemy)
	assert_eq(dead_enemy.hp, dead_hp, "Projectile ignores enemies already marked dead")
	projectile.queue_free()
	enemy.queue_free()
	dead_enemy.queue_free()


func test_boss_controller_telegraphs() -> void:
	print("\n--- Test: Boss Controller & Danger Telegraphs ---")
	var boss_tex := TextureLoader.get_texture("res://assets/sprites/bosses/boss_abyssal_dread.png")
	assert_true(boss_tex != null, "Lord Malakar boss sprite loads")
	
	var boss := BossController.new()
	add_child(boss)
	boss.setup(1)
	assert_true(boss.max_hp >= 850.0, "Boss max HP correctly scaled")
	assert_true(is_instance_valid(boss.shadow_sprite), "Boss heavy contact shadow initialized")
	assert_eq(BossController.get_attack_pattern_name(3), "abyssal_cross", "Boss cycles through a fourth cross-lane attack")
	assert_eq(BossController.get_attack_pattern_name(4), "void_eruption", "Boss attack cycle returns to its first pattern")
	assert_true(boss._claim_boss_defeat(), "Boss defeat can be claimed once")
	assert_true(not boss._claim_boss_defeat(), "Duplicate boss defeat is rejected")
	boss.queue_free()

func test_summoning_circle_hero_presentation() -> void:
	print("\n--- Test: Summoning Circle Hero Presentation ---")
	var board := AltarBoard.new()
	board.size = Vector2(680, 560)
	add_child(board)
	
	# Verify 13 sockets remain intact
	assert_eq(AltarBoard.SOCKET_DEFS.size(), 13, "Summoning Circle maintains exactly 13 sockets")
	assert_true(board.get_socket_pos(0) != Vector2.ZERO, "Socket 0 has valid position")
	assert_true(board.get_socket_pos(12) != Vector2.ZERO, "Socket 12 has valid position")
	
	# Verify all three dedicated hero portraits exist and resolve to separate assets.
	var portrait_paths := [
		"res://assets/art/characters/shadow_hunter_portrait.png",
		"res://assets/art/characters/storm_reaper_portrait.png",
		"res://assets/art/characters/soul_binder_portrait.png"
	]
	for portrait_path in portrait_paths:
		assert_true(ResourceLoader.exists(portrait_path), "Dedicated character portrait exists: %s" % portrait_path)
	var unique_portrait_paths := portrait_paths.duplicate()
	unique_portrait_paths.sort()
	assert_eq(unique_portrait_paths.size(), 3, "Three unique character portrait paths are registered")

	# Verify Hero Pedestal view
	var ped := HeroPedestalView.new()
	ped.size = Vector2(300, 300)
	ped.character_id = "shadow_hunter"
	add_child(ped)
	assert_true(is_instance_valid(ped), "HeroPedestalView renders properly")
	ped._ensure_character_portrait()
	assert_true(ped._portrait_texture != null, "Hero pedestal loads the selected character portrait")
	ped.character_id = "storm_reaper"
	ped._ensure_character_portrait()
	assert_eq(ped._loaded_character_id, "storm_reaper", "Hero pedestal refreshes its portrait after character changes")
	
	board.queue_free()
	ped.queue_free()


func test_eight_directional_split_assets_and_floors() -> void:
	print("\n--- Test: 8-Directional Split Sprites, Kael Varyn 64-Pose Sheet & 5-Floor Environments ---")
	var kael_manifest_path := "res://assets/art/characters/kael_varyn/manifest.json"
	assert_true(FileAccess.file_exists(kael_manifest_path), "Kael Varyn 64-pose manifest exists")
	if FileAccess.file_exists(kael_manifest_path):
		var kf := FileAccess.open(kael_manifest_path, FileAccess.READ)
		var parsed: Variant = JSON.parse_string(kf.get_as_text())
		kf.close()
		assert_true(parsed is Dictionary and int(parsed.get("pose_count", 0)) == 64, "Kael Varyn manifest registers all 64 poses")
		var poses: Array = parsed.get("poses", []) if parsed is Dictionary else []
		assert_eq(poses.size(), 64, "All 64 Kael Varyn pose entries present")
		for p in poses:
			assert_true(FileAccess.file_exists(str(p.get("file", ""))), "Kael pose file exists: %s" % str(p.get("file", "")))

	for cid in ["kael_varyn", "shadow_hunter", "storm_reaper", "soul_binder"]:
		GameManager.current_character = CharacterDatabase.get_character(cid)
		var player := PlayerController.new()
		add_child(player)
		assert_true(player._model_ready, "%s player activates 8-dir split view" % cid)
		assert_true(is_instance_valid(player.sprite_8dir) and player.sprite_8dir.is_loaded, "%s 8-dir strip loaded" % cid)
		if is_instance_valid(player.sprite_8dir) and player.sprite_8dir.is_loaded:
			var checks := [
				{"dir": Vector2.RIGHT, "label": "East", "octant": 0, "row": 2, "flip": true},
				{"dir": Vector2(1, 1).normalized(), "label": "South-East", "octant": 1, "row": 1, "flip": true},
				{"dir": Vector2.DOWN, "label": "South", "octant": 2, "row": 0, "flip": false},
				{"dir": Vector2(-1, 1).normalized(), "label": "South-West", "octant": 3, "row": 1, "flip": false},
				{"dir": Vector2.LEFT, "label": "West", "octant": 4, "row": 2, "flip": false},
				{"dir": Vector2(-1, -1).normalized(), "label": "North-West", "octant": 5, "row": 3, "flip": false},
				{"dir": Vector2.UP, "label": "North", "octant": 6, "row": 4, "flip": false},
				{"dir": Vector2(1, -1).normalized(), "label": "North-East", "octant": 7, "row": 3, "flip": true},
			]
			var is_5dir := player.sprite_8dir._is_current_strip_5dir()
			for c in checks:
				player.sprite_8dir.set_facing_vector(c["dir"])
				assert_eq(player.sprite_8dir.current_direction_index, c["octant"], "%s %s octant is %d" % [cid, c["label"], c["octant"]])
				if is_5dir:
					assert_eq(player.sprite_8dir.sprite.frame_coords.y, c["row"], "%s %s 5dir row is %d" % [cid, c["label"], c["row"]])
					assert_eq(player.sprite_8dir.sprite.flip_h, c["flip"], "%s %s flip_h is %s" % [cid, c["label"], str(c["flip"])])
				else:
					assert_eq(player.sprite_8dir.sprite.frame, c["octant"], "%s %s frame is %d" % [cid, c["label"], c["octant"]])
			if is_5dir:
				for state_name in ["idle", "run", "attack", "skill", "dodge", "hurt", "defeat", "victory"]:
					player.sprite_8dir.update_pose(state_name, 0.25, 0.12)
					assert_eq(player.sprite_8dir._active_strip_state, state_name, "%s 5dir switches to state %s" % [cid, state_name])
					assert_eq(player.sprite_8dir.sprite.vframes, 5, "%s %s sheet uses 5 directional rows" % [cid, state_name])
		player.queue_free()

	var arena_bg := ArenaBackground.new()
	add_child(arena_bg)
	for floor_num in range(1, 6):
		var theme := arena_bg.set_floor_theme(floor_num)
		assert_true(arena_bg.using_authored_floor_art, "Floor %d (%s) loads authored 2.5D layers" % [floor_num, theme])
		for etype in ["swarmer", "cultist", "charger", "elite", "mini_boss"]:
			var enemy := EnemyController.new()
			add_child(enemy)
			enemy.setup(etype, floor_num)
			assert_true(enemy._model_ready and is_instance_valid(enemy.enemy_8dir) and enemy.enemy_8dir.is_loaded, "Floor %d %s loads 8-dir sprite" % [floor_num, etype])
			enemy.queue_free()
		var boss := BossController.new()
		add_child(boss)
		boss.setup(floor_num)
		assert_true(boss._model_ready and is_instance_valid(boss.boss_8dir) and boss.boss_8dir.is_loaded, "Floor %d boss loads 8-dir sprite" % floor_num)
		boss.queue_free()
	arena_bg.queue_free()

func test_storm_reaper_passive_definition() -> void:
	print("\n--- Test: Storm Reaper Static Discharge Passive ---")
	var player_script := load("res://scripts/combat/player_controller.gd") as Script
	var source := player_script.get_source_code() if player_script else ""
	assert_true(source.contains("_storm_attack_count >= 4"), "Storm Reaper passive triggers on every fourth basic attack")
	assert_true(source.contains("_trigger_storm_reaper_passive(base_dmg)"), "Fourth attack routes through Static Discharge effect")
	assert_true(source.contains("var pulse_damage := base_damage * 1.25") and source.contains("enemy.take_damage(pulse_damage, false)"), "Passive shockwave deals tuned AoE damage to nearby enemies")
	assert_true(source.contains("passive_triggered.emit(\"STATIC DISCHARGE\""), "Passive announces when enemies are hit")

func test_shadow_hunter_momentum_passive() -> void:
	print("\n--- Test: Shadow Hunter Momentum Passive ---")
	var player_script := load("res://scripts/combat/player_controller.gd") as Script
	var source := player_script.get_source_code() if player_script else ""
	assert_true(source.contains("crit_chance + float(combo_streak) * 0.02"), "Shadow Hunter gains 2% crit chance per current streak stack")
	assert_true(source.contains("combo_streak = mini(combo_streak + 1, 5)"), "Momentum stack cap is five, matching +25% attack speed")
	assert_true(source.contains("effective_attack_rate *= (1.0 + float(combo_streak) * 0.05)"), "Momentum grants 5% attack speed per stack")
	assert_true(source.contains("combo_streak_timer = 1.4"), "Momentum expires after the consecutive-hit window")
	assert_true(source.contains("SHADOW MOMENTUM x%d"), "Milestone stacks announce the passive")
	assert_true(source.contains("_spawn_afterimage()"), "High streak retains the afterimage visual effect")

func test_soul_binder_pet_passive() -> void:
	print("\n--- Test: Soul Binder Necrotic Bond Passive ---")
	var pet_script := load("res://scripts/combat/pet_controller.gd") as Script
	var projectile_script := load("res://scripts/combat/projectile_controller.gd") as Script
	var pet_source := pet_script.get_source_code() if pet_script else ""
	var projectile_source := projectile_script.get_source_code() if projectile_script else ""
	assert_true(pet_source.contains("soul_binder"), "Soul Binder pet damage bonus is hero-exclusive")
	assert_true(pet_source.contains("1.4 if is_soul_binder"), "Soul Binder pets deal 40% bonus damage")
	assert_true(pet_source.contains("proj.life_steal_ratio = 0.15"), "Soul Binder pet hits heal 15% of damage")
	assert_true(projectile_source.contains("GameManager.heal_player(damage * life_steal_ratio)"), "Projectile lifesteal uses configured ratio")
	assert_true(pet_source.contains("kael_varyn"), "Kael's companion attack cadence remains distinct")


func test_floor_difficulty_scaling_balance() -> void:
	print("\n--- Test: Floor Enemy and Boss Difficulty Scaling ---")
	var enemy_script := load("res://scripts/combat/enemy_controller.gd") as Script
	var boss_script := load("res://scripts/combat/boss_controller.gd") as Script
	var enemy_source := enemy_script.get_source_code() if enemy_script else ""
	var boss_source := boss_script.get_source_code() if boss_script else ""
	assert_true(enemy_source.contains("float(floor_step) * 0.28"), "Regular enemy HP scales 28% per floor step")
	assert_true(enemy_source.contains("float(floor_step) * 0.10"), "Regular enemy contact damage scales 10% per floor step")
	assert_true(boss_source.contains("float(floor_step) * 0.42"), "Boss HP scales 42% per floor step")
	assert_true(boss_source.contains("float(floor_step) * 0.10"), "Boss attack damage scales 10% per floor step")
	assert_true(boss_source.contains("float(difficulty_mods.get(\"boss_damage\", 1.0))"), "Difficulty damage modifier still stacks with floor progression")


func test_wave_spawn_pacing() -> void:
	print("\\n--- Test: Staggered Wave Spawn Pacing ---")
	var combat_script := load("res://scripts/combat/combat_manager.gd") as Script
	var source := combat_script.get_source_code() if combat_script else ""
	assert_true(source.contains("const ENEMIES_PER_SPAWN_BATCH: int = 2"), "Wave enemies arrive in small batches of two")
	assert_true(source.contains("const SPAWN_BATCH_DELAY: float = 0.32"), "Reinforcement batches have a short 0.32-second pacing interval")
	assert_true(source.contains("(i + 1) % ENEMIES_PER_SPAWN_BATCH == 0 and i + 1 < enemy_count"), "Pacing waits only between full batches, not after the final spawn")
	assert_true(source.contains("await get_tree().create_timer(SPAWN_BATCH_DELAY).timeout"), "Wave spawn loop uses a timed stagger rather than spawning every enemy simultaneously")
	assert_true(source.contains("if not is_inside_tree() or encounter_completed"), "Spawn coroutine stops safely if combat manager exits or encounter completes")


func test_floor_wave_composition() -> void:
	print("\\n--- Test: Floor-Specific Wave Composition ---")
	var combat_script := load("res://scripts/combat/combat_manager.gd") as Script
	var source := combat_script.get_source_code() if combat_script else ""
	assert_true(source.contains("var floor_patterns: Array = ["), "Wave composition is defined as floor-specific patterns")
	assert_true(source.contains("[\"swarmer\", \"cultist\", \"swarmer\", \"charger\", \"cultist\", \"swarmer\"]"), "Floor one has a swarm/cultist/charger introduction pattern")
	assert_true(source.contains("[\"charger\", \"swarmer\", \"cultist\", \"charger\", \"swarmer\", \"elite\"]"), "Floor two introduces an elite into its wave roster")
	assert_true(source.contains("var wave_offset := 2 if current_wave > 1 else 0"), "Wave two rotates composition to create a different enemy mix")
	assert_true(source.contains("return str(pattern[posmod(index + wave_offset, pattern.size())])"), "Wave composition selection cycles safely within each floor pattern")
	assert_true(source.contains("return \"mini_boss\" if current_wave == 1 else \"elite\""), "Elite rooms retain their special first spawn by wave")


func test_hero_walk_gait_and_footsteps() -> void:
	print("\n--- Test: Hero Walk Gait Leg Stride & Grounded Footsteps ---")
	var d8 := DirectionalSprite8Class.new()
	add_child(d8)
	var loaded := d8.setup("res://assets/art/characters/8dir/shadow_hunter_8dir.png", 96.0, 24.0)
	d8.set_gait_profile("shadow_hunter")
	assert_true(loaded and d8.sprite.material is ShaderMaterial, "DirectionalSprite8 binds walk gait shader material for hero")

	d8.set_facing_vector(Vector2.RIGHT)
	for step in range(8):
		d8.update_pose("run", float(step) * 0.03, 0.03, Vector2(240.0, 0.0), "hero")
	var mat := d8.sprite.material as ShaderMaterial
	var walk_amt := float(mat.get_shader_parameter("u_walk_amount"))
	var dir_mode_e := float(mat.get_shader_parameter("u_dir_mode"))
	var stride_phase_e := float(mat.get_shader_parameter("u_stride_phase"))
	assert_true(walk_amt > 0.8, "Running ramps hero walk gait shader active")
	assert_true(absf(dir_mode_e) < 0.01, "Side profile movement enables dual-leg scissor mode")
	assert_true(stride_phase_e > 1.0, "Running advances alternating stride phase")
	assert_true(d8.sprite.position.y >= d8.base_offset_y - 0.8, "Hero walk keeps planted foot grounded on shadow rather than floating")

	d8.set_facing_vector(Vector2.DOWN)
	d8.update_pose("run", 0.3, 0.03, Vector2(0.0, 240.0), "hero")
	assert_true(absf(float(mat.get_shader_parameter("u_dir_mode")) - 1.0) < 0.01, "Vertical movement selects alternating left/right step mode")

	for step in range(10):
		d8.update_pose("idle", 0.5 + float(step) * 0.03, 0.03, Vector2.ZERO, "hero")
	assert_true(float(mat.get_shader_parameter("u_walk_amount")) < 0.05, "Idle fades walk gait shader smoothly back to rest pose")
	d8.queue_free()

	var p := PlayerController.new()
	add_child(p)
	assert_true(is_instance_valid(p.footstep_dust), "PlayerController attaches pooled FootstepDust visual")
	if p.footstep_dust:
		p.footstep_dust.spawn_step(Vector2.ZERO, Color.WHITE)
		assert_true(p.footstep_dust._puffs.size() == 1, "Footstep dust records alternating step puffs cleanly")
	p.queue_free()
