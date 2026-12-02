class_name PlayerController
extends CharacterBody2D

const CharacterAnimationControllerClass = preload("res://scripts/combat/character_animation_controller.gd")
const CharacterVisualContractClass = preload("res://scripts/combat/character_visual_contract.gd")
const OverheadHealthBarClass = preload("res://scripts/combat/overhead_health_bar.gd")
const DirectionalSprite8Class = preload("res://scripts/combat/directional_sprite_8.gd")

const HERO_8DIR_STRIPS: Dictionary = {
	"kael_varyn": "res://assets/art/characters/8dir/kael_varyn_8dir.png",
	"shadow_hunter": "res://assets/art/characters/8dir/shadow_hunter_8dir.png",
	"storm_reaper": "res://assets/art/characters/8dir/storm_reaper_8dir.png",
	"soul_binder": "res://assets/art/characters/8dir/soul_binder_8dir.png",
	"death_knight": "res://assets/art/characters/8dir/death_knight_8dir.png",
	"1": "res://assets/art/characters/8dir/soul_binder_8dir.png",
	"summaner": "res://assets/art/characters/8dir/soul_binder_8dir.png"
}

const HERO_MULTI_STATE_STRIPS: Dictionary = {
	"kael_varyn": {
		"idle": {"path": "res://assets/art/characters/kael_varyn/strips/idle_8dir.png", "hframes": 8, "directional_8": true},
		"run": {"path": "res://assets/art/characters/kael_varyn/strips/run_8dir.png", "hframes": 8, "directional_8": true},
		"attack": {"path": "res://assets/art/characters/kael_varyn/strips/attack_8dir.png", "hframes": 8, "directional_8": true},
		"dodge": {"path": "res://assets/art/characters/kael_varyn/strips/dodge_8dir.png", "hframes": 8, "directional_8": true},
		"hurt": {"path": "res://assets/art/characters/kael_varyn/strips/hurt_8dir.png", "hframes": 8, "directional_8": true},
		"skill": {"path": "res://assets/art/characters/kael_varyn/strips/skill_frames.png", "hframes": 8, "directional_8": false},
		"defeat": {"path": "res://assets/art/characters/kael_varyn/strips/defeat_frames.png", "hframes": 6, "directional_8": false},
		"victory": {"path": "res://assets/art/characters/kael_varyn/strips/victory_frames.png", "hframes": 8, "directional_8": false}
	},
	"shadow_hunter": {
		"idle": {"path": "res://assets/art/characters/shadow_hunter/idle/shadow_hunter_idle_5dir.png", "hframes": 4, "vframes": 5, "directional_5": true, "fps": 6.0, "loop": true},
		"run": {"path": "res://assets/art/characters/shadow_hunter/run/shadow_hunter_run_5dir.png", "hframes": 6, "vframes": 5, "directional_5": true, "fps": 12.0, "loop": true},
		"attack": {"path": "res://assets/art/characters/shadow_hunter/attack/shadow_hunter_attack_01_5dir.png", "hframes": 4, "vframes": 5, "directional_5": true, "fps": 14.0, "loop": true},
		"skill": {"path": "res://assets/art/characters/shadow_hunter/skill/shadow_hunter_skill_01_5dir.png", "hframes": 6, "vframes": 5, "directional_5": true, "fps": 12.0, "loop": false},
		"dodge": {"path": "res://assets/art/characters/shadow_hunter/dodge/shadow_hunter_dodge_5dir.png", "hframes": 4, "vframes": 5, "directional_5": true, "fps": 16.0, "loop": false},
		"hurt": {"path": "res://assets/art/characters/shadow_hunter/hurt/shadow_hunter_hurt_5dir.png", "hframes": 4, "vframes": 5, "directional_5": true, "fps": 14.0, "loop": false},
		"defeat": {"path": "res://assets/art/characters/shadow_hunter/death/shadow_hunter_death_5dir.png", "hframes": 6, "vframes": 5, "directional_5": true, "fps": 10.0, "loop": false},
		"victory": {"path": "res://assets/art/characters/shadow_hunter/victory/shadow_hunter_victory_5dir.png", "hframes": 4, "vframes": 5, "directional_5": true, "fps": 8.0, "loop": true}
	}
}

# Optional generated character scenes. Missing files intentionally keep the legacy sprite.
const AUTHORED_CHARACTER_SCENES: Dictionary = {
	"kael_varyn": "res://scenes/characters/kael_varyn_visual.tscn",
	"shadow_hunter": "res://scenes/characters/shadow_hunter_visual.tscn",
	"storm_reaper": "res://scenes/characters/storm_reaper_visual.tscn",
	"soul_binder": "res://scenes/characters/soul_binder_visual.tscn"
}

# Lone Hunter player controller for Abyssal Altar.
# Handles Archero 2-style stutter-step auto-aiming & movement, 3-stage combo attacks,
# state-driven 2.5D chibi animations, overhead floating health bar, weapon sockets,
# character-specific visual ambience (Shadow Hunter streaks, Storm Reaper lightning sparks,
# Soul Binder orbiting spirit companion), dodge shadow afterimages, and active skills.

# Visual Helper Classes for safe canvas drawing
class GroundRingVisual extends Node2D:
	var player_ref: Node2D
	func _draw() -> void:
		var col := Color(0.8, 0.4, 1.0, 0.4)
		if GameManager.current_character:
			col = Color(GameManager.current_character.primary_color.r, GameManager.current_character.primary_color.g, GameManager.current_character.primary_color.b, 0.35)
		draw_arc(Vector2(0, 22), 22.0, 0.0, TAU, 32, col, 1.5, true)

class AimReticleVisual extends Node2D:
	var player_ref: CharacterBody2D
	func _draw() -> void:
		if not is_instance_valid(player_ref) or not player_ref.is_attacking:
			return
		var line_len := 46.0
		var col := Color(0.8, 0.4, 1.0, 0.65)
		if GameManager.current_character:
			col = Color(GameManager.current_character.primary_color.r, GameManager.current_character.primary_color.g, GameManager.current_character.primary_color.b, 0.75)
		draw_line(Vector2(14, 0), Vector2(line_len, 0), col, 2.0)
		draw_circle(Vector2(line_len, 0), 3.5, Color(1.0, 1.0, 1.0, 0.9))
		draw_arc(Vector2(line_len, 0), 6.0, 0.0, TAU, 16, col, 1.5, true)

class SpiritWispVisual extends Node2D:
	var player_ref: CharacterBody2D
	func _draw() -> void:
		if not is_instance_valid(player_ref):
			return
		var orbit_angle: float = player_ref.anim_time * 3.2
		var wisp_pos := Vector2(cos(orbit_angle) * 36.0, -16.0 + sin(orbit_angle) * 12.0)
		draw_circle(wisp_pos, 8.0, Color(0.2, 0.95, 0.6, 0.35))
		draw_circle(wisp_pos, 4.5, Color(0.5, 1.0, 0.8, 0.9))
		draw_circle(wisp_pos + Vector2(1, -1), 1.8, Color(1.0, 1.0, 1.0, 0.95))
		var tail_pos := wisp_pos - Vector2(cos(orbit_angle + 0.3), sin(orbit_angle + 0.3)) * 6.0
		draw_circle(tail_pos, 2.5, Color(0.2, 0.9, 0.55, 0.4))

