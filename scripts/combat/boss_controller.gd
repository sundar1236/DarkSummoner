class_name BossController
extends CharacterBody2D

const CoinPickupClass = preload("res://scripts/combat/coin_pickup.gd")
const XpPickupClass = preload("res://scripts/combat/xp_pickup.gd")
const GearPickupClass = preload("res://scripts/combat/gear_pickup.gd")
const FloorOneLootDirectorClass = preload("res://scripts/combat/floor_one_loot_director.gd")
const CombatSpriteFeedbackClass = preload("res://scripts/combat/combat_sprite_feedback.gd")
const EnemyBossSpriteAnimationClass = preload("res://scripts/combat/enemy_boss_sprite_animation.gd")
const DirectionalSprite8Class = preload("res://scripts/combat/directional_sprite_8.gd")

class VoidEruptionTelegraph extends Node2D:
	var radius: float = 80.0
	var progress: float = 0.0
	var elapsed: float = 0.0
	func _process(delta: float) -> void:
		elapsed += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(elapsed * 12.0)
		var edge_alpha := 0.72 + pulse * 0.28
		draw_circle(Vector2.ZERO, radius, Color(1.0, 0.1, 0.2, 0.12 + pulse * 0.12))
		draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(1.0, 0.28, 0.32, edge_alpha), 4.0 + pulse * 2.0)
		draw_arc(Vector2.ZERO, radius * (0.78 + pulse * 0.06), 0, TAU, 48, Color(1.0, 0.45, 0.36, 0.3 + pulse * 0.3), 2.0)
		for i in range(8):
			var angle := TAU * float(i) / 8.0
			var direction := Vector2.RIGHT.rotated(angle)
			draw_line(direction * (radius - 8.0), direction * (radius + 7.0), Color(1.0, 0.7, 0.45, edge_alpha), 2.0 + pulse)
		var fill_r: float = radius * clampf(progress, 0.0, 1.0)
		draw_circle(Vector2.ZERO, fill_r, Color(1.0, 0.15, 0.25, 0.22 + pulse * 0.16))

class ChargeLineTelegraph extends Node2D:
	var charge_dir: Vector2 = Vector2.RIGHT
	var elapsed: float = 0.0
	func _process(delta: float) -> void:
		elapsed += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(elapsed * 15.0)
		var perp := charge_dir.orthogonal().normalized()
		var endpoint := charge_dir * 320.0
		var warning_color := Color(1.0, 0.2, 0.3, 0.68 + pulse * 0.3)
		var lane_width := 22.0 + pulse * 12.0
		draw_line(perp * 16.0, endpoint + perp * 16.0, Color(1.0, 0.15, 0.22, 0.1 + pulse * 0.16), lane_width)
		draw_line(-perp * 16.0, endpoint - perp * 16.0, Color(1.0, 0.15, 0.22, 0.1 + pulse * 0.16), lane_width)
		draw_line(Vector2.ZERO, endpoint, warning_color, 4.0 + pulse * 2.0)
		draw_line(Vector2.ZERO, endpoint, Color(1.0, 0.72, 0.56, 0.65 + pulse * 0.3), 1.5)
		draw_circle(endpoint, 10.0 + pulse * 5.0, warning_color)
		draw_arc(endpoint, 19.0 + pulse * 5.0, 0.0, TAU, 24, Color(1.0, 0.45, 0.52, 0.65 + pulse * 0.3), 2.0 + pulse * 2.0)

class CrossTelegraphVisual extends Node2D:
	var elapsed: float = 0.0
	func _process(delta: float) -> void:
		elapsed += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(elapsed * 14.0)
		var line_color := Color(1.0, 0.22, 0.36, 0.62 + pulse * 0.34)
		var glow_color := Color(1.0, 0.12, 0.25, 0.08 + pulse * 0.2)
		draw_line(Vector2(-360, 0), Vector2(360, 0), glow_color, 18.0 + pulse * 8.0)
		draw_line(Vector2(0, -360), Vector2(0, 360), glow_color, 18.0 + pulse * 8.0)
		draw_line(Vector2(-360, 0), Vector2(360, 0), line_color, 4.0 + pulse * 2.0)
		draw_line(Vector2(0, -360), Vector2(0, 360), line_color, 4.0 + pulse * 2.0)
		draw_line(Vector2(-360, 0), Vector2(360, 0), Color(1.0, 0.72, 0.48, 0.55 + pulse * 0.35), 1.5)
		draw_line(Vector2(0, -360), Vector2(0, 360), Color(1.0, 0.72, 0.48, 0.55 + pulse * 0.35), 1.5)
		draw_circle(Vector2.ZERO, 30.0 + pulse * 7.0, Color(1.0, 0.12, 0.24, 0.16 + pulse * 0.18))
		draw_arc(Vector2.ZERO, 40.0 + pulse * 6.0, 0.0, TAU, 32, Color(1.0, 0.42, 0.5, 0.65 + pulse * 0.3), 3.0 + pulse * 1.5)

