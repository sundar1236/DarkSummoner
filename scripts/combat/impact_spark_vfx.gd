class_name ImpactSparkVFX
extends Node2D

# Crisp impact spark effect triggered upon weapon hits and critical strikes.
const MAX_ACTIVE_SPARKS: int = 48

static func can_spawn_spark() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	return tree == null or tree.get_nodes_in_group("impact_sparks").size() < MAX_ACTIVE_SPARKS

func _ready() -> void:
	if not is_inside_tree() or get_tree() == null or get_tree().get_nodes_in_group("impact_sparks").size() >= MAX_ACTIVE_SPARKS:
		queue_free()
		return
	add_to_group("impact_sparks")

var sprite: Sprite2D
var _effect_age: float = 0.0
var _effect_duration: float = 0.16
var _burst_tint: Color = Color.WHITE
var _burst_crit: bool = false
var _burst_angle: float = 0.0

func _process(delta: float) -> void:
	_effect_age += delta
	queue_redraw()

func _draw() -> void:
	var progress := clampf(_effect_age / maxf(_effect_duration, 0.01), 0.0, 1.0)
	var fade := 1.0 - progress
	var spread := lerpf(5.0, 27.0 if _burst_crit else 19.0, progress)
	var ray_count := 8 if _burst_crit else 5
	for i in range(ray_count):
		var angle := _burst_angle + TAU * float(i) / float(ray_count)
		var direction := Vector2.RIGHT.rotated(angle)
		var ray_color := _burst_tint
		ray_color.a *= fade * (0.9 if i % 2 == 0 else 0.55)
		draw_line(direction * spread * 0.45, direction * spread, ray_color, 2.2 if _burst_crit else 1.5, true)
	# A readable expanding ring marks every confirmed hit; critical hits get
	# a second, brighter ring without adding screen-filling flash.
	var ring_color := _burst_tint
	ring_color.a *= fade * (0.48 if _burst_crit else 0.34)
	var ring_radius := lerpf(5.0, 24.0 if _burst_crit else 16.0, progress)
	draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 24, ring_color, 1.6 if _burst_crit else 1.2, true)
	if _burst_crit:
		var crit_ring_color := Color(1.0, 0.92, 0.65, fade * 0.8)
		draw_arc(Vector2.ZERO, lerpf(7.0, 30.0, progress), 0.0, TAU, 32, crit_ring_color, 2.0, true)

func setup(is_crit: bool, hit_pos: Vector2, hit_normal: Vector2 = Vector2.ZERO, tint: Color = Color.WHITE) -> void:
	global_position = hit_pos
	z_index = 35
	_effect_age = 0.0
	_effect_duration = 0.18 if is_crit else 0.12
	_burst_tint = tint
	_burst_crit = is_crit
	_burst_angle = hit_normal.angle() if hit_normal.length_squared() > 0.01 else randf() * TAU
	
	sprite = Sprite2D.new()
	var tex_path := "res://assets/sprites/vfx/impact_crit.png" if is_crit else "res://assets/sprites/vfx/impact_spark.png"
	sprite.texture = TextureLoader.get_texture(tex_path)
	
	if hit_normal.length_squared() > 0.01:
		sprite.rotation = hit_normal.angle()
	else:
		sprite.rotation = randf() * TAU
		
	sprite.modulate = tint
	sprite.scale = Vector2(0.22, 0.22)
	add_child(sprite)
	
	var tw := create_tween().set_parallel(true)
	var target_scale := Vector2(1.3, 1.3) if is_crit else Vector2(0.95, 0.95)
	var duration := _effect_duration
	
	tw.tween_property(sprite, "scale", target_scale, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(sprite, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(queue_free)