class StormSparksVisual extends Node2D:
	var player_ref: CharacterBody2D
	func _draw() -> void:
		if not is_instance_valid(player_ref):
			return
		var spark_cycle: float = fmod(player_ref.anim_time * 6.0, 1.0)
		if spark_cycle < 0.4:
			var p1 := Vector2(randf_range(-14, 14), randf_range(-24, 6))
			var p2 := p1 + Vector2(randf_range(-10, 10), randf_range(-10, 10))
			var p3 := p2 + Vector2(randf_range(-8, 8), randf_range(-8, 8))
			draw_polyline([p1, p2, p3], Color(0.4, 0.9, 1.0, 0.85), 1.6)

class ShadowTrailsVisual extends Node2D:
	var player_ref: CharacterBody2D
	func _draw() -> void:
		if not is_instance_valid(player_ref):
			return
		var pulse := 0.5 + 0.5 * sin(player_ref.anim_time * 5.0)
		var trail_color := Color(0.42, 0.2, 0.78, 0.28 + pulse * 0.22)
		draw_arc(Vector2(-2, -8), 28.0 + pulse * 3.0, 0.25, 2.75, 24, trail_color, 2.0)
		draw_arc(Vector2(2, -8), 34.0 + pulse * 2.0, 3.3, 5.8, 24, Color(0.72, 0.42, 1.0, 0.2 + pulse * 0.18), 1.4)

class SoulboundAuraVisual extends Node2D:
	var player_ref: CharacterBody2D
	func _draw() -> void:
		if not is_instance_valid(player_ref):
			return
		var t: float = player_ref.anim_time
		var pulse := 0.5 + 0.5 * sin(t * 4.0)
		var cyan := Color(0.22, 0.88, 1.0, 0.35 + pulse * 0.25)
		draw_arc(Vector2(0, 18), 26.0 + pulse * 2.0, t * 1.4, t * 1.4 + 2.2, 20, cyan, 1.8)
		draw_arc(Vector2(0, 18), 26.0 + pulse * 2.0, t * 1.4 + PI, t * 1.4 + PI + 2.2, 20, Color(0.55, 0.96, 1.0, 0.3 + pulse * 0.2), 1.8)
		var rune_pos := Vector2(cos(t * 2.6) * 32.0, -14.0 + sin(t * 2.6) * 10.0)
		draw_circle(rune_pos, 6.5, Color(0.22, 0.88, 1.0, 0.3))
		draw_circle(rune_pos, 3.2, Color(0.72, 0.98, 1.0, 0.9))

class FootstepDustVisual extends Node2D:
	const MAX_PUFFS: int = 8
	var _puffs: Array[Dictionary] = []

	func spawn_step(world_pos: Vector2, tint: Color) -> void:
		if _puffs.size() >= MAX_PUFFS:
			_puffs.pop_front()
		_puffs.append({
			"world": world_pos,
			"age": 0.0,
			"dur": 0.32,
			"tint": tint
		})
		queue_redraw()

	func tick(delta: float) -> void:
		if _puffs.is_empty():
			return
		var i := _puffs.size() - 1
		while i >= 0:
			_puffs[i]["age"] = float(_puffs[i]["age"]) + delta
			if float(_puffs[i]["age"]) >= float(_puffs[i]["dur"]):
				_puffs.remove_at(i)
			i -= 1
		queue_redraw()

	func _draw() -> void:
		for p in _puffs:
			var prog := clampf(float(p["age"]) / maxf(float(p["dur"]), 0.01), 0.0, 1.0)
			var local_pos := to_local(p["world"])
			var c: Color = p["tint"]
			var a := (1.0 - prog) * 0.34
			var r := 2.8 + prog * 4.5
			draw_circle(local_pos, r, Color(c.r, c.g, c.b, a))
			draw_arc(local_pos, r + 1.2, 0.0, TAU, 12, Color(0.85, 0.88, 0.95, a * 0.55), 1.0)

class HeroAttackAccentVFX extends Node2D:
	var hero_id: String = ""
	var direction: Vector2 = Vector2.RIGHT
	var age: float = 0.0
	const DURATION: float = 0.16

	func setup(p_hero_id: String, p_direction: Vector2, p_origin: Vector2) -> void:
		hero_id = p_hero_id
		direction = p_direction.normalized()
		global_position = p_origin
		z_index = 3

	func _process(delta: float) -> void:
		age += delta
		queue_redraw()
		if age >= DURATION:
			queue_free()

	func _draw() -> void:
		var progress := clampf(age / DURATION, 0.0, 1.0)
		var fade := 1.0 - progress
		var side := direction.rotated(PI / 2.0)
		var forward := direction * lerpf(10.0, 30.0, progress)
		match hero_id:
			"kael_varyn":
				var cyan := Color(0.35, 0.92, 1.0, fade * 0.85)
				draw_arc(forward, lerpf(5.0, 17.0, progress), 0.2, 2.7, 16, cyan, 2.0)
				for i in range(3):
					draw_circle(forward + side * (float(i) - 1.0) * 7.0, 2.0 * fade, Color(0.85, 1.0, 1.0, fade))
			"shadow_hunter":
				var violet := Color(0.75, 0.35, 1.0, fade * 0.9)
				draw_line(forward - side * 11.0, forward + direction * 8.0 + side * 5.0, violet, 2.2)
				draw_line(forward + side * 11.0, forward + direction * 8.0 - side * 5.0, violet, 2.2)
			"storm_reaper":
				var blue := Color(0.3, 0.9, 1.0, fade)
				var points := PackedVector2Array([forward - side * 8.0, forward + direction * 4.0 + side * 4.0, forward + direction * 10.0 - side * 6.0])
				draw_polyline(points, blue, 2.5)
				draw_circle(forward, 3.0 * fade, Color(0.9, 1.0, 1.0, fade))
			"soul_binder":
				var green := Color(0.35, 1.0, 0.68, fade * 0.9)
				for i in range(3):
					var orbit := float(i) * TAU / 3.0 + age * 12.0
					var pos := forward + Vector2(cos(orbit), sin(orbit)) * lerpf(8.0, 18.0, progress)
					draw_circle(pos, 2.8 * fade, green)
					draw_line(pos - direction * 4.0, pos + direction * 4.0, green, 1.2)

signal skill_cooldown_updated(current: float, max_val: float)
signal active_skill_used(skill_name: String, skill_color: Color)
signal passive_triggered(passive_name: String, passive_color: Color)
signal dodge_cooldown_updated(current: float, max_val: float)

@export var move_joystick: MobileVirtualJoystick

var base_speed: float = 240.0
var current_speed: float = 240.0
var attack_rate: float = 2.2 # Attacks per sec
var attack_timer: float = 0.0

var aim_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false

