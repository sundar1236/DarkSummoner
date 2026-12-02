class_name EnemyController
extends CharacterBody2D

const CoinPickupClass = preload("res://scripts/combat/coin_pickup.gd")
const XpPickupClass = preload("res://scripts/combat/xp_pickup.gd")
const GearPickupClass = preload("res://scripts/combat/gear_pickup.gd")
const FloorOneLootDirectorClass = preload("res://scripts/combat/floor_one_loot_director.gd")
const CombatSpriteFeedbackClass = preload("res://scripts/combat/combat_sprite_feedback.gd")
const EnemyBossSpriteAnimationClass = preload("res://scripts/combat/enemy_boss_sprite_animation.gd")
const DirectionalSprite8Class = preload("res://scripts/combat/directional_sprite_8.gd")

class EliteAuraVisual extends Node2D:
	var enemy_ref: CharacterBody2D
	func _draw() -> void:
		if not is_instance_valid(enemy_ref): return
		var r: float = (48.0 if enemy_ref.enemy_type == "mini_boss" else 32.0) + sin(enemy_ref.anim_time * 5.0) * 2.0
		var ring_center := Vector2(0, 26) if enemy_ref.enemy_type == "mini_boss" else Vector2(0, 20)
		draw_arc(ring_center, r, 0.0, TAU, 32, Color(1.0, 0.75, 0.2, 0.65), 3.0)
		draw_circle(ring_center, r * 0.95, Color(1.0, 0.3, 0.1, 0.12))

class DangerRingTelegraph extends Node2D:
	var danger_radius: float = 112.0
	var pulse_time: float = 0.0
	func _process(delta: float) -> void:
		pulse_time += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(pulse_time * 13.0)
		var ring_alpha := lerpf(0.68, 1.0, pulse)
		var ring_width := lerpf(3.5, 6.0, pulse)
		draw_circle(Vector2.ZERO, danger_radius, Color(0.9, 0.08, 0.12, 0.12 + pulse * 0.12))
		draw_arc(Vector2.ZERO, danger_radius, 0.0, TAU, 48, Color(1.0, 0.28, 0.22, ring_alpha), ring_width)
		draw_arc(Vector2.ZERO, danger_radius * lerpf(0.78, 0.86, pulse), 0.0, TAU, 48, Color(1.0, 0.48, 0.3, 0.28 + pulse * 0.2), 2.0)
		for i in range(8):
			var angle := TAU * float(i) / 8.0
			var direction := Vector2.RIGHT.rotated(angle)
			draw_line(direction * (danger_radius - 10.0), direction * (danger_radius + 5.0), Color(1.0, 0.62, 0.35, 0.95), 3.0)
		draw_circle(Vector2.ZERO, 8.0, Color(1.0, 0.2, 0.2, 0.55))

class LineTelegraphVisual extends Node2D:
	var dir: Vector2 = Vector2.RIGHT
	var length: float = 260.0
	var col: Color = Color(1.0, 0.25, 0.35, 0.65)
	var pulse_time: float = 0.0
	func _process(delta: float) -> void:
		pulse_time += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(pulse_time * 16.0)
		var perp := dir.orthogonal().normalized()
		draw_line(perp * 9.0, dir * length + perp * 9.0, Color(1.0, 0.12, 0.18, 0.18 + pulse * 0.18), 18.0)
		draw_line(Vector2.ZERO, dir * length, Color(1.0, 0.12, 0.18, 0.35 + pulse * 0.3), 7.0)
		draw_line(Vector2.ZERO, dir * length, col, 3.0 + pulse * 1.5)
		draw_line(Vector2.ZERO, dir * length, Color(1.0, 0.82, 0.62, 0.7 + pulse * 0.25), 1.5)
		draw_circle(dir * length, 9.0 + pulse * 3.0, Color(1.0, 0.3, 0.2, 0.7 + pulse * 0.25))
		draw_arc(dir * length, 16.0 + pulse * 4.0, 0.0, TAU, 24, Color(1.0, 0.48, 0.3, 0.75 + pulse * 0.2), 2.0)

class EnemyDeathBurstVFX extends Node2D:
	var age: float = 0.0
	var duration: float = 0.28
	var tint: Color = Color(0.72, 0.88, 1.0, 1.0)
	var shard_count: int = 10
	func _process(delta: float) -> void:
		age += delta
		if age >= duration:
			queue_free()
			return
		queue_redraw()
	func _draw() -> void:
		var t := clampf(age / duration, 0.0, 1.0)
		var fade := 1.0 - t
		var radius := lerpf(8.0, 38.0, t)
		var core := tint
		core.a = fade * 0.8
		draw_circle(Vector2.ZERO, lerpf(7.0, 1.0, t), core)
		for i in range(shard_count):
			var angle := TAU * float(i) / float(shard_count) + 0.13
			var dir := Vector2.RIGHT.rotated(angle)
			var inner := radius * 0.35
			var outer := radius + (6.0 if i % 2 == 0 else -2.0)
			var shard_color := tint
			shard_color.a = fade * (0.9 if i % 2 == 0 else 0.55)
			draw_line(dir * inner, dir * outer, shard_color, 3.0 if i % 3 == 0 else 2.0, true)
			if i % 2 == 0:
				draw_circle(dir * outer, lerpf(3.0, 0.8, t), shard_color)