class EnrageAuraVisual extends Node2D:
	var elapsed: float = 0.0
	func _process(delta: float) -> void:
		elapsed += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(elapsed * 5.5)
		var radius := 52.0 + pulse * 7.0
		draw_arc(Vector2(0, 10), radius, 0.0, TAU, 48, Color(0.72, 0.12, 0.95, 0.38 + pulse * 0.22), 3.0 + pulse * 2.0)
		draw_arc(Vector2(0, 10), radius - 9.0, 0.0, TAU, 48, Color(1.0, 0.2, 0.35, 0.16 + pulse * 0.16), 2.0)
		for i in range(6):
			var angle := elapsed * 0.7 + TAU * float(i) / 6.0
			var direction := Vector2.RIGHT.rotated(angle)
			draw_circle(Vector2(0, 10) + direction * (radius + 3.0), 2.0 + pulse * 1.5, Color(0.88, 0.55, 1.0, 0.55 + pulse * 0.35))

# Floor Boss controller: "Lord Malakar, the Abyssal Dread".
# Features multi-phase combat and readable animated warning telegraph danger zones.

signal boss_hp_changed(current: float, max_val: float)
signal boss_defeated()

var max_hp: float = 400.0
var hp: float = 400.0
var is_dead: bool = false
var move_speed: float = 90.0

var player_ref: Node2D
var shadow_sprite: Sprite2D
var sprite: Sprite2D
var visual_root: Node2D
var boss_8dir: DirectionalSprite8Class
var _model_ready: bool = false
var authored_animator: Node
var authored_animation_active: bool = false
var authored_locked_clip: String = ""
var enrage_aura: EnrageAuraVisual

var is_enraged: bool = false
var is_final_phase: bool = false
var is_performing_attack: bool = false
var damage_multiplier: float = 1.0
var attack_cooldown: float = 2.8
var attack_timer: float = 0.0
var attack_index: int = 0
var anim_time: float = 0.0

func _ready() -> void:
	add_to_group("enemies")
	add_to_group("boss")
	collision_layer = 2 # Enemy
	collision_mask = 1 | 4 | 16
	
	_setup_visuals()
	_setup_authored_animation()

func setup(p_floor: int) -> void:
	var floor_step := maxi(p_floor - 1, 0)
	var scale_mult := 1.0 + float(floor_step) * 0.42
	var difficulty_mods: Dictionary = SaveManager.get_difficulty_multipliers() if SaveManager else {}
	max_hp = 850.0 * scale_mult * float(difficulty_mods.get("boss_hp", 1.0))
	damage_multiplier = (1.0 + float(floor_step) * 0.10) * float(difficulty_mods.get("boss_damage", 1.0))
	hp = max_hp
	boss_hp_changed.emit(hp, max_hp)
	_setup_8dir_boss_visual(p_floor)
	if AudioManager:
		AudioManager.play_sfx("boss_intro")
		AudioManager.play_music("boss")

func _setup_visuals() -> void:
	# 1. Heavy ground contact shadow
	shadow_sprite = Sprite2D.new()
	shadow_sprite.texture = TextureLoader.get_texture("res://assets/sprites/vfx/ground_shadow.png")
	shadow_sprite.position = Vector2(0, 48)
	shadow_sprite.scale = Vector2(2.4, 2.4)
	shadow_sprite.modulate = Color(1.0, 1.0, 1.0, 0.8)
	shadow_sprite.z_index = -1
	add_child(shadow_sprite)
	
	# 2. Main Boss Sprite on a presentation-only wrapper.
	visual_root = Node2D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)
	sprite = Sprite2D.new()
	sprite.texture = TextureLoader.get_texture("res://assets/sprites/bosses/boss_abyssal_dread.png")
	sprite.position = Vector2(0, -10)
	visual_root.add_child(sprite)

	var s8 := DirectionalSprite8Class.new()
	s8.name = "Boss8DirSprite"
	s8.visible = false
	boss_8dir = s8
	visual_root.add_child(s8)
	
	# 3. Collision shape
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 42.0
	col.shape = shape
	add_child(col)

