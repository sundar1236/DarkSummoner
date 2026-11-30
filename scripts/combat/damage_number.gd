class_name DamageNumber
extends Node2D

# Lightweight floating damage indicator with critical bounce and smooth fade out.

var label: Label

func _init() -> void:
	z_index = 50

func setup(amount: float, is_crit: bool, start_pos: Vector2) -> void:
	global_position = start_pos + Vector2(randf_range(-12.0, 12.0), randf_range(-10.0, 5.0))
	
	label = Label.new()
	var val: int = int(round(amount))
	
	if is_crit:
		label.text = "✦ %d ✦" % val
		label.modulate = Color(1.0, 0.84, 0.22, 1.0)
		scale = Vector2(1.38, 1.38)
		label.add_theme_font_size_override("font_size", 30)
		label.add_theme_color_override("font_outline_color", Color(0.20, 0.10, 0.02, 1.0))
		label.add_theme_constant_override("outline_size", 4)
	else:
		label.text = "%d" % val
		label.modulate = Color(1.0, 0.97, 0.90, 1.0)
		scale = Vector2(1.08, 1.08)
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.10, 1.0))
		label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
		
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = -Vector2(40, 15)
	label.size = Vector2(80, 30)
	add_child(label)
	
	var reduced_motion := bool(SaveManager.settings_data.get("reduced_motion", false)) if SaveManager else false
	var fade_duration := 0.32 if reduced_motion else 0.55
	var tween := create_tween().set_parallel(true)
	# Quick scale pop makes damage readable without relying on color alone.
	var pop_scale := Vector2(1.12, 1.12) if not is_crit else Vector2(1.48, 1.48)
	tween.tween_property(self, "scale", pop_scale, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Float upward with less motion on low-effects mode.
	var travel_distance := 22.0 if reduced_motion else (55.0 if is_crit else 40.0)
	var target_y := global_position.y - travel_distance
	tween.tween_property(self, "global_position:y", target_y, fade_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# Keep critical-hit scale animation disabled on low-effects mode.
	if is_crit and not reduced_motion:
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), fade_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Fade out
	tween.tween_property(self, "modulate:a", 0.0, fade_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)