class EliteStrikeTelegraph extends Node2D:
	var pulse_time: float = 0.0
	var strike_radius: float = 52.0
	func _process(delta: float) -> void:
		pulse_time += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(pulse_time * 15.0)
		var radius := strike_radius * lerpf(0.92, 1.0, pulse)
		var gold := Color(1.0, 0.66, 0.16, 0.7 + pulse * 0.25)
		draw_circle(Vector2.ZERO, radius, Color(1.0, 0.55, 0.12, 0.1 + pulse * 0.1))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, gold, 4.0)
		draw_arc(Vector2.ZERO, radius * 0.68, 0.0, TAU, 40, Color(1.0, 0.82, 0.34, 0.35), 2.0)
		for i in range(8):
			var angle := TAU * float(i) / 8.0
			var direction := Vector2.RIGHT.rotated(angle)
			draw_line(direction * (radius - 7.0), direction * (radius + 6.0), gold, 3.0)
		draw_circle(Vector2.ZERO, 5.0, Color(1.0, 0.85, 0.28, 0.75))

class ChargeTelegraphVisual extends Node2D:
	var dir: Vector2 = Vector2.RIGHT
	var pulse_time: float = 0.0
	func _process(delta: float) -> void:
		pulse_time += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(pulse_time * 18.0)
		var perp := dir.orthogonal().normalized()
		var end_point := dir * 320.0
		var warning_color := Color(1.0, 0.28, 0.18, 0.72 + pulse * 0.25)
		draw_line(perp * 14.0, end_point + perp * 14.0, Color(1.0, 0.2, 0.12, 0.16 + pulse * 0.12), 28.0)
		draw_line(-perp * 14.0, end_point - perp * 14.0, Color(1.0, 0.2, 0.12, 0.16 + pulse * 0.12), 28.0)
		draw_line(Vector2.ZERO, end_point, Color(1.0, 0.12, 0.1, 0.3 + pulse * 0.25), 9.0)
		draw_line(Vector2.ZERO, end_point, warning_color, 4.0 + pulse * 2.0)
		draw_line(Vector2.ZERO, end_point, Color(1.0, 0.82, 0.58, 0.7 + pulse * 0.25), 1.5)
		draw_circle(end_point, 10.0 + pulse * 3.0, warning_color)
		draw_arc(end_point, 20.0 + pulse * 4.0, 0.0, TAU, 24, Color(1.0, 0.5, 0.3, 0.75 + pulse * 0.2), 3.0)

# Unified 2.5D enemy controller for swarmers, ranged cultists, charging hunters, and elite brutes.
# Features distinct telegraph indicators, elite visual auras, crisp hit-flashes, and coin drops.

signal enemy_defeated(enemy_node: Node2D)

@export var enemy_type: String = "swarmer" # "swarmer", "cultist", "charger", "elite"
var max_hp: float = 45.0
var hp: float = 45.0
var is_dead: bool = false
var move_speed: float = 140.0
var contact_damage: float = 12.0
var ranged_damage: float = 14.0
var attack_cooldown: float = 1.4
var attack_timer: float = 0.0
var is_telegraphing: bool = false
var is_charging: bool = false
var charge_direction: Vector2 = Vector2.ZERO
var charge_timer: float = 0.0
var charge_speed: float = 430.0
var charge_hit_player: bool = false

var gold_reward: int = 4
var shade_reward: int = 1

var player_ref: Node2D
var shadow_sprite: Sprite2D
var sprite: Sprite2D
var visual_root: Node2D
var enemy_8dir: DirectionalSprite8Class
var _model_ready: bool = false
var _current_floor: int = 1
var authored_animator: Node
var authored_animation_active: bool = false
var authored_locked_clip: String = ""
var _model_attack_timer: float = 0.0
var health_bar: ProgressBar
var elite_aura: Node2D
var burn_stacks: int = 0
var burn_timer: float = 0.0
var burn_tick_damage: float = 5.0

var anim_time: float = 0.0
var lunge_offset: Vector2 = Vector2.ZERO
var cultist_strafe_sign: float = 1.0
var cultist_strafe_timer: float = 0.0
var cultist_strafe_interval: float = 1.35

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 2 # Layer 2: Enemy
	collision_mask = 1 | 4 | 16 # Player, PlayerProjectile, Walls
	
	_setup_visuals()
	_init_stats()