func _setup_authored_animation() -> void:
	# Floor 1 uses its own boss_1_8dir guardian art. Do not put Lord Malakar's
	# authored animation rig over the Hollow Sentinel's distinct first-floor model.
	if GameManager.floor_number == 1:
		return
	var manifest_path := "res://assets/art/enemies/source/manifest.json"
	if not FileAccess.file_exists(manifest_path) or not is_instance_valid(visual_root):
		return
	authored_animator = EnemyBossSpriteAnimationClass.new()
	authored_animator.name = "AuthoredSpriteAnimation"
	visual_root.add_child(authored_animator)
	authored_animation_active = authored_animator.setup_from_manifest(manifest_path, "lord_malakar", "boss")
	if authored_animation_active:
		sprite.visible = false
		_play_authored_animation("idle")
	else:
		authored_animator.queue_free()
		authored_animator = null

func _setup_8dir_boss_visual(p_floor: int) -> void:
	if not is_instance_valid(boss_8dir):
		return
	var boss_idx := posmod(maxi(p_floor, 1) - 1, 5) + 1
	var strip_path := "res://assets/art/bosses/8dir/boss_%d_8dir.png" % boss_idx
	if boss_8dir.setup(strip_path, 168.0, 46.0):
		_model_ready = true
		boss_8dir.visible = true
		if is_instance_valid(sprite):
			sprite.visible = false
	else:
		_model_ready = false
		boss_8dir.visible = false

func _play_model_animation(clip: String) -> void:
	if _model_ready and is_instance_valid(boss_8dir):
		if clip == "attack":
			boss_8dir.trigger_attack_pulse()

func _play_authored_animation(clip_name: String, force_restart: bool = false) -> void:
	_play_model_animation(clip_name)
	if not authored_animation_active or not is_instance_valid(authored_animator):
		return
	var resolved_clip := clip_name
	if clip_name == "death" and not authored_animator.has_animation(resolved_clip):
		resolved_clip = "defeat"
	if not authored_animator.has_animation(resolved_clip):
		return
	authored_animator.play(resolved_clip, force_restart)
	if not authored_animator.animated_sprite.sprite_frames.get_animation_loop(resolved_clip):
		authored_locked_clip = resolved_clip

func _update_authored_locomotion(delta: float) -> void:
	var locomotion_clip := "move" if velocity.length_squared() > 1.0 else "idle"
	if _model_ready and is_instance_valid(boss_8dir):
		var pose_clip := authored_locked_clip if not authored_locked_clip.is_empty() else ("attack" if is_performing_attack else locomotion_clip)
		boss_8dir.update_pose(pose_clip, anim_time, delta, velocity)
	if not authored_animation_active or not is_instance_valid(authored_animator):
		return
	if not authored_locked_clip.is_empty():
		if authored_animator.is_one_shot_playing(authored_locked_clip):
			return
		authored_locked_clip = ""
	authored_animator.play(locomotion_clip)

func _get_room_aware_velocity(desired: Vector2) -> Vector2:
	for layout in get_tree().get_nodes_in_group("arena_room_layout"):
		if is_instance_valid(layout) and layout.has_method("get_steered_velocity"):
			return layout.get_steered_velocity(global_position, desired, 42.0)
	return desired

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	anim_time += delta
	if not is_instance_valid(player_ref):
		var p_nodes := get_tree().get_nodes_in_group("player")
		if not p_nodes.is_empty():
			player_ref = p_nodes[0]
			
	if not is_instance_valid(player_ref):
		return
		
	# Phase 2 at 50% HP; phase 3 at 25% HP.
	if not is_enraged and (hp / max_hp) <= 0.5:
		_enter_enraged_phase()
	if not is_final_phase and (hp / max_hp) <= 0.25:
		_enter_final_phase()
		
	# The authored idle/move clip is presentation-only; movement logic remains unchanged.
	_update_authored_locomotion(delta)
	# Floating bobbing animation
	var float_y := sin(anim_time * 2.5) * 6.0
	sprite.position = Vector2(0, -10.0 + float_y)
	
	# 8-Directional and horizontal facing
	var dir_to_p := (player_ref.global_position - global_position).normalized()
	if _model_ready and is_instance_valid(boss_8dir):
		boss_8dir.set_facing_vector(dir_to_p)
	if abs(dir_to_p.x) > 0.05:
		sprite.flip_h = (dir_to_p.x < 0.0)
		
	if not is_performing_attack:
		velocity = _get_room_aware_velocity(dir_to_p * (move_speed * (1.3 if is_enraged else 1.0)))
		move_and_slide()
		
		attack_timer += delta
		var threshold := 1.15 if is_final_phase else (1.6 if is_enraged else attack_cooldown)
		if attack_timer >= threshold:
			attack_timer = 0.0
			_execute_next_attack()