# Dodge State
var is_dodging: bool = false
var is_invulnerable: bool = false
const HIT_GRACE_DURATION: float = 0.35
var hit_grace_timer: float = 0.0
var dodge_cooldown: float = 1.3
var dodge_timer: float = 0.0
var dodge_duration: float = 0.25
var dodge_duration_timer: float = 0.0
var dodge_speed_mult: float = 2.8
var afterimage_timer: float = 0.0

# Active Skill State
var skill_cooldown: float = 6.0
var skill_timer: float = 0.0

# Auto-projectile timers
var soul_auto_timer: float = 0.0
var lightning_auto_timer: float = 0.0

# Animation & Visual Subsystems
var anim_ctrl: CharacterAnimationController
var overhead_hp_bar: OverheadHealthBar
var anim_time: float = 0.0
var footstep_timer: float = 0.0

var visual_root: Node2D
var authored_rig_root: Node2D
var authored_visual_character_id: String = ""
var sprite_8dir: DirectionalSprite8Class
var _model_ready: bool = false
var shadow_sprite: Sprite2D
var ground_ring: Node2D
var sprite: Sprite2D
var weapon_sprite: Sprite2D
var aim_indicator: Node2D
var pet_container: Node2D
var weapon_socket: Marker2D

# Character-Specific Visuals
var spirit_wisp: Node2D
var storm_sparks: Node2D
var shadow_trails: Node2D
var soulbound_aura: Node2D
var footstep_dust: FootstepDustVisual
var _last_step_half: int = 0
var combo_streak: int = 0
var combo_streak_timer: float = 0.0
var combo_streak_label: Label
var _kael_cast_count: int = 0
var _storm_attack_count: int = 0

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1 # Layer 1: Player
	collision_mask = 2 | 8 | 16 # Enemy, EnemyProjectile, Walls
	
	_setup_visuals()
	_install_selected_character_visual()
	_refresh_stats()
	_spawn_pets()
	
	GameManager.inventory_changed.connect(_on_inventory_changed)
	GameManager.player_hp_changed.connect(_on_player_hp_changed)
	GameManager.run_skill_applied.connect(func(_id, _lvl): _refresh_stats(); _spawn_pets())
	
	if overhead_hp_bar:
		overhead_hp_bar.set_health(GameManager.player_hp, GameManager.player_max_hp)

func _setup_visuals() -> void:
	# Keep presentation separate from the CharacterBody2D gameplay/collision root.
	# This container is the future host for Skeleton2D or authored sprite animations.
	visual_root = Node2D.new()
	visual_root.name = "CharacterVisualRoot"
	add_child(visual_root)
	
	# 1. Ground contact shadow (Archero 2 style soft oval shadow)
	shadow_sprite = Sprite2D.new()
	shadow_sprite.texture = TextureLoader.get_texture("res://assets/sprites/vfx/ground_shadow.png")
	shadow_sprite.position = Vector2(0, 22)
	shadow_sprite.scale = Vector2(1.15, 1.15)
	shadow_sprite.modulate = Color(1.0, 1.0, 1.0, 0.78)
	shadow_sprite.z_index = -2
	visual_root.add_child(shadow_sprite)
	
	# 2. Ground subtle hero indicator ring
	var g_ring := GroundRingVisual.new()
	g_ring.z_index = -1
	g_ring.player_ref = self
	ground_ring = g_ring
	visual_root.add_child(ground_ring)

	footstep_dust = FootstepDustVisual.new()
	footstep_dust.name = "FootstepDust"
	footstep_dust.z_index = -1
	visual_root.add_child(footstep_dust)
	
	# 3. Main Character Sprite
	sprite = Sprite2D.new()
	_update_character_sprite()
	sprite.position = Vector2(0, -6)
	sprite.scale = Vector2(0.44, 0.44)
	visual_root.add_child(sprite)
	
	# 4. Collision shape
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 18.0
	col.shape = shape
	add_child(col)
	
	# 5. Weapon socket for projectile/slash spawning
	weapon_socket = Marker2D.new()
	weapon_socket.position = Vector2(16, 0)
	visual_root.add_child(weapon_socket)
	
	weapon_sprite = Sprite2D.new()
	weapon_sprite.scale = Vector2(0.35, 0.35)
	weapon_sprite.position = Vector2(10, 0)
	weapon_sprite.visible = false # Hero sprite already holds dual glowing blades
	weapon_socket.add_child(weapon_sprite)
	
	# 6. Animation Controller
	anim_ctrl = CharacterAnimationControllerClass.new()
	visual_root.add_child(anim_ctrl)
	anim_ctrl.setup(sprite, weapon_socket, weapon_sprite)

	# Dedicated attachment point for the future layered/Skeleton2D character scene.
	# The legacy sprite remains visible until a valid authored clip is available.
	authored_rig_root = Node2D.new()
	authored_rig_root.name = "AuthoredRigRoot"
	authored_rig_root.visible = false
	visual_root.add_child(authored_rig_root)
	var authored_animation_player := AnimationPlayer.new()
	authored_animation_player.name = "AuthoredAnimationPlayer"
	authored_rig_root.add_child(authored_animation_player)
	anim_ctrl.bind_authored_animation_player(authored_animation_player, {}, authored_rig_root)

	var s8 := DirectionalSprite8Class.new()
	s8.name = "Player8DirSprite"
	s8.visible = false
	sprite_8dir = s8
	visual_root.add_child(s8)

	# 7. Aim reticle indicator line
	var a_ind := AimReticleVisual.new()
	a_ind.player_ref = self
	aim_indicator = a_ind
	visual_root.add_child(aim_indicator)
	
	# 8. Overhead floating health bar
	overhead_hp_bar = OverheadHealthBarClass.new()
	overhead_hp_bar.position = Vector2(0, -42)
	add_child(overhead_hp_bar)
	
	# 9. Combo streak badge label
	combo_streak_label = Label.new()
	combo_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_streak_label.add_theme_font_size_override("font_size", 10)
	combo_streak_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	combo_streak_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1.0))
	combo_streak_label.size = Vector2(80, 16)
	combo_streak_label.position = Vector2(-40, -90)
	combo_streak_label.visible = false
	combo_streak_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(combo_streak_label)
	
	# 10. Companions container
	pet_container = Node2D.new()
	add_child(pet_container)
	
	# 11. Character-Specific Ambience Nodes
	_setup_character_ambience()

# Installs a production character visual scene without replacing the gameplay body.
# The supplied scene must have an AnimationPlayer somewhere beneath its Node2D root.
func install_authored_visual(rig_scene: PackedScene, clip_names: Dictionary = {}) -> bool:
	if rig_scene == null or not is_instance_valid(visual_root) or not is_instance_valid(anim_ctrl):
		return false

	var rig_instance := rig_scene.instantiate()
	if not rig_instance is Node2D:
		rig_instance.free()
		push_warning("Authored character visual scene root must inherit Node2D.")
		return false

	var rig_root := rig_instance as Node2D
	# Enter the scene tree before validation so runtime-built rig nodes and clips
	# created in _ready() are available to the contract check.
	rig_root.name = "AuthoredRigRoot"
	rig_root.visible = false
	visual_root.add_child(rig_root)
	var animation_player := rig_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var contract_issues: Array[String] = CharacterVisualContractClass.validate(rig_root, animation_player, clip_names)
	if not contract_issues.is_empty():
		rig_root.queue_free()
		for issue in contract_issues:
			push_warning("Authored character visual rejected: %s" % issue)
		return false

	if is_instance_valid(authored_rig_root):
		authored_rig_root.queue_free()
		authored_rig_root = null

	authored_rig_root = rig_root
	# Animation tracks resolve from the rig root regardless of where the player
	# sits inside the scene hierarchy.
	animation_player.root_node = animation_player.get_path_to(rig_root)
	anim_ctrl.bind_authored_animation_player(animation_player, clip_names, rig_root)
	return true