func _setup_visuals() -> void:
	# 1. Ground contact shadow
	shadow_sprite = Sprite2D.new()
	shadow_sprite.texture = TextureLoader.get_texture("res://assets/sprites/vfx/ground_shadow.png")
	shadow_sprite.modulate = Color(1.0, 1.0, 1.0, 0.7)
	shadow_sprite.z_index = -1
	add_child(shadow_sprite)
	
	# 2. Main Enemy Sprite on a presentation-only wrapper.
	visual_root = Node2D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)
	sprite = Sprite2D.new()
	visual_root.add_child(sprite)

	var s8 := DirectionalSprite8Class.new()
	s8.name = "Enemy8DirSprite"
	s8.visible = false
	enemy_8dir = s8
	visual_root.add_child(s8)
	
	# 3. Collision shape
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 16.0
	col.shape = shape
	add_child(col)
	
	# 4. Clean arched Health bar
	health_bar = ProgressBar.new()
	health_bar.show_percentage = false
	health_bar.size = Vector2(40, 5)
	health_bar.position = Vector2(-20, -28)
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(health_bar)
	_apply_enemy_health_bar_style(1.0)

func _resolve_authored_actor_id() -> String:
	match enemy_type:
		"swarmer", "cultist", "charger":
			return enemy_type
		"elite":
			return "elite_brute"
		"mini_boss":
			return "abyssal_champion"
		_:
			return enemy_type

func _setup_authored_animation() -> void:
	var manifest_path := "res://assets/art/enemies/source/manifest.json"
	if not FileAccess.file_exists(manifest_path) or not is_instance_valid(visual_root):
		return
	authored_animator = EnemyBossSpriteAnimationClass.new()
	authored_animator.name = "AuthoredSpriteAnimation"
	visual_root.add_child(authored_animator)
	var authored_actor_id := _resolve_authored_actor_id()
	authored_animation_active = authored_animator.setup_from_manifest(manifest_path, authored_actor_id, "enemy")
	if authored_animation_active:
		sprite.visible = false
		_play_authored_animation("idle")
	else:
		authored_animator.queue_free()
		authored_animator = null

func _play_model_animation(clip: String) -> void:
	if clip == "attack":
		_model_attack_timer = _get_attack_pose_duration()
	if _model_ready and is_instance_valid(enemy_8dir):
		if clip == "attack":
			enemy_8dir.trigger_attack_pulse()

func _get_attack_pose_duration() -> float:
	match enemy_type:
		"swarmer":
			return 0.24
		"cultist":
			return 0.36
		"charger":
			return 0.46
		"elite":
			return 0.34
		"mini_boss":
			return 0.5
	return 0.32

func _setup_8dir_enemy_visual(p_floor: int) -> void:
	if not is_instance_valid(enemy_8dir):
		return
	var floor_idx := posmod(maxi(p_floor, 1) - 1, 5) + 1
	var role := "swarmer"
	var target_h := 72.0
	var foot_y := 18.0
	match enemy_type:
		"swarmer":
			role = "swarmer"
			target_h = 68.0
			foot_y = 16.0
		"cultist":
			role = "cultist"
			target_h = 80.0
			foot_y = 20.0
		"charger":
			role = "charger"
			target_h = 78.0
			foot_y = 18.0
		"elite":
			role = "elite"
			target_h = 104.0
			foot_y = 26.0
		"mini_boss":
			role = "elite"
			target_h = 132.0
			foot_y = 32.0
	var strip_path := "res://assets/art/enemies/8dir/f%d_%s_8dir.png" % [floor_idx, role]
	if enemy_8dir.setup(strip_path, target_h, foot_y):
		_model_ready = true
		enemy_8dir.visible = true
		if enemy_type == "mini_boss":
			enemy_8dir.set_tint(Color(1.08, 0.85, 0.85, 1.0))
		else:
			enemy_8dir.set_tint(Color.WHITE)
		if is_instance_valid(sprite):
			sprite.visible = false
	else:
		_model_ready = false
		enemy_8dir.visible = false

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
	var model_clip := "attack" if _model_attack_timer > 0.0 else locomotion_clip
	if _model_ready and is_instance_valid(enemy_8dir):
		var pose_clip := authored_locked_clip if not authored_locked_clip.is_empty() else model_clip
		enemy_8dir.update_pose(pose_clip, anim_time, delta, velocity, enemy_type)
	if not authored_animation_active or not is_instance_valid(authored_animator):
		return
	if not authored_locked_clip.is_empty():
		if authored_animator.is_one_shot_playing(authored_locked_clip):
			return
		authored_locked_clip = ""
	authored_animator.play(locomotion_clip)