func _enter_enraged_phase() -> void:
	is_enraged = true
	if _model_ready and is_instance_valid(boss_8dir):
		boss_8dir.set_enraged(true)
	# Keep the phase change visible regardless of which boss sprite renderer is active.
	if is_instance_valid(visual_root):
		enrage_aura = EnrageAuraVisual.new()
		enrage_aura.name = "EnrageAura"
		enrage_aura.z_index = -1
		visual_root.add_child(enrage_aura)
		var phase_tween := visual_root.create_tween()
		phase_tween.tween_property(visual_root, "scale", Vector2(1.12, 0.92), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		phase_tween.tween_property(visual_root, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if AudioManager:
		AudioManager.play_sfx("boss_intro")
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("apply_impact"):
		cam.apply_boss_phase_impact()

	var tween := create_tween()
	tween.tween_property(visual_root, "modulate", Color(1.22, 0.72, 1.25, 1.0), 0.35)
	tween.tween_property(visual_root, "modulate", Color.WHITE, 0.25)

func _enter_final_phase() -> void:
	is_final_phase = true
	is_enraged = true
	attack_timer = 0.0
	attack_cooldown = 1.15
	move_speed *= 1.18
	if _model_ready and is_instance_valid(boss_8dir):
		boss_8dir.set_enraged(true)
	if is_instance_valid(visual_root):
		var phase_tween := visual_root.create_tween()
		phase_tween.tween_property(visual_root, "scale", Vector2(1.18, 0.88), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		phase_tween.tween_property(visual_root, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		visual_root.modulate = Color(1.25, 0.55, 0.62, 1.0)
		var tint_tween := visual_root.create_tween()
		tint_tween.tween_property(visual_root, "modulate", Color(1.0, 0.76, 0.8, 1.0), 0.45)
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("apply_impact"):
		cam.apply_boss_phase_impact()

func _play_attack_recovery(direction: Vector2, intensity: float = 1.6) -> void:
	if not is_instance_valid(visual_root) or is_dead:
		return
	CombatSpriteFeedbackClass.play_attack_recovery(visual_root, intensity, direction)


func _execute_next_attack() -> void:
	is_performing_attack = true
	velocity = Vector2.ZERO
	if GameManager.floor_number == 1:
		match attack_index % 3:
			0: _attack_sentinel_seal_slam()
			1: _attack_sentinel_shard_fan()
			2: _attack_sentinel_guardian_rush()
	else:
		match attack_index % 4:
			0: _attack_void_eruption()
			1: _attack_abyssal_charge()
			2: _attack_nova_ring()
			3: _attack_abyssal_cross()
	attack_index += 1

func _attack_sentinel_seal_slam() -> void:
	if not is_instance_valid(player_ref) or not is_inside_tree() or not get_parent():
		is_performing_attack = false
		return
	var target := player_ref.global_position
	var warning := VoidEruptionTelegraph.new()
	warning.radius = 96.0
	warning.global_position = target
	warning.z_index = -1
	get_parent().add_child(warning)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, Vector2.DOWN, 0.85, Vector2(1.12, 0.9))
	var tween := create_tween()
	tween.tween_property(warning, "progress", 1.0, 0.85)
	get_tree().create_timer(0.9).timeout.connect(func():
		if is_dead or not is_inside_tree():
			if is_instance_valid(warning): warning.queue_free()
			is_performing_attack = false
			return
		if is_instance_valid(player_ref) and player_ref.global_position.distance_to(target) <= 88.0:
			player_ref.take_player_damage(24.0 * damage_multiplier)
		if is_instance_valid(warning): warning.queue_free()
		_play_attack_recovery(Vector2.DOWN, 1.45)
		is_performing_attack = false
	)

func _attack_sentinel_shard_fan() -> void:
	if not is_instance_valid(player_ref) or not is_inside_tree() or not get_parent():
		is_performing_attack = false
		return
	var aim := (player_ref.global_position - global_position).normalized()
	var warning := ChargeLineTelegraph.new()
	warning.charge_dir = aim
	warning.z_index = -1
	add_child(warning)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, aim, 0.6, Vector2(1.08, 0.94))
	get_tree().create_timer(0.65).timeout.connect(func():
		if is_instance_valid(warning): warning.queue_free()
		if is_dead or not is_inside_tree() or not get_parent():
			is_performing_attack = false
			return
		for index in range(7):
			if not ProjectileController.can_spawn_projectile(): break
			var angle := lerpf(-0.48, 0.48, float(index) / 6.0)
			var shard := ProjectileController.new()
			get_parent().add_child(shard)
			shard.global_position = global_position
			shard.setup(11.0 * damage_multiplier, false, aim.rotated(angle), 350.0, "enemy", false)
		_play_attack_recovery(aim, 1.35)
		is_performing_attack = false
	)

func _attack_sentinel_guardian_rush() -> void:
	if not is_instance_valid(player_ref) or not is_inside_tree():
		is_performing_attack = false
		return
	var rush_dir := (player_ref.global_position - global_position).normalized()
	var warning := ChargeLineTelegraph.new()
	warning.charge_dir = rush_dir
	warning.z_index = -1
	add_child(warning)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, rush_dir, 0.75, Vector2(1.16, 0.88))
	get_tree().create_timer(0.78).timeout.connect(func():
		if is_instance_valid(warning): warning.queue_free()
		if is_dead or not is_inside_tree():
			is_performing_attack = false
			return
		var elapsed := 0.0
		var hit_player := false
		while elapsed < 0.42 and is_inside_tree() and not is_dead:
			velocity = _get_room_aware_velocity(rush_dir * 430.0)
			move_and_slide()
			if not hit_player and is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) < 58.0:
				player_ref.take_player_damage(20.0 * damage_multiplier)
				hit_player = true
			await get_tree().physics_frame
			elapsed += get_physics_process_delta_time()
		velocity = Vector2.ZERO
		_play_attack_recovery(rush_dir, 1.75)
		is_performing_attack = false
	)