# Resolve a named attachment point from the active authored rig.
# Returns null while the legacy sprite fallback is active or when the socket is absent.
func get_authored_socket(socket_name: String) -> Node2D:
	if not is_instance_valid(authored_rig_root) or not anim_ctrl or not anim_ctrl.authored_animation_active:
		return null
	return CharacterVisualContractClass.find_socket(authored_rig_root, socket_name)


# Load the selected character's generated visual scene when its production art
# package has been built. Gameplay remains on the existing sprite otherwise.
func _install_selected_character_visual() -> void:
	if not GameManager.current_character:
		_clear_selected_character_visual()
		return
	var character_id := str(GameManager.current_character.id)
	if character_id == authored_visual_character_id:
		return
	var scene_path := str(AUTHORED_CHARACTER_SCENES.get(character_id, ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		_clear_selected_character_visual()
		return
	var rig_scene := load(scene_path) as PackedScene
	if rig_scene == null:
		push_warning("Authored visual scene could not be loaded for %s: %s" % [character_id, scene_path])
		_clear_selected_character_visual()
		return
	if install_authored_visual(rig_scene):
		authored_visual_character_id = character_id
	else:
		_clear_selected_character_visual()

# Never leave the previous character's authored rig visible when the selected
# character has no generated scene or its scene fails validation.
func _clear_selected_character_visual() -> void:
	if is_instance_valid(authored_rig_root):
		authored_rig_root.free()
		authored_rig_root = null
	if is_instance_valid(anim_ctrl):
		anim_ctrl.clear_authored_animation()
	authored_visual_character_id = ""
	if is_instance_valid(sprite):
		sprite.visible = true

func _setup_character_ambience() -> void:
	var char_id := "kael_varyn"
	if GameManager.current_character:
		char_id = GameManager.current_character.id
		
	# Clean up previous ambience
	if spirit_wisp:
		spirit_wisp.queue_free()
		spirit_wisp = null
	if storm_sparks:
		storm_sparks.queue_free()
		storm_sparks = null
	if shadow_trails:
		shadow_trails.queue_free()
		shadow_trails = null
	if soulbound_aura:
		soulbound_aura.queue_free()
		soulbound_aura = null
		
	match char_id:
		"kael_varyn":
			var aura := SoulboundAuraVisual.new()
			aura.z_index = 4
			aura.player_ref = self
			soulbound_aura = aura
			visual_root.add_child(soulbound_aura)
		"shadow_hunter":
			var trails := ShadowTrailsVisual.new()
			trails.z_index = 3
			trails.player_ref = self
			shadow_trails = trails
			visual_root.add_child(shadow_trails)
		"soul_binder":
			# Clearly visible floating spirit companion orbiting Soul Binder
			var wisp := SpiritWispVisual.new()
			wisp.z_index = 5
			wisp.player_ref = self
			spirit_wisp = wisp
			visual_root.add_child(spirit_wisp)
		"storm_reaper":
			# Ambient electric crackle sparks for Storm Reaper
			var sparks := StormSparksVisual.new()
			sparks.z_index = 4
			sparks.player_ref = self
			storm_sparks = sparks
			visual_root.add_child(storm_sparks)

func _draw_ground_ring() -> void:
	if ground_ring: ground_ring.queue_redraw()

func _draw_spirit_wisp() -> void:
	if spirit_wisp: spirit_wisp.queue_redraw()

func _draw_shadow_trails() -> void:
	if shadow_trails: shadow_trails.queue_redraw()

func _draw_storm_sparks() -> void:
	if storm_sparks: storm_sparks.queue_redraw()

func _update_character_sprite() -> void:
	if not sprite:
		return
	var char_id := "kael_varyn"
	if GameManager.current_character:
		char_id = GameManager.current_character.id
		
	var tex_path := "res://assets/sprites/characters/player_shadow_hunter.png"
	var weap_path := "res://assets/art/items/item_shadow_blade.png"
	var hero_tint := Color.WHITE
	match char_id:
		"kael_varyn":
			tex_path = "res://assets/art/characters/kael_varyn_portrait.png"
			weap_path = "res://assets/art/items/item_lightning_orb.png"
			hero_tint = Color.WHITE
		"storm_reaper":
			tex_path = "res://assets/sprites/characters/player_storm_reaper.png"
			weap_path = "res://assets/art/items/item_abyssal_scythe.png"
			hero_tint = Color(0.78, 0.91, 1.0, 1.0)
		"soul_binder":
			tex_path = "res://assets/sprites/characters/player_soul_binder.png"
			weap_path = "res://assets/art/items/item_lightning_orb.png"
			hero_tint = Color(0.82, 1.0, 0.88, 1.0)
		_:
			tex_path = "res://assets/sprites/characters/player_shadow_hunter.png"
			weap_path = "res://assets/art/items/item_shadow_blade.png"
			hero_tint = Color(1.0, 0.94, 1.0, 1.0)
			
	sprite.texture = TextureLoader.get_texture(tex_path)
	sprite.modulate = hero_tint
	if weapon_sprite:
		weapon_sprite.texture = TextureLoader.get_texture(weap_path)
	if is_instance_valid(sprite_8dir):
		var loaded_8dir := false
		if HERO_MULTI_STATE_STRIPS.has(char_id):
			loaded_8dir = sprite_8dir.setup_multi_state(HERO_MULTI_STATE_STRIPS[char_id], 96.0, 24.0)
		if not loaded_8dir:
			var strip_path := str(HERO_8DIR_STRIPS.get(char_id, HERO_8DIR_STRIPS["kael_varyn"]))
			loaded_8dir = sprite_8dir.setup(strip_path, 96.0, 24.0)
		if loaded_8dir:
			_model_ready = true
			sprite_8dir.visible = true
			sprite_8dir.set_gait_profile(char_id)
			if is_instance_valid(sprite):
				sprite.visible = false
			if is_instance_valid(authored_rig_root):
				authored_rig_root.visible = false
			if is_instance_valid(overhead_hp_bar):
				overhead_hp_bar.position = Vector2(0, -68)
		else:
			_model_ready = false
			sprite_8dir.visible = false

func _draw_aim_reticle() -> void:
	if aim_indicator: aim_indicator.queue_redraw()

func _refresh_stats() -> void:
	var stats := GameManager.get_player_effective_stats()
	current_speed = stats.get("speed", 240.0)
	attack_rate = stats.get("attack_rate", 2.2)
	
	var cdr: float = stats.get("dodge_cdr", 0.0)
	dodge_cooldown = maxf(0.45, 1.3 * (1.0 - cdr))
	
	if GameManager.current_character:
		skill_cooldown = GameManager.current_character.active_skill_cooldown
	_update_character_sprite()
	_install_selected_character_visual()
	_setup_character_ambience()

func _spawn_pets() -> void:
	for child in pet_container.get_children():
		child.queue_free()
		
	var synergies: Dictionary = GameManager.cached_synergies
	var pets: Array = synergies.get("pets", [])
	
	var offset_x: float = -50.0
	for p_info in pets:
		var pet := PetController.new()
		pet_container.add_child(pet)
		pet.target_offset = Vector2(offset_x, -35.0)
		pet.setup(p_info.get("id", "wolf"), p_info.get("damage", 12.0), self)
		offset_x += 100.0

	var skill_stats := GameManager.get_player_effective_stats()
	if skill_stats.get("pet", false):
		var skill_pet := PetController.new()
		pet_container.add_child(skill_pet)
		skill_pet.target_offset = Vector2(offset_x, -35.0)
		skill_pet.setup("wolf", 15.0 + float(skill_stats.get("pet_damage", 0.0)), self)

func _on_inventory_changed() -> void:
	_refresh_stats()
	_spawn_pets()

func _on_player_hp_changed(curr: float, max_v: float) -> void:
	if overhead_hp_bar:
		overhead_hp_bar.set_health(curr, max_v)

func _physics_process(delta: float) -> void:
	anim_time += delta
	hit_grace_timer = maxf(0.0, hit_grace_timer - delta)
	if is_instance_valid(shadow_trails):
		shadow_trails.queue_redraw()
	if is_instance_valid(storm_sparks):
		storm_sparks.queue_redraw()
	if is_instance_valid(spirit_wisp):
		spirit_wisp.queue_redraw()
	if is_instance_valid(soulbound_aura):
		soulbound_aura.queue_redraw()
	_handle_movement(delta)
	_handle_aim_and_attack(delta)
	_handle_animations(delta)
	_handle_cooldowns(delta)
	_handle_autonomous_projectiles(delta)
	_handle_combo_streak(delta)

func _handle_movement(_delta: float) -> void:
	if is_dodging:
		dodge_duration_timer -= _delta
		if dodge_duration_timer <= 0.0:
			is_dodging = false
			is_invulnerable = false
		else:
			move_and_slide()
			# Emit shadow afterimages during dash
			afterimage_timer += _delta
			if afterimage_timer >= 0.07:
				afterimage_timer = 0.0
				_spawn_afterimage()
			return
		
	var move_vec := Vector2.ZERO
	if move_joystick:
		move_vec = move_joystick.get_effective_movement()
		
	if move_vec.length_squared() > 0.01:
		var desired_velocity := move_vec * current_speed
		# Smooth acceleration keeps joystick movement responsive without abrupt velocity snaps.
		velocity = velocity.move_toward(desired_velocity, current_speed * 7.5 * _delta)
		# Footstep sound sync follows actual movement, not joystick noise.
		if velocity.length_squared() > 400.0:
			footstep_timer += _delta
			if footstep_timer >= (0.28 * (240.0 / maxf(current_speed, 1.0))):
				footstep_timer = 0.0
				if AudioManager:
					AudioManager.play_sfx("footstep", 0.1)
	else:
		# Stronger braking prevents unwanted drift when the stick is released.
		velocity = velocity.move_toward(Vector2.ZERO, current_speed * 12.0 * _delta)
		if velocity.length_squared() < 16.0:
			velocity = Vector2.ZERO
		footstep_timer = 0.0
		
	move_and_slide()

func _handle_aim_and_attack(delta: float) -> void:
	var move_vec := Vector2.ZERO
	if move_joystick:
		move_vec = move_joystick.get_effective_movement()
		
	var is_moving: bool = move_vec.length_squared() > 0.04 or velocity.length_squared() > 100.0
	
	# Single-stick Archero controls: move while moving, auto-aim and attack when stationary.
	if is_moving:
		# Moving suppresses attack; hunter aims toward movement vector for intuitive tactical positioning
		if move_vec.length_squared() > 0.01:
			aim_direction = move_vec.normalized()
		elif velocity.length_squared() > 0.01:
			aim_direction = velocity.normalized()
		is_attacking = false
		# Prime the attack timer so as soon as movement stops, hunter immediately auto-fires
		attack_timer = minf(attack_timer + delta * 0.85, 1.0 / maxf(attack_rate, 0.5))
	else:
		# Stationary: Automatically lock onto nearest alive enemy in the arena and unleash continuous attacks
		var target := _find_nearest_enemy()
		if target:
			var diff := target.global_position - global_position
			if diff.length_squared() > 1.0:
				aim_direction = diff.normalized()
			is_attacking = true
		else:
			is_attacking = false
			
	if aim_indicator:
		aim_indicator.visible = is_attacking
		aim_indicator.rotation = aim_direction.angle()
		if is_attacking:
			aim_indicator.queue_redraw()
	weapon_socket.position = aim_direction * 20.0
	weapon_socket.rotation = aim_direction.angle()
	_sync_authored_attachment_points()
	
	# Attack continuous firing while stationary and targeting an enemy
	# Shadow Hunter consecutive hits slightly accelerate firing speed
	var effective_attack_rate := attack_rate
	if combo_streak >= 3:
		effective_attack_rate *= (1.0 + float(combo_streak) * 0.05)
		
	var fire_interval: float = 1.0 / maxf(effective_attack_rate, 0.5)
	if is_attacking:
		attack_timer += delta
		if attack_timer >= fire_interval:
			_fire_basic_attack()
			attack_timer = 0.0

func _find_nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var min_dist_sq: float = 1600.0 * 1600.0 # Full screen arena targeting
	for e in enemies:
		if is_instance_valid(e) and e is Node2D:
			if "is_dead" in e and e.is_dead:
				continue
			if "hp" in e and e.hp <= 0.0:
				continue
			if "current_hp" in e and e.current_hp <= 0:
				continue
			var d_sq := global_position.distance_squared_to(e.global_position)
			if d_sq < min_dist_sq:
				min_dist_sq = d_sq
				nearest = e
	return nearest

func _handle_animations(delta: float) -> void:
	var is_moving: bool = velocity.length_squared() > 100.0
	
	if anim_ctrl:
		if is_moving and not is_dodging:
			anim_ctrl.play_run()
		elif not is_dodging and not is_attacking and anim_ctrl.current_state != CharacterAnimationController.AnimState.ATTACK:
			anim_ctrl.play_idle()
		anim_ctrl.update(delta, velocity, aim_direction, current_speed)
	if _model_ready and is_instance_valid(sprite_8dir):
		var face_vec := velocity if velocity.length_squared() > 100.0 else aim_direction
		sprite_8dir.set_facing_vector(face_vec)
		var state_key := "idle"
		if anim_ctrl:
			match anim_ctrl.current_state:
				CharacterAnimationController.AnimState.RUN: state_key = "run"
				CharacterAnimationController.AnimState.ATTACK: state_key = "attack"
				CharacterAnimationController.AnimState.SKILL: state_key = "skill"
				CharacterAnimationController.AnimState.HURT: state_key = "hurt"
				CharacterAnimationController.AnimState.DODGE: state_key = "dodge"
				CharacterAnimationController.AnimState.DEFEAT: state_key = "defeat"
				CharacterAnimationController.AnimState.VICTORY: state_key = "victory"
				_: state_key = "idle"
		elif is_moving and not is_dodging:
			state_key = "run"
		sprite_8dir.update_pose(state_key, anim_time, delta, velocity, "hero")
		if is_instance_valid(footstep_dust):
			if state_key == "run" and velocity.length_squared() > 900.0:
				var half := int(floor(sprite_8dir.get_gait_stride_phase() / PI))
				if half != _last_step_half:
					_last_step_half = half
					var side := Vector2(-aim_direction.y, aim_direction.x) * (5.5 if (half % 2 == 0) else -5.5)
					var dust_col := GameManager.current_character.primary_color if GameManager.current_character else Color(0.6, 0.55, 0.78)
					footstep_dust.spawn_step(global_position + Vector2(0, 21.0) + side, dust_col)
			footstep_dust.tick(delta)
		if is_instance_valid(authored_rig_root) and authored_rig_root.visible:
			authored_rig_root.visible = false
		if is_instance_valid(sprite) and sprite.visible:
			sprite.visible = false

func _handle_combo_streak(delta: float) -> void:
	if combo_streak_timer > 0.0:
		combo_streak_timer -= delta
		if combo_streak_timer <= 0.0:
			combo_streak = 0
			if combo_streak_label:
				combo_streak_label.visible = false

func _fire_basic_attack() -> void:
	var stats := GameManager.get_player_effective_stats()
	var base_dmg: float = stats.get("atk", 18.0)
	var crit_chance: float = stats.get("crit_chance", 0.15)
	var hero_for_passive := GameManager.current_character.id if GameManager.current_character else "kael_varyn"
	if hero_for_passive == "shadow_hunter":
		crit_chance = minf(1.0, crit_chance + float(combo_streak) * 0.02)
	
	var is_crit := randf() < crit_chance
	var final_dmg := base_dmg * (2.0 if is_crit else 1.0)
	
	var attack_type := "slash"
	var sfx_name := "shoot_slash"
	if GameManager.current_character:
		match GameManager.current_character.attack_type:
			"lightning_bolts":
				attack_type = "lightning"
				sfx_name = "shoot_lightning"
			"soul_missiles":
				attack_type = "soul"
				sfx_name = "shoot_soul"
			_:
				attack_type = "slash"
				sfx_name = "shoot_slash"
			
	# Trigger 3-stage combo via CharacterAnimationController
	var combo_stage: int = 0
	if anim_ctrl:
		combo_stage = anim_ctrl.trigger_attack(aim_direction, attack_type)
	if _model_ready and is_instance_valid(sprite_8dir):
		sprite_8dir.trigger_attack_pulse()
		
	# Combo stage scaling: Stage 2 (heavy thrust) deals +30% bonus damage
	if combo_stage == 2:
		final_dmg *= 1.30
		_trigger_camera_impact(2.0, 0.1)
		
	# Hero passives: Shadow Hunter momentum, Storm Reaper discharge, Kael resonance.
	var char_id := "kael_varyn"
	if GameManager.current_character:
		char_id = GameManager.current_character.id
	if char_id == "shadow_hunter":
		# Flurry Instinct: each consecutive attack adds 5% attack speed and 2% crit, capped at 5 stacks.
		combo_streak = mini(combo_streak + 1, 5)
		combo_streak_timer = 1.4
		if combo_streak >= 2 and combo_streak_label:
			combo_streak_label.text = "COMBO x%d" % combo_streak
			combo_streak_label.visible = true
		if combo_streak >= 4:
			_spawn_afterimage()
		if combo_streak in [3, 5]:
			passive_triggered.emit("SHADOW MOMENTUM x%d" % combo_streak, Color(0.72, 0.35, 1.0))
	elif char_id == "storm_reaper":
		_storm_attack_count += 1
		if _storm_attack_count >= 4:
			_storm_attack_count = 0
			_trigger_storm_reaper_passive(base_dmg)
	elif char_id == "kael_varyn":
		_kael_cast_count += 1
		if _kael_cast_count >= 3:
			_kael_cast_count = 0
			for offset_angle in [-0.24, 0.24]:
				if not ProjectileController.can_spawn_projectile():
					break
				var extra_soul := ProjectileController.new()
				get_parent().add_child(extra_soul)
				extra_soul.global_position = _get_weapon_spawn_position()
				extra_soul.setup(final_dmg * 0.55, is_crit, aim_direction.rotated(offset_angle), 560.0, "soul", true)
				extra_soul.is_homing = true
				extra_soul.modulate = Color(0.45, 0.95, 1.0, 1.0)
		
	# Slash crescent visual swing and projectile muzzle share the active rig socket.
	var attack_origin := _get_weapon_spawn_position()
	_spawn_slash_vfx(aim_direction, attack_type, combo_stage, attack_origin)
	if not ProjectileController.can_spawn_projectile():
		return
	var proj := ProjectileController.new()
	get_parent().add_child(proj)
	proj.global_position = attack_origin
	
	var p_speed := 720.0 if attack_type == "lightning" else 600.0
	proj.setup(final_dmg, is_crit, aim_direction, p_speed, attack_type, true)
	
	if stats.get("burn_on_hit", false) or stats.get("synergies", {}).get("has_burn_on_hit", false):
		proj.has_burn = true
		proj.burn_damage = float(stats.get("burn_damage", 6.0))
	if stats.get("life_steal", false) or stats.get("synergies", {}).get("has_life_steal", false):
		proj.has_life_steal = true
		
	# Spawn extra spread projectiles from Shadow Flurry or blessing skills
	var extra_projs: int = stats.get("extra_projectiles", 0)
	for i in range(extra_projs):
		var sign_mult := 1.0 if i % 2 == 0 else -1.0
		var spread_angle := (float((i >> 1) + 1) * 0.18) * sign_mult
		var side_dir := aim_direction.rotated(spread_angle)
		if not ProjectileController.can_spawn_projectile():
			break
		var extra_proj := ProjectileController.new()
		get_parent().add_child(extra_proj)
		extra_proj.global_position = attack_origin
		extra_proj.setup(final_dmg * 0.75, is_crit, side_dir, p_speed, attack_type, true)
		if proj.has_burn:
			extra_proj.has_burn = true
			extra_proj.burn_damage = proj.burn_damage
		if proj.has_life_steal: extra_proj.has_life_steal = true
		
	if AudioManager:
		AudioManager.play_sfx(sfx_name, 0.06)

# Keep authored hand/weapon markers aligned with the same eight-way aim
# direction used by combat. This keeps projectile origins attached to the hero.
func _trigger_storm_reaper_passive(base_damage: float) -> void:
	# Static Discharge: every fourth basic attack shocks nearby enemies.
	var pulse_radius := 165.0
	var pulse_radius_sq := pulse_radius * pulse_radius
	var pulse_damage := base_damage * 1.25
	var hit_count := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		if "is_dead" in enemy and bool(enemy.get("is_dead")):
			continue
		if "hp" in enemy and float(enemy.get("hp")) <= 0.0:
			continue
		if not enemy.has_method("take_damage"):
			continue
		if global_position.distance_squared_to(enemy.global_position) > pulse_radius_sq:
			continue
		enemy.take_damage(pulse_damage, false)
		hit_count += 1
	if hit_count > 0:
		passive_triggered.emit("STATIC DISCHARGE", Color(0.2, 0.75, 1.0))

func _sync_authored_attachment_points() -> void:
	if not anim_ctrl or not anim_ctrl.authored_animation_active:
		return
	var direction := aim_direction.normalized()
	if direction.length_squared() < 0.01:
		direction = Vector2.RIGHT
	var side := Vector2(-direction.y, direction.x)
	var weapon := get_authored_socket("WeaponSocket")
	if weapon:
		weapon.position = direction * 24.0 + Vector2(0, -5)
		weapon.rotation = direction.angle()
	var left_hand := get_authored_socket("LeftWeaponSocket")
	if left_hand:
		left_hand.position = direction * 10.0 - side * 9.0 + Vector2(0, -5)
		left_hand.rotation = direction.angle()
	var right_hand := get_authored_socket("RightWeaponSocket")
	if right_hand:
		right_hand.position = direction * 10.0 + side * 9.0 + Vector2(0, -5)
		right_hand.rotation = direction.angle()

func _get_weapon_spawn_position() -> Vector2:
	var authored_socket := get_authored_socket("WeaponSocket")
	if authored_socket:
		return authored_socket.global_position
	return weapon_socket.global_position if is_instance_valid(weapon_socket) else global_position

func _spawn_slash_vfx(
	dir: Vector2,
	atk_type: String,
	stage_idx: int = 0,
	spawn_origin: Vector2 = Vector2.ZERO
) -> void:
	var slash := Sprite2D.new()
	slash.texture = TextureLoader.get_texture("res://assets/sprites/projectiles/proj_slash.png")
	var origin := spawn_origin if spawn_origin != Vector2.ZERO else _get_weapon_spawn_position()
	slash.global_position = origin + dir * 10.0
	slash.rotation = dir.angle()
	
	# Combo stage visual variance
	var initial_scale := Vector2(0.65, 0.65)
	var target_scale := Vector2(1.3, 1.1)
	if stage_idx == 1:
		initial_scale = Vector2(0.7, -0.7) # Reverse mirrored swing
		target_scale = Vector2(1.35, -1.15)
	elif stage_idx == 2:
		initial_scale = Vector2(0.8, 0.8) # Heavy piercing thrust
		target_scale = Vector2(1.6, 1.25)
		
	slash.scale = initial_scale
	var col := Color(0.95, 0.75, 1.0, 0.85)
	match atk_type:
		"lightning":
			col = Color(0.4, 0.9, 1.0, 0.9)
		"soul":
			col = Color(0.3, 1.0, 0.65, 0.9)
		_:
			col = Color(0.95, 0.75, 1.0, 0.85)
	slash.modulate = col
	var hero_id := GameManager.current_character.id if GameManager.current_character else "shadow_hunter"
	var hero_accent := HeroAttackAccentVFX.new()
	get_parent().add_child(hero_accent)
	hero_accent.setup(hero_id, dir, origin)
	slash.z_index = 1
	get_parent().add_child(slash)
	
	var tw := slash.create_tween()
	tw.tween_property(slash, "scale", target_scale, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(slash, "modulate:a", 0.0, 0.12).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(slash.queue_free)

func trigger_dodge() -> bool:
	if dodge_timer > 0.0 or is_dodging:
		return false
		
	is_dodging = true
	is_invulnerable = true
	dodge_timer = dodge_cooldown
	afterimage_timer = 0.0
	
	# Determine dash direction
	var dash_dir := velocity.normalized()
	if dash_dir.length_squared() < 0.01:
		dash_dir = aim_direction
	velocity = dash_dir * (current_speed * dodge_speed_mult)
	
	# Cleanly interrupt attack with dodge in animation controller
	if anim_ctrl:
		anim_ctrl.trigger_dodge(dash_dir)
	if _model_ready and is_instance_valid(sprite_8dir):
		sprite_8dir.set_facing_vector(dash_dir)
		
	# Spawn initial shadow afterimage
	_spawn_afterimage()
	
	if AudioManager:
		AudioManager.play_sfx("dodge")
		
	dodge_duration_timer = dodge_duration
	return true

func _spawn_afterimage() -> void:
	if SaveManager and bool(SaveManager.settings_data.get("reduced_motion", false)):
		return
	var afterimage := ShadowAfterimage.new()
	var tint := Color(0.65, 0.25, 1.0, 0.42)
	if GameManager.current_character:
		tint = Color(GameManager.current_character.primary_color.r, GameManager.current_character.primary_color.g, GameManager.current_character.primary_color.b, 0.48)
	if _model_ready and is_instance_valid(sprite_8dir) and is_instance_valid(sprite_8dir.sprite) and sprite_8dir.sprite.texture:
		var s: Sprite2D = sprite_8dir.sprite
		afterimage.setup(s.texture, global_position + s.position, s.rotation, false, tint, s.scale, s.hframes, s.frame)
	elif sprite and sprite.texture:
		afterimage.setup(sprite.texture, global_position + sprite.position, sprite.rotation, sprite.flip_h, tint, sprite.scale)
	else:
		afterimage.queue_free()
		return
	get_parent().add_child(afterimage)

func trigger_active_skill() -> bool:
	if skill_timer > 0.0:
		return false
		
	skill_timer = skill_cooldown
	if AudioManager:
		AudioManager.play_sfx("skill")
		
	if anim_ctrl:
		anim_ctrl.trigger_skill()
	if _model_ready and is_instance_valid(sprite_8dir):
		sprite_8dir.trigger_attack_pulse()
		
	var char_id := GameManager.current_character.id if GameManager.current_character else "shadow_hunter"
	var stats := GameManager.get_player_effective_stats()
	var atk: float = stats.get("atk", 20.0)
	
	# Impact feedback
	_trigger_camera_impact(4.0, 0.15)
	
	match char_id:
		"shadow_hunter":
			# Shadow Flurry: 8 piercing blades in 360 ring
			var count: int = 8
			for i in range(count):
				var angle := (TAU / float(count)) * float(i)
				var dir := Vector2.RIGHT.rotated(angle)
				if not ProjectileController.can_spawn_projectile():
					break
				var proj := ProjectileController.new()
				get_parent().add_child(proj)
				proj.global_position = global_position
				proj.setup(atk * 1.5, true, dir, 600.0, "slash", true)
			# Visual burst ring
			_spawn_afterimage()
				
		"storm_reaper":
			# Chain Lightning: strike up to five living enemies, nearest first.
			var enemies := get_tree().get_nodes_in_group("enemies")
			var valid_targets: Array[Node2D] = []
			for e in enemies:
				if not is_instance_valid(e) or not e is Node2D:
					continue
				if "is_dead" in e and bool(e.get("is_dead")):
					continue
				if "hp" in e and float(e.get("hp")) <= 0.0:
					continue
				if not e.has_method("take_damage"):
					continue
				valid_targets.append(e)
					
			valid_targets.sort_custom(func(a, b):
				return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position)
			)
			
			var chain_points: Array[Vector2] = [global_position]
			var chained_count: int = mini(5, valid_targets.size())
			for i in range(chained_count):
				var target: Node2D = valid_targets[i]
				if not is_instance_valid(target):
					continue
				chain_points.append(target.global_position)
				target.take_damage(atk * 1.8, true)
					
			if chain_points.size() > 1:
				var vfx := ChainLightningVFX.new()
				get_parent().add_child(vfx)
				vfx.setup(chain_points)
				if AudioManager: AudioManager.play_sfx("lightning_zap")
				
		"kael_varyn":
			# Grimoire Nova: Cyan summoning ring & 8 homing arcane soul bolts in 360°
			_spawn_summon_circle()
			if AudioManager: AudioManager.play_sfx("summon_chime")
			for i in range(8):
				var angle := (TAU / 8.0) * float(i)
				var dir := Vector2.RIGHT.rotated(angle)
				if not ProjectileController.can_spawn_projectile():
					break
				var proj := ProjectileController.new()
				get_parent().add_child(proj)
				proj.global_position = global_position
				proj.setup(atk * 1.45, true, dir, 520.0, "soul", true)
				proj.is_homing = true
				proj.modulate = Color(0.45, 0.95, 1.0, 1.0)
			_spawn_afterimage()

		"soul_binder":
			# Soul Swarm: Spawns summoning circle decal & 6 homing soul spirits
			_spawn_summon_circle()
			if AudioManager: AudioManager.play_sfx("summon_chime")
			for i in range(6):
				var angle := randf() * TAU
				var dir := Vector2.RIGHT.rotated(angle)
				if not ProjectileController.can_spawn_projectile():
					break
				var proj := ProjectileController.new()
				get_parent().add_child(proj)
				proj.global_position = global_position
				proj.setup(atk * 1.55, false, dir, 480.0, "soul", true)
				proj.is_homing = true

	var active_data: CharacterData = GameManager.current_character
	var displayed_skill_name := active_data.active_skill_name if active_data else "Active Skill"
	var displayed_skill_color := active_data.primary_color if active_data else Color(0.7, 0.3, 1.0)
	active_skill_used.emit(displayed_skill_name, displayed_skill_color)
	return true

func _spawn_summon_circle() -> void:
	var circle := Sprite2D.new()
	circle.texture = TextureLoader.get_texture("res://assets/sprites/vfx/summon_circle.png")
	circle.global_position = global_position + Vector2(0, 10)
	circle.z_index = -1
	circle.modulate = Color(0.2, 0.9, 0.6, 0.8)
	get_parent().add_child(circle)
	
	var tween := circle.create_tween()
	tween.tween_property(circle, "scale", Vector2(1.3, 1.3), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(circle, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(circle.queue_free)

func _handle_cooldowns(delta: float) -> void:
	if dodge_timer > 0.0:
		dodge_timer = maxf(0.0, dodge_timer - delta)
		dodge_cooldown_updated.emit(dodge_timer, dodge_cooldown)
		
	if skill_timer > 0.0:
		skill_timer = maxf(0.0, skill_timer - delta)
		skill_cooldown_updated.emit(skill_timer, skill_cooldown)

func _handle_autonomous_projectiles(delta: float) -> void:
	var syn: Dictionary = GameManager.cached_synergies
	var stats: Dictionary = GameManager.get_player_effective_stats()

	# Auto soul missiles (Soul Urn)
	if syn.get("has_auto_projectile", false):
		soul_auto_timer += delta
		if soul_auto_timer >= 2.0:
			soul_auto_timer = 0.0
			if not ProjectileController.can_spawn_projectile():
				return
			var proj := ProjectileController.new()
			get_parent().add_child(proj)
			proj.global_position = global_position
			proj.setup(16.0, false, Vector2.RIGHT.rotated(randf() * TAU), 440.0, "soul", true)
			if AudioManager: AudioManager.play_sfx("proj_launch")

	# Storm Conduit, Thunder Tempest, and Storm Wolf automatically strike the nearest living target.
	if syn.get("has_storm_conduit", false) or syn.get("has_chain_lightning", false) or stats.get("chain_lightning", false):
		lightning_auto_timer += delta
		if lightning_auto_timer >= 2.5:
			lightning_auto_timer = 0.0
			var target := _find_nearest_enemy()
			if target:
				var dir := (target.global_position - global_position).normalized()
				if not ProjectileController.can_spawn_projectile():
					return
				var proj := ProjectileController.new()
				get_parent().add_child(proj)
				proj.global_position = global_position
				proj.setup(float(stats.get("atk", 20.0)) * 0.8, true, dir, 750.0, "lightning", true)
				proj.pierce_count = 1 + int(stats.get("lightning_extra_pierce", 0))

func take_player_damage(amount: float) -> void:
	if is_invulnerable or hit_grace_timer > 0.0 or GameManager.player_hp <= 0 or amount <= 0.0:
		return
	hit_grace_timer = HIT_GRACE_DURATION
	var combat_stats: Dictionary = GameManager.get_player_effective_stats()
	var defense: float = clampf(float(combat_stats.get("damage_reduction", 0.0)), 0.0, 0.75)
	var reflect_ratio: float = clampf(float(combat_stats.get("reflect_damage", 0.0)), 0.0, 1.0)
	GameManager.damage_player(amount)
	var reflected_damage := amount * defense * reflect_ratio
	if reflected_damage > 0.0:
		var nearest_enemy: Node2D = null
		var nearest_distance := 280.0 * 280.0
		for candidate in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(candidate) or not candidate is Node2D:
				continue
			if ("is_dead" in candidate and candidate.is_dead) or ("hp" in candidate and candidate.hp <= 0.0):
				continue
			var distance := global_position.distance_squared_to(candidate.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_enemy = candidate
		if nearest_enemy and nearest_enemy.has_method("take_damage"):
			nearest_enemy.take_damage(reflected_damage, false)
	_trigger_camera_impact(5.5, 0.16)
	
	# Hurt interrupt in animation controller
	if anim_ctrl:
		anim_ctrl.trigger_hurt(aim_direction)
		
	# Combo streak reset on damage taken
	combo_streak = 0
	if combo_streak_label:
		combo_streak_label.visible = false
	
	if AudioManager:
		AudioManager.play_sfx("enemy_hit")

func trigger_victory() -> void:
	if anim_ctrl:
		anim_ctrl.trigger_victory()

func _trigger_camera_impact(intensity: float, duration: float) -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	if not vp:
		return
	var cam := vp.get_camera_2d()
	if cam and cam.has_method("apply_impact"):
		cam.apply_impact(intensity, duration)