func setup(p_type: String, p_floor: int) -> void:
	enemy_type = p_type
	_current_floor = p_floor
	_init_stats(p_floor)
	_setup_8dir_enemy_visual(p_floor)
	_setup_authored_animation()

func _init_stats(floor_scale: int = 1) -> void:
	var difficulty_mods: Dictionary = SaveManager.get_difficulty_multipliers() if SaveManager else {}
	var floor_step := maxi(floor_scale - 1, 0)
	var hp_mult := (1.0 + (float(floor_step) * 0.28)) * float(difficulty_mods.get("enemy_hp", 1.0))
	var floor_damage_mult := 1.0 + (float(floor_step) * 0.10)
	var damage_mult: float = float(difficulty_mods.get("enemy_damage", 1.0))
	var reward_mult: float = float(difficulty_mods.get("rewards", 1.0))
	match enemy_type:
		"swarmer":
			max_hp = 65.0 * hp_mult
			move_speed = 150.0
			contact_damage = 10.0
			gold_reward = 3
			shade_reward = 1
			if shadow_sprite:
				shadow_sprite.position = Vector2(0, 16)
				shadow_sprite.scale = Vector2(0.9, 0.9)
			if sprite:
				sprite.texture = TextureLoader.get_texture("res://assets/sprites/enemies/enemy_swarmer.png")
				sprite.scale = Vector2(0.42, 0.42)
				sprite.position = Vector2(0, -6)
		"cultist":
			max_hp = 90.0 * hp_mult
			move_speed = 100.0
			contact_damage = 8.0
			gold_reward = 5
			shade_reward = 1
			if shadow_sprite:
				shadow_sprite.position = Vector2(0, 20)
				shadow_sprite.scale = Vector2(1.0, 1.0)
			if sprite:
				sprite.texture = TextureLoader.get_texture("res://assets/sprites/enemies/enemy_cultist.png")
				sprite.position = Vector2(0, -6)
		"charger":
			max_hp = 145.0 * hp_mult
			move_speed = 105.0
			contact_damage = 20.0
			attack_cooldown = 3.2
			gold_reward = 7
			shade_reward = 2
			if shadow_sprite:
				shadow_sprite.position = Vector2(0, 18)
				shadow_sprite.scale = Vector2(1.0, 1.0)
			if sprite:
				sprite.texture = TextureLoader.get_texture("res://assets/sprites/enemies/enemy_swarmer.png")
				sprite.modulate = Color(1.0, 0.48, 0.32, 1.0)
				sprite.scale = Vector2(1.12, 1.12)
				sprite.position = Vector2(0, -8)
		"elite":
			max_hp = 320.0 * hp_mult
			move_speed = 85.0
			contact_damage = 22.0
			gold_reward = 15
			shade_reward = 4
			if shadow_sprite:
				shadow_sprite.position = Vector2(0, 26)
				shadow_sprite.scale = Vector2(1.4, 1.4)
			if sprite:
				sprite.texture = TextureLoader.get_texture("res://assets/sprites/enemies/enemy_elite.png")
				sprite.scale = Vector2(0.55, 0.55)
				sprite.position = Vector2(0, -14)
			if health_bar:
				health_bar.size = Vector2(56, 7)
				health_bar.position = Vector2(-28, -42)
			_setup_elite_aura()
		"mini_boss":
			max_hp = 580.0 * hp_mult
			move_speed = 72.0
			contact_damage = 26.0
			attack_cooldown = 4.0
			gold_reward = 30
			shade_reward = 6
			if shadow_sprite:
				shadow_sprite.position = Vector2(0, 32)
				shadow_sprite.scale = Vector2(1.8, 1.8)
			if sprite:
				sprite.texture = TextureLoader.get_texture("res://assets/sprites/enemies/enemy_elite.png")
				sprite.position = Vector2(0, -14)
				sprite.scale = Vector2(1.55, 1.55)
				sprite.modulate = Color(0.9, 0.42, 0.38, 1.0)
			if health_bar:
				health_bar.size = Vector2(76, 9)
				health_bar.position = Vector2(-38, -54)
			_setup_elite_aura()
			
	contact_damage *= damage_mult * floor_damage_mult
	ranged_damage = 14.0 * damage_mult * floor_damage_mult
	gold_reward = maxi(1, roundi(float(gold_reward) * reward_mult))
	hp = max_hp
	if health_bar:
		health_bar.max_value = max_hp
		health_bar.value = hp