# Attack 1: Telegraphed Ground Danger Zone with animated filling countdown disk
func _attack_void_eruption() -> void:
	if not is_instance_valid(player_ref) or not is_inside_tree():
		is_performing_attack = false
		return
		
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
	_play_authored_animation("attack", true)
	
	var target_pos := player_ref.global_position
	var parent_node := get_parent()
	if not parent_node:
		is_performing_attack = false
		return
		
	# Spawn warning circle indicator on ground
	var warn_node := VoidEruptionTelegraph.new()
	warn_node.global_position = target_pos
	warn_node.z_index = -1
	parent_node.add_child(warn_node)
	
	var tween := create_tween()
	tween.tween_method(func(v: float):
		if is_instance_valid(warn_node):
			warn_node.progress = v
			warn_node.queue_redraw()
	, 0.0, 1.0, 1.0)
	
	if not is_inside_tree() or get_tree() == null:
		if is_instance_valid(warn_node): warn_node.queue_free()
		is_performing_attack = false
		return
	get_tree().create_timer(1.0).timeout.connect(func():
		if is_dead or not is_inside_tree():
			if is_instance_valid(warn_node):
				warn_node.queue_free()
			is_performing_attack = false
			return
		if is_instance_valid(warn_node):
			if AudioManager:
				AudioManager.play_sfx("boss_hit")
			var vp := get_viewport()
			var cam = vp.get_camera_2d() if vp else null
			if cam and cam.has_method("apply_impact"):
				cam.apply_boss_attack_impact()
				
			# Check if player is inside eruption zone
			if is_instance_valid(player_ref):
				var dist := warn_node.global_position.distance_to(player_ref.global_position)
				if dist <= 80.0 and player_ref.has_method("take_player_damage"):
					player_ref.take_player_damage(30.0 * damage_multiplier)
			warn_node.queue_free()
		_play_attack_recovery(Vector2.UP, 1.65)
		is_performing_attack = false
	)