func _setup_elite_aura() -> void:
	if elite_aura:
		return
	var aura := EliteAuraVisual.new()
	aura.z_index = -1
	aura.enemy_ref = self
	elite_aura = aura
	add_child(elite_aura)
	
	# Crown badge over elite health bar
	var crown := Label.new()
	crown.text = "☠ ABYSSAL CHAMPION" if enemy_type == "mini_boss" else "👑 ELITE"
	crown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crown.add_theme_font_size_override("font_size", 10)
	crown.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25, 1.0))
	crown.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1.0))
	crown.size = Vector2(110, 16) if enemy_type == "mini_boss" else Vector2(60, 14)
	crown.position = Vector2(-55, -72) if enemy_type == "mini_boss" else Vector2(-30, -58)
	crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crown)

func _get_room_aware_velocity(desired: Vector2) -> Vector2:
	for layout in get_tree().get_nodes_in_group("arena_room_layout"):
		if is_instance_valid(layout) and layout.has_method("get_steered_velocity"):
			return layout.get_steered_velocity(global_position, desired, 22.0)
	return desired

func _physics_process(delta: float) -> void:
	anim_time += delta
	_model_attack_timer = maxf(0.0, _model_attack_timer - delta)
	if elite_aura and not is_dead:
		elite_aura.queue_redraw()
		
	if not is_instance_valid(player_ref):
		var p_nodes := get_tree().get_nodes_in_group("player")
		if not p_nodes.is_empty():
			player_ref = p_nodes[0]
			
	_handle_burn(delta)
	if is_dead:
		return
	
	if not is_instance_valid(player_ref):
		return
		
	var dist := global_position.distance_to(player_ref.global_position)
	var dir := (player_ref.global_position - global_position).normalized()
	
	attack_timer += delta
	
	# Keep authored clip state synchronized without changing enemy movement or timing.
	_update_authored_locomotion(delta)
	# 8-Directional and horizontal facing
	if not is_telegraphing:
		var face_dir := velocity if velocity.length_squared() > 9.0 else dir
		if is_instance_valid(enemy_8dir) and _model_ready:
			enemy_8dir.set_facing_vector(face_dir)
		if abs(dir.x) > 0.05:
			sprite.flip_h = (dir.x < 0.0)
		
	match enemy_type:
		"swarmer":
			velocity = _get_room_aware_velocity(dir * move_speed)
			move_and_slide()
			# Scuttling crawling bob
			sprite.rotation = sin(anim_time * 16.0) * 0.12
			sprite.position = Vector2(0, -4.0 + abs(sin(anim_time * 14.0)) * 2.5) + lunge_offset
			
			if dist < 34.0 and attack_timer >= attack_cooldown:
				_lunge_attack(dir)
				_deal_player_damage(contact_damage)
				attack_timer = 0.0
				
		"cultist":
			if not is_telegraphing:
				cultist_strafe_timer -= delta
				if cultist_strafe_timer <= 0.0:
					cultist_strafe_sign *= -1.0
					cultist_strafe_timer = cultist_strafe_interval
				if dist > 230.0:
					velocity = _get_room_aware_velocity(dir * move_speed)
				elif dist < 135.0:
					velocity = _get_room_aware_velocity(-dir * move_speed)
				else:
					var strafe_dir := dir.orthogonal() * cultist_strafe_sign
					var radial_correction := dir * clampf((dist - 185.0) / 55.0, -0.35, 0.35)
					velocity = _get_room_aware_velocity((strafe_dir + radial_correction).normalized() * move_speed * 0.72)
				move_and_slide()
			
			# Levitating hovering bob
			sprite.rotation = 0.0
			sprite.position = Vector2(0, -6.0 + sin(anim_time * 3.5) * 4.0) + lunge_offset
			
			if attack_timer >= attack_cooldown and not is_telegraphing:
				_telegraph_cultist_attack(dir)
				attack_timer = 0.0
				
		"charger":
			sprite.rotation = 0.0
			sprite.position = Vector2(0, -5.0 + abs(sin(anim_time * 9.0)) * 2.0) + lunge_offset
			if is_charging:
				velocity = _get_room_aware_velocity(charge_direction * charge_speed)
				move_and_slide()
				charge_timer -= delta
				if not charge_hit_player and is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) < 48.0:
					_deal_player_damage(contact_damage)
					charge_hit_player = true
					is_charging = false
					velocity = Vector2.ZERO
					_play_attack_recovery(charge_direction)
					attack_timer = 0.0
				elif charge_timer <= 0.0:
					is_charging = false
					velocity = Vector2.ZERO
					_play_attack_recovery(charge_direction)
					attack_timer = 0.0
			elif not is_telegraphing:
				if dist > 190.0:
					velocity = _get_room_aware_velocity(dir * move_speed)
				else:
					velocity = Vector2.ZERO
				move_and_slide()
				if attack_timer >= attack_cooldown:
					_telegraph_charger(dir)
					attack_timer = 0.0
			else:
				velocity = Vector2.ZERO

		"elite":
			if not is_telegraphing:
				velocity = _get_room_aware_velocity(dir * move_speed)
				move_and_slide()
			else:
				velocity = Vector2.ZERO
			# Heavy tectonic stomping motion
			sprite.rotation = sin(anim_time * 8.0) * 0.06
			sprite.position = Vector2(0, -10.0 + abs(sin(anim_time * 8.0)) * 3.0) + lunge_offset
			
			if dist < 48.0 and attack_timer >= attack_cooldown and not is_telegraphing:
				_telegraph_elite_strike(dir)
				attack_timer = 0.0
		"mini_boss":
			sprite.rotation = sin(anim_time * 5.0) * 0.045
			sprite.position = Vector2(0, -14.0 + abs(sin(anim_time * 4.0)) * 2.5) + lunge_offset
			if not is_telegraphing:
				velocity = _get_room_aware_velocity(dir * move_speed) if dist > 145.0 else Vector2.ZERO
				move_and_slide()
				if attack_timer >= attack_cooldown:
					attack_timer = 0.0
					_telegraph_mini_boss_slam()
			else:
				velocity = Vector2.ZERO

	# Smoothly decay lunge offset
	lunge_offset = lunge_offset.move_toward(Vector2.ZERO, 60.0 * delta)

func _telegraph_elite_strike(dir: Vector2) -> void:
	if is_dead or is_telegraphing or not is_instance_valid(player_ref) or not is_inside_tree():
		return
	is_telegraphing = true
	velocity = Vector2.ZERO
	var target_position := player_ref.global_position
	var strike_radius := 52.0
	var warning := EliteStrikeTelegraph.new()
	warning.strike_radius = strike_radius
	warning.global_position = target_position
	warning.z_index = -1
	var parent_node := get_parent()
	if not parent_node:
		is_telegraphing = false
		return
	parent_node.add_child(warning)
	_play_authored_animation("attack", true)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, dir, 0.38, Vector2(1.14, 0.86))
	if not is_inside_tree() or get_tree() == null:
		warning.queue_free()
		is_telegraphing = false
		return
	get_tree().create_timer(0.42).timeout.connect(func():
		if is_instance_valid(warning):
			warning.queue_free()
		if is_instance_valid(self) and is_inside_tree():
			if not is_dead and is_instance_valid(player_ref) and target_position.distance_to(player_ref.global_position) <= strike_radius:
				_deal_player_damage(contact_damage * 1.25)
				_lunge_attack(dir)
			_play_attack_recovery(dir)
			is_telegraphing = false
	)

func _telegraph_mini_boss_slam() -> void:
	if is_dead or is_telegraphing or not is_instance_valid(player_ref) or not is_inside_tree():
		return
	is_telegraphing = true
	velocity = Vector2.ZERO
	var target_position := player_ref.global_position
	var danger_radius := 112.0
	var warning := DangerRingTelegraph.new()
	warning.danger_radius = danger_radius
	warning.global_position = target_position
	warning.z_index = -1
	var parent_node := get_parent()
	if not parent_node:
		is_telegraphing = false
		return
	parent_node.add_child(warning)
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
	_play_authored_animation("attack", true)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, Vector2.UP, 0.52, Vector2(1.16, 0.84))
	if not is_inside_tree() or get_tree() == null:
		if is_instance_valid(warning): warning.queue_free()
		is_telegraphing = false
		return
	get_tree().create_timer(0.85).timeout.connect(func():
		if is_instance_valid(warning):
			warning.queue_free()
		if is_instance_valid(self) and is_inside_tree():
			if not is_dead and is_instance_valid(player_ref) and target_position.distance_to(player_ref.global_position) <= danger_radius:
				_deal_player_damage(contact_damage * 1.35)
			_play_attack_recovery(Vector2.UP)
			is_telegraphing = false
	)

func _play_attack_recovery(direction: Vector2) -> void:
	if not is_instance_valid(visual_root) or is_dead:
		return
	var intensity := 1.0
	match enemy_type:
		"elite":
			intensity = 1.2
		"mini_boss":
			intensity = 1.45
		"charger":
			intensity = 1.15
	CombatSpriteFeedbackClass.play_attack_recovery(visual_root, intensity, direction)


func _lunge_attack(dir: Vector2) -> void:
	_play_authored_animation("attack", true)
	lunge_offset = dir * 14.0
	_play_attack_recovery(dir)