# Attack 2: Telegraphed Charge Dash with directional guide line
func _attack_abyssal_charge() -> void:
	if not is_instance_valid(player_ref) or not is_inside_tree():
		is_performing_attack = false
		return
		
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
		
	var charge_dir := (player_ref.global_position - global_position).normalized()
	
	# Draw directional telegraph line
	var line_node := ChargeLineTelegraph.new()
	line_node.charge_dir = charge_dir
	line_node.z_index = -1
	add_child(line_node)
	
	# 0.8s charging windup pulse; physics and collision remain on the boss body.
	_play_authored_animation("attack", true)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, charge_dir, 0.8, Vector2(1.18, 0.88))
	
	if not is_inside_tree() or get_tree() == null:
		if is_instance_valid(line_node): line_node.queue_free()
		is_performing_attack = false
		return
	get_tree().create_timer(0.8).timeout.connect(func():
		if is_instance_valid(line_node):
			line_node.queue_free()
		if is_dead or not is_inside_tree():
			is_performing_attack = false
			return
		velocity = charge_dir * 520.0
		var charge_time := 0.48
		var timer := 0.0
		while timer < charge_time:
			if not is_inside_tree() or is_dead or get_tree() == null: break
			move_and_slide()
			# Check contact with player
			if is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) < 58.0:
				player_ref.take_player_damage(26.0 * damage_multiplier)
				break
			await get_tree().physics_frame
			timer += get_physics_process_delta_time()
		velocity = Vector2.ZERO
		_play_attack_recovery(charge_dir, 1.9)
		is_performing_attack = false
	)

# Attack 3: Nova Ring (360 Projectile Burst)
func _attack_nova_ring() -> void:
	if not is_inside_tree():
		return
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
	_play_authored_animation("attack", true)
		
	# Charge flare
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(2.0, 0.5, 0.8, 1.0), 0.3)
	tween.tween_property(sprite, "modulate", Color(1.5, 0.35, 0.35, 1.0) if is_enraged else Color(1.0, 1.0, 1.0, 1.0), 0.3)
	
	if not is_inside_tree() or get_tree() == null:
		is_performing_attack = false
		return
	get_tree().create_timer(0.6).timeout.connect(func():
		if is_dead or not is_inside_tree():
			is_performing_attack = false
			return
		var count: int = 18 if is_final_phase else (14 if is_enraged else 11)
		var parent_node := get_parent()
		if not parent_node:
			is_performing_attack = false
			return
		for i in range(count):
			if not ProjectileController.can_spawn_projectile():
				break
			var angle := (TAU / float(count)) * float(i)
			var dir := Vector2.RIGHT.rotated(angle)
			var proj := ProjectileController.new()
			parent_node.add_child(proj)
			proj.global_position = global_position
			proj.setup(14.0 * damage_multiplier, false, dir, 320.0, "enemy", false)
		if AudioManager:
			AudioManager.play_sfx("proj_launch")
		_play_attack_recovery(Vector2.UP, 1.55)
		is_performing_attack = false
	)


func _attack_abyssal_cross() -> void:
	if not is_inside_tree():
		return
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
	_play_authored_animation("attack", true)
	var parent_node := get_parent()
	if not parent_node:
		is_performing_attack = false
		return
	var cross_telegraph := CrossTelegraphVisual.new()
	cross_telegraph.global_position = global_position
	cross_telegraph.z_index = -1
	parent_node.add_child(cross_telegraph)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, Vector2.UP, 0.48, Vector2(1.12, 0.9))
	if not is_inside_tree() or get_tree() == null:
		if is_instance_valid(cross_telegraph): cross_telegraph.queue_free()
		is_performing_attack = false
		return
	get_tree().create_timer(0.65).timeout.connect(func():
		if is_instance_valid(cross_telegraph):
			cross_telegraph.queue_free()
		if is_dead or not is_inside_tree():
			is_performing_attack = false
			return
		var parent_n := get_parent()
		if not parent_n:
			is_performing_attack = false
			return
		var damage: float = (20.0 if is_enraged else 16.0) * damage_multiplier
		for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
			if not ProjectileController.can_spawn_projectile():
				break
			var projectile := ProjectileController.new()
			parent_n.add_child(projectile)
			projectile.global_position = global_position
			projectile.setup(damage, false, Vector2.RIGHT.rotated(angle), 400.0, "enemy", false)
		if AudioManager:
			AudioManager.play_sfx("proj_launch")
		_play_attack_recovery(Vector2.UP, 1.75)
		is_performing_attack = false
	)