func _telegraph_cultist_attack(dir: Vector2) -> void:
	if is_dead or is_telegraphing or not is_inside_tree():
		return
	is_telegraphing = true
	velocity = Vector2.ZERO
	
	# Create telegraph warning lane
	var telegraph := LineTelegraphVisual.new()
	telegraph.dir = dir
	telegraph.z_index = -1
	add_child(telegraph)
	
	# Casting windup animation pulse
	_play_authored_animation("attack", true)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, dir, 0.34, Vector2(1.12, 0.92))
	
	if not is_inside_tree() or get_tree() == null:
		if is_instance_valid(telegraph): telegraph.queue_free()
		is_telegraphing = false
		return
	get_tree().create_timer(0.34).timeout.connect(func():
		if is_instance_valid(telegraph):
			telegraph.queue_free()
		is_telegraphing = false
		if is_instance_valid(self) and is_inside_tree() and hp > 0.0:
			_fire_cultist_projectile(dir)
			_play_attack_recovery(dir)
	)


func _telegraph_charger(dir: Vector2) -> void:
	if is_dead or is_telegraphing or is_charging or not is_inside_tree():
		return
	is_telegraphing = true
	velocity = Vector2.ZERO
	charge_direction = dir.normalized()
	var warning := ChargeTelegraphVisual.new()
	warning.dir = charge_direction
	warning.z_index = -1
	add_child(warning)
	if AudioManager:
		AudioManager.play_sfx("boss_warning")
	_play_authored_animation("attack", true)
	CombatSpriteFeedbackClass.play_telegraph(visual_root, charge_direction, 0.44, Vector2(1.18, 0.82))
	if not is_inside_tree() or get_tree() == null:
		if is_instance_valid(warning): warning.queue_free()
		is_telegraphing = false
		return
	get_tree().create_timer(0.55).timeout.connect(func():
		if is_instance_valid(warning):
			warning.queue_free()
		if is_dead or not is_inside_tree():
			return
		is_telegraphing = false
		is_charging = true
		charge_timer = 0.55
		charge_hit_player = false
		if AudioManager:
			AudioManager.play_sfx("proj_launch")
	)


func _fire_cultist_projectile(dir: Vector2) -> void:
	if not ProjectileController.can_spawn_projectile():
		return
	var proj := ProjectileController.new()
	get_parent().add_child(proj)
	proj.global_position = global_position
	proj.setup(ranged_damage, false, dir, 320.0, "enemy", false)
	if AudioManager:
		AudioManager.play_sfx("proj_launch")

func _deal_player_damage(amount: float) -> void:
	if is_instance_valid(player_ref) and player_ref.has_method("take_player_damage"):
		player_ref.take_player_damage(amount)

func apply_burn(amount: float, duration: int) -> void:
	if is_dead or amount <= 0.0 or duration <= 0:
		return
	burn_stacks = maxi(burn_stacks, duration)
	burn_tick_damage = maxf(burn_tick_damage, amount)
	take_damage(amount, false)

func _handle_burn(delta: float) -> void:
	if burn_stacks <= 0:
		return
	burn_timer += delta
	if burn_timer >= 1.0:
		burn_timer = 0.0
		burn_stacks -= 1
		take_damage(burn_tick_damage, false)
		if burn_stacks <= 0:
			burn_tick_damage = 5.0


func _apply_enemy_health_bar_style(hp_ratio: float) -> void:
	if not health_bar:
		return
	var fill_color := Color(0.78, 0.22, 0.24, 1.0)
	if hp_ratio > 0.55:
		fill_color = Color(0.35, 0.82, 0.42, 1.0)
	elif hp_ratio > 0.25:
		fill_color = Color(0.96, 0.62, 0.22, 1.0)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.border_color = fill_color.lightened(0.2)
	fill_style.set_border_width_all(1)
	fill_style.set_corner_radius_all(2)
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color(0.045, 0.05, 0.07, 0.95)
	track_style.border_color = Color(0.24, 0.27, 0.32, 0.9)
	track_style.set_border_width_all(1)
	track_style.set_corner_radius_all(2)
	health_bar.add_theme_stylebox_override("fill", fill_style)
	health_bar.add_theme_stylebox_override("background", track_style)


func take_damage(amount: float, is_crit: bool) -> void:
	if is_dead or amount <= 0.0:
		return
	GameManager.record_damage_dealt(amount, is_crit)
	hp = maxf(0.0, hp - amount)
	if health_bar:
		health_bar.value = hp
		var hp_ratio: float = clampf(hp / max_hp, 0.0, 1.0) if max_hp > 0.0 else 0.0
		_apply_enemy_health_bar_style(hp_ratio)
		
	# Floating damage number
	var dmg_num := DamageNumber.new()
	get_parent().add_child(dmg_num)
	dmg_num.setup(amount, is_crit, global_position)
	
	# High-readability flash and recoil are isolated from the physics body.
	var recoil_direction := Vector2.UP
	if is_instance_valid(player_ref):
		recoil_direction = global_position - player_ref.global_position
	_play_authored_animation("hurt", true)
	# Enemy archetypes have distinct visual-only impact weight and recovery tint.
	var hit_intensity := 1.0
	var hit_tint := Color.WHITE
	match enemy_type:
		"swarmer":
			hit_intensity = 0.78
			hit_tint = Color(0.92, 0.98, 1.0, 1.0)
		"cultist":
			hit_intensity = 0.9
			hit_tint = Color(0.88, 1.0, 0.98, 1.0)
		"charger":
			hit_intensity = 1.12
			hit_tint = Color(1.0, 0.94, 0.86, 1.0)
		"elite":
			hit_intensity = 1.28
			hit_tint = Color(1.0, 0.9, 0.88, 1.0)
		"mini_boss":
			hit_intensity = 1.42
			hit_tint = Color(0.94, 0.88, 1.0, 1.0)
	CombatSpriteFeedbackClass.play_hit(visual_root, recoil_direction, hit_intensity, hit_tint)
	
	if is_crit:
		var viewport := get_viewport()
		var camera := viewport.get_camera_2d() if viewport else null
		if camera and camera.has_method("apply_critical_impact"):
			camera.apply_critical_impact()
		if AudioManager: AudioManager.play_sfx("crit_hit")
	else:
		if AudioManager: AudioManager.play_sfx("enemy_hit")
		
	if hp <= 0.0:
		_on_death()

func _spawn_enemy_death_burst() -> void:
	if not is_inside_tree() or not get_parent():
		return
	var burst := EnemyDeathBurstVFX.new()
	burst.global_position = global_position
	burst.z_index = 36
	match enemy_type:
		"swarmer":
			burst.tint = Color(0.72, 0.95, 0.88, 1.0)
		"cultist":
			burst.tint = Color(0.65, 0.9, 1.0, 1.0)
		"charger":
			burst.tint = Color(1.0, 0.62, 0.35, 1.0)
		"elite":
			burst.tint = Color(1.0, 0.78, 0.3, 1.0)
		"mini_boss":
			burst.tint = Color(0.88, 0.56, 1.0, 1.0)
	get_parent().add_child(burst)

func _on_death() -> void:
	if is_dead:
		return
	is_dead = true
	# Immediately retire the enemy from combat before its visual dissolve finishes.
	velocity = Vector2.ZERO
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred("disabled", true)
	if is_instance_valid(health_bar):
		health_bar.hide()
	if is_instance_valid(elite_aura):
		elite_aura.hide()
	if is_instance_valid(shadow_sprite):
		shadow_sprite.hide()
	if SaveManager:
		SaveManager.record_daily_mission_progress("enemy_slayer", 1)
		SaveManager.record_achievement_progress("abyssal_slayer", 1)
	var player_stats: Dictionary = GameManager.get_player_effective_stats()
	var kill_heal: float = float(player_stats.get("hp_on_kill", 0.0))
	if kill_heal > 0.0:
		GameManager.heal_player(kill_heal)
	GameManager.add_run_shades(shade_reward)
	if AudioManager:
		AudioManager.play_sfx("enemy_death")
	enemy_defeated.emit(self)
	_spawn_enemy_death_burst()
	
	# Spawn collectible gold coins that pop and magnetize
	var parent_node := get_parent()
	if is_inside_tree() and parent_node:
		var coin_count := clampi(gold_reward, 1, 5)
		for i in range(coin_count):
			var coin = CoinPickupClass.new()
			parent_node.call_deferred("add_child", coin)
			coin.setup(int(ceil(float(gold_reward) / float(coin_count))), global_position)
			
		# Spawn collectible celestial XP soul crystals
		var xp_val: float = 10.0
		if enemy_type == "cultist": xp_val = 14.0
		elif enemy_type == "charger": xp_val = 20.0
		elif enemy_type == "elite": xp_val = 38.0
		elif enemy_type == "mini_boss": xp_val = 55.0
		var xp_crystal = XpPickupClass.new()
		parent_node.call_deferred("add_child", xp_crystal)
		xp_crystal.setup(xp_val, global_position)
		if _current_floor == 1:
			var gear_drop_id := FloorOneLootDirectorClass.roll_enemy_drop(enemy_type)
			if not gear_drop_id.is_empty():
				var gear_drop := GearPickupClass.new()
				parent_node.call_deferred("add_child", gear_drop)
				gear_drop.setup(gear_drop_id, global_position + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0)))
	
	# Death dissolve animates only the visual wrapper; collision and rewards stay unchanged.
	_play_authored_animation("death", true)
	var death_tween := CombatSpriteFeedbackClass.play_death(visual_root, 0.32)
	if death_tween:
		death_tween.finished.connect(queue_free)
	else:
		queue_free()