static func get_attack_pattern_name(index: int) -> String:
	var patterns: Array[String] = ["void_eruption", "abyssal_charge", "nova_ring", "abyssal_cross"]
	return patterns[posmod(index, patterns.size())]


func take_damage(amount: float, is_crit: bool) -> void:
	if is_dead or amount <= 0.0 or not is_inside_tree():
		return
	GameManager.record_damage_dealt(amount, is_crit)
	hp = maxf(0.0, hp - amount)
	boss_hp_changed.emit(hp, max_hp)
	
	var parent_node := get_parent()
	if parent_node:
		var dmg_num := DamageNumber.new()
		parent_node.add_child(dmg_num)
		dmg_num.setup(amount, is_crit, global_position + Vector2(0, -20))
	
	var recoil_direction := Vector2.UP
	if is_instance_valid(player_ref):
		recoil_direction = global_position - player_ref.global_position
	_play_authored_animation("hurt", true)
	# Final phase is announced at 25% HP and intensifies the fight's feedback.
	if not is_final_phase and (hp / max_hp) <= 0.25:
		_enter_final_phase()
	# Boss impacts carry more weight and recover to a subtle enrage tint when active.
	var boss_hit_tint := Color(1.0, 0.78, 0.78, 1.0) if is_enraged else Color.WHITE
	CombatSpriteFeedbackClass.play_hit(visual_root, recoil_direction, 1.38, boss_hit_tint)
	
	if is_crit:
		if AudioManager: AudioManager.play_sfx("crit_hit")
	else:
		if AudioManager: AudioManager.play_sfx("boss_hit")
		
	if hp <= 0.0:
		_on_boss_death()

func _claim_boss_defeat() -> bool:
	if is_dead:
		return false
	is_dead = true
	return true

func _on_boss_death() -> void:
	if not _claim_boss_defeat():
		return
	# Stop boss combat/collision immediately; keep only the death presentation alive.
	velocity = Vector2.ZERO
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred("disabled", true)
	if is_inside_tree():
		var vp := get_viewport()
		var cam = vp.get_camera_2d() if vp else null
		if cam and cam.has_method("apply_impact"):
			cam.apply_boss_defeat_impact()
		
	# Award floor victory rewards
	if SaveManager:
		SaveManager.record_daily_mission_progress("enemy_slayer", 1)
		SaveManager.record_daily_mission_progress("boss_hunter", 1)
		SaveManager.record_achievement_progress("abyssal_slayer", 1)
		SaveManager.record_achievement_progress("lord_breaker", 1)
	GameManager.add_run_shades(15)
	
	var parent_node := get_parent()
	if is_inside_tree() and parent_node:
		# Spawn boss gold shower
		for i in range(10):
			var coin = CoinPickupClass.new()
			parent_node.call_deferred("add_child", coin)
			coin.setup(6, global_position + Vector2(randf_range(-30, 30), randf_range(-20, 20)))
			
		# Spawn boss celestial XP crystals
		for i in range(3):
			var xp_crystal = XpPickupClass.new()
			parent_node.call_deferred("add_child", xp_crystal)
			xp_crystal.setup(50.0, global_position + Vector2(randf_range(-40, 40), randf_range(-30, 30)))
		if GameManager.floor_number == 1:
			var guardian_gear_id := FloorOneLootDirectorClass.roll_guardian_drop()
			var gear_drop := GearPickupClass.new()
			parent_node.call_deferred("add_child", gear_drop)
			gear_drop.setup(guardian_gear_id, global_position + Vector2(0, 42))
		
	boss_defeated.emit()
	GameManager.complete_current_level()
	
	# Dramatic boss dissolve is visual-only; rewards and level completion already fired above.
	_play_authored_animation("death", true)
	var death_tween := CombatSpriteFeedbackClass.play_death(
		visual_root,
		0.85,
		Vector2(1.3, 1.3),
		Vector2(0.16, 0.16)
	)
	if is_instance_valid(shadow_sprite):
		var shadow_tween := shadow_sprite.create_tween()
		shadow_tween.tween_property(shadow_sprite, "modulate:a", 0.0, 0.85)
	if death_tween:
		death_tween.finished.connect(queue_free)
	else:
		queue_free()
