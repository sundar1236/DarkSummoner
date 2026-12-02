class_name DirectionalSprite8
extends Node2D

# Renders an 8-directional split sprite strip (8 horizontal frames:
# 0=e, 1=se, 2=s, 3=sw, 4=w, 5=nw, 6=n, 7=ne) with smooth octant facing
# and responsive 2.5D procedural animation states.
# Also supports multi-state sprite strips (e.g., Kael Varyn's 64-pose sheet
# cut into idle/run/attack/dodge/hurt/skill/defeat/victory strips).

const DIRECTION_NAMES: Array[String] = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const WALK_GAIT_SHADER_PATH := "res://assets/shaders/walk_gait_8dir.gdshader"

# Per-hero 8-dir [leg_split_x, dir_mode (0=profile, 0.5=diagonal, 1=front/back), leg_half_w, hip_y]
const HERO_GAIT_PROFILES: Dictionary = {
	"shadow_hunter": {
		"splits": [0.46, 0.53, 0.50, 0.47, 0.54, 0.44, 0.50, 0.52],
		"modes": [0.0, 0.5, 1.0, 0.5, 0.0, 0.5, 1.0, 0.5],
		"half_w": 0.145,
		"hip_y": 0.72
	},
	"kael_varyn": {
		"splits": [0.42, 0.56, 0.45, 0.45, 0.55, 0.49, 0.50, 0.50],
		"modes": [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1.0, 0.5],
		"half_w": 0.16,
		"hip_y": 0.71
	},
	"storm_reaper": {
		"splits": [0.48, 0.51, 0.50, 0.49, 0.52, 0.49, 0.50, 0.50],
		"modes": [0.0, 0.5, 1.0, 0.5, 0.0, 0.5, 1.0, 0.5],
		"half_w": 0.135,
		"hip_y": 0.75
	},
	"soul_binder": {
		"splits": [0.48, 0.50, 0.50, 0.50, 0.52, 0.49, 0.50, 0.50],
		"modes": [0.0, 0.5, 1.0, 0.5, 0.0, 0.5, 1.0, 0.5],
		"half_w": 0.135,
		"hip_y": 0.75
	}
}

# Maps 8 octants (0=e, 1=se, 2=s, 3=sw, 4=w, 5=nw, 6=n, 7=ne) to [5dir_row, flip_h].
# 5-direction sheets store rows in order: 0=s, 1=sw, 2=w, 3=nw, 4=n.
const DIR5_OCTANT_MAP: Array = [
	[2, true],  # 0: e  -> mirrored w
	[1, true],  # 1: se -> mirrored sw
	[0, false], # 2: s
	[1, false], # 3: sw
	[2, false], # 4: w
	[3, false], # 5: nw
	[4, false], # 6: n
	[3, true],  # 7: ne -> mirrored nw
]

var sprite: Sprite2D
var current_direction_index: int = 2 # Default facing South (toward camera)
var current_direction_name: String = "s"
var base_scale: Vector2 = Vector2.ONE
var base_offset_y: float = 0.0
var is_loaded: bool = false
var _base_tint: Color = Color.WHITE
var _enraged: bool = false
var _anim_state: String = "idle"
var _attack_flash_timer: float = 0.0
const ATTACK_FLASH_DURATION: float = 0.16
const ATTACK_FLASH_TINT: Color = Color(1.0, 0.96, 0.82, 1.0)

var _gait_hero_id: String = ""
var _gait_material: ShaderMaterial
var _gait_walk_blend: float = 0.0
var _gait_stride_phase: float = 0.0

# Multi-state animation strip support
var _multi_state_enabled: bool = false
var _state_strips: Dictionary = {} # state_key -> {texture, hframes, vframes, directional_8, directional_5, fps, loop, scale, offset_y}
var _active_strip_state: String = "idle"
var _state_elapsed: float = 0.0
var _current_anim_col: int = 0
var _desired_height_px: float = 88.0
var _foot_offset_y: float = 20.0

func _init() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite8Dir"
	sprite.centered = true
	sprite.hframes = 8
	sprite.vframes = 1
	sprite.frame = current_direction_index
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(sprite)

func setup(strip_path: String, desired_height_px: float = 88.0, foot_offset_y: float = 20.0) -> bool:
	is_loaded = false
	_multi_state_enabled = false
	_state_strips.clear()
	_desired_height_px = desired_height_px
	_foot_offset_y = foot_offset_y
	if strip_path.is_empty():
		return false
	var tex := TextureLoader.get_texture(strip_path)
	if tex == null:
		return false

	var tex_h := maxf(float(tex.get_height()), 1.0)
	var s := desired_height_px / tex_h
	base_scale = Vector2(s, s)
	# Frames are foot-aligned at ~94% height; center sprite vertically above foot_offset_y.
	base_offset_y = foot_offset_y - (tex_h * 0.44 * s)

	sprite.texture = tex
	sprite.hframes = 8
	sprite.vframes = 1
	sprite.flip_h = false
	sprite.frame = current_direction_index
	sprite.scale = base_scale
	sprite.position = Vector2(0.0, base_offset_y)
	sprite.modulate = _resolved_tint()
	is_loaded = true
	return true

func setup_multi_state(state_config: Dictionary, desired_height_px: float = 88.0, foot_offset_y: float = 20.0) -> bool:
	is_loaded = false
	_multi_state_enabled = false
	_state_strips.clear()
	_desired_height_px = desired_height_px
	_foot_offset_y = foot_offset_y

	for state_key in state_config:
		var cfg: Variant = state_config[state_key]
		if not cfg is Dictionary:
			continue
		var path := str(cfg.get("path", ""))
		if path.is_empty():
			continue
		var tex := TextureLoader.get_texture(path)
		if tex == null:
			continue
		var hframes := maxi(1, int(cfg.get("hframes", 8)))
		var vframes := maxi(1, int(cfg.get("vframes", 1)))
		var directional_5 := bool(cfg.get("directional_5", false))
		var directional_8 := bool(cfg.get("directional_8", not directional_5))
		var cell_h := maxf(float(tex.get_height()) / float(vframes), 1.0)
		var s := desired_height_px / cell_h
		_state_strips[str(state_key)] = {
			"texture": tex,
			"hframes": hframes,
			"vframes": vframes,
			"directional_8": directional_8,
			"directional_5": directional_5,
			"fps": maxf(1.0, float(cfg.get("fps", 10.0))),
			"loop": bool(cfg.get("loop", str(state_key) != "defeat")),
			"scale": Vector2(s, s),
			"offset_y": foot_offset_y - (cell_h * 0.44 * s)
		}

	if not _state_strips.has("idle"):
		return false

	_multi_state_enabled = true
	_active_strip_state = ""
	_apply_strip_state("idle")
	sprite.modulate = _resolved_tint()
	is_loaded = true
	return true

func _resolve_strip_state_key(state: String) -> String:
	var normalized := state.to_lower()
	match normalized:
		"move", "run":
			normalized = "run"
		"attack", "attack_1", "attack_2", "attack_3":
			normalized = "attack"
		"death", "defeat":
			normalized = "defeat"
	if _state_strips.has(normalized):
		return normalized
	return "idle"

func _apply_strip_state(strip_key: String) -> void:
	if not _multi_state_enabled or not _state_strips.has(strip_key):
		return
	if _active_strip_state == strip_key:
		return
	_active_strip_state = strip_key
	_state_elapsed = 0.0
	_current_anim_col = 0
	var info: Dictionary = _state_strips[strip_key]
	base_scale = info["scale"]
	base_offset_y = float(info["offset_y"])
	if is_instance_valid(sprite):
		sprite.texture = info["texture"]
		sprite.hframes = int(info["hframes"])
		sprite.vframes = int(info.get("vframes", 1))
		_apply_current_frame(0)
		sprite.scale = base_scale
		sprite.position = Vector2(0.0, base_offset_y)

func _apply_current_frame(anim_col: int = 0) -> void:
	if not is_instance_valid(sprite):
		return
	_current_anim_col = anim_col
	if not _multi_state_enabled:
		sprite.flip_h = false
		sprite.frame = clampi(current_direction_index, 0, maxi(0, sprite.hframes - 1))
		return
	var info: Dictionary = _state_strips.get(_active_strip_state, {})
	if bool(info.get("directional_5", false)):
		var mapping: Array = DIR5_OCTANT_MAP[clampi(current_direction_index, 0, 7)]
		var row_idx := clampi(int(mapping[0]), 0, maxi(0, sprite.vframes - 1))
		var col_idx := clampi(anim_col, 0, maxi(0, sprite.hframes - 1))
		sprite.flip_h = bool(mapping[1])
		sprite.frame_coords = Vector2i(col_idx, row_idx)
	elif bool(info.get("directional_8", true)):
		sprite.flip_h = false
		sprite.frame = clampi(current_direction_index, 0, maxi(0, sprite.hframes - 1))
	else:
		sprite.flip_h = false
		sprite.frame = clampi(anim_col, 0, maxi(0, sprite.hframes - 1))

func set_facing_vector(dir: Vector2) -> void:
	if dir.length_squared() < 0.0025:
		return
	var octant := posmod(roundi(dir.angle() / (PI / 4.0)), 8)
	if octant != current_direction_index:
		current_direction_index = octant
		current_direction_name = DIRECTION_NAMES[octant]
		if is_instance_valid(sprite) and _is_current_strip_directional():
			_apply_current_frame(_current_anim_col)

func set_direction_name(dir_name: String) -> void:
	var idx := DIRECTION_NAMES.find(dir_name.to_lower())
	if idx < 0:
		return
	current_direction_index = idx
	current_direction_name = DIRECTION_NAMES[idx]
	if is_instance_valid(sprite) and _is_current_strip_directional():
		_apply_current_frame(_current_anim_col)

func _is_current_strip_directional() -> bool:
	if not _multi_state_enabled:
		return true
	if _state_strips.has(_active_strip_state):
		var info: Dictionary = _state_strips[_active_strip_state]
		return bool(info.get("directional_5", false)) or bool(info.get("directional_8", true))
	return true

func _is_current_strip_5dir() -> bool:
	if not _multi_state_enabled or not _state_strips.has(_active_strip_state):
		return false
	return bool(_state_strips[_active_strip_state].get("directional_5", false))

func set_tint(tint: Color) -> void:
	_base_tint = tint
	if is_instance_valid(sprite):
		sprite.modulate = _resolved_tint()

func set_enraged(enraged: bool) -> void:
	_enraged = enraged
	if is_instance_valid(sprite):
		sprite.modulate = _resolved_tint()

func trigger_attack_pulse() -> void:
	_attack_flash_timer = ATTACK_FLASH_DURATION
	if _multi_state_enabled and _active_strip_state == "attack":
		_state_elapsed = 0.0

func _resolved_tint() -> Color:
	if _enraged:
		return _base_tint * Color(1.28, 0.52, 0.48, 1.0)
	return _base_tint

func set_gait_profile(hero_id: String) -> void:
	var normalized := hero_id.to_lower()
	if not HERO_GAIT_PROFILES.has(normalized):
		normalized = "shadow_hunter"
	_gait_hero_id = normalized
	_ensure_gait_material()

func _ensure_gait_material() -> void:
	if _gait_material or not is_instance_valid(sprite):
		return
	if not ResourceLoader.exists(WALK_GAIT_SHADER_PATH):
		return
	var shader := load(WALK_GAIT_SHADER_PATH) as Shader
	if shader == null:
		return
	_gait_material = ShaderMaterial.new()
	_gait_material.shader = shader
	_gait_material.set_shader_parameter("u_hframes", float(maxi(1, sprite.hframes)))
	_gait_material.set_shader_parameter("u_walk_amount", 0.0)
	sprite.material = _gait_material

func get_gait_stride_phase() -> float:
	return _gait_stride_phase

func update_pose(state: String, anim_time: float, delta: float = 0.016, velocity: Vector2 = Vector2.ZERO, motion_style: String = "default") -> void:
	if not is_loaded or not is_instance_valid(sprite):
		return
	_anim_state = state
	if _attack_flash_timer > 0.0:
		_attack_flash_timer = maxf(0.0, _attack_flash_timer - delta)

	if _multi_state_enabled:
		var strip_key := _resolve_strip_state_key(state)
		_apply_strip_state(strip_key)
		_state_elapsed += delta
		var strip_info: Dictionary = _state_strips.get(_active_strip_state, {})
		var total_frames := maxi(1, int(strip_info.get("hframes", 1)))
		if bool(strip_info.get("directional_5", false)):
			var fps := maxf(1.0, float(strip_info.get("fps", 10.0)))
			var raw_idx := int(floor(_state_elapsed * fps))
			var col := posmod(raw_idx, total_frames) if bool(strip_info.get("loop", true)) else mini(raw_idx, total_frames - 1)
			_apply_current_frame(col)
		elif bool(strip_info.get("directional_8", true)):
			_apply_current_frame(0)
		else:
			var col := 0
			if _active_strip_state == "defeat":
				col = mini(int(floor(_state_elapsed * 9.0)), total_frames - 1)
			elif _active_strip_state == "skill":
				col = posmod(int(floor(_state_elapsed * 14.0)), total_frames)
			else:
				col = posmod(int(floor(_state_elapsed * 10.0)), total_frames)
			_apply_current_frame(col)

	var bob_y := 0.0
	var sx := 1.0
	var sy := 1.0
	var rot := 0.0
	var is_5dir := _is_current_strip_5dir()
	var is_hero_walk := (motion_style == "hero") and not is_5dir
	var motion_scale := 0.0 if is_5dir else (0.55 if _multi_state_enabled else 1.0)
	var walk_target := 1.0 if (is_hero_walk and state in ["move", "run"]) else 0.0
	_gait_walk_blend = move_toward(_gait_walk_blend, walk_target, clampf(delta * 12.0, 0.0, 1.0))

	match state:
		"move", "run":
			var cadence := 13.5 if is_hero_walk else 12.0
			var stride_height := 5.0
			var stride_sway := 0.05
			match motion_style:
				"hero":
					cadence = 13.5
					stride_height = 1.6
					stride_sway = 0.032
				"swarmer":
					cadence = 17.0
					stride_height = 3.8
					stride_sway = 0.075
				"cultist":
					cadence = 7.0
					stride_height = 2.2
					stride_sway = 0.018
				"charger":
					cadence = 9.0
					stride_height = 6.5
					stride_sway = 0.035
				"elite":
					cadence = 7.5
					stride_height = 3.2
					stride_sway = 0.025
				"mini_boss":
					cadence = 6.0
					stride_height = 2.6
					stride_sway = 0.018
			var speed_factor := clampf(velocity.length() / 180.0, 0.75, 1.4) if velocity.length_squared() > 1.0 else 1.0
			var stride_phase := anim_time * cadence * speed_factor
			if motion_style == "hero":
				_gait_stride_phase += clampf(delta, 0.0, 0.05) * cadence * speed_factor
				stride_phase = _gait_stride_phase
			if is_hero_walk:
				# Ground-anchored settle: planted boot stays on the floor shadow while
				# the torso settles slightly on footstrike instead of floating upward.
				var settle := 1.0 - absf(sin(stride_phase))
				bob_y = settle * stride_height - 0.5
				sx = 1.0 + (0.025 - settle * 0.03)
				sy = 1.0 + (-0.02 + settle * 0.025)
				rot = sin(stride_phase) * stride_sway
			else:
				var bounce := absf(sin(stride_phase))
				bob_y = -bounce * stride_height * motion_scale
				sx = 1.0 + (-0.04 + bounce * 0.05) * motion_scale
				sy = 1.0 + (0.04 - bounce * 0.05) * motion_scale
				rot = sin(stride_phase) * stride_sway * motion_scale
		"attack", "attack_1", "attack_2", "attack_3":
			var swing := sin(anim_time * 24.0)
			bob_y = (-3.0 + swing * 2.0) * motion_scale
			sx = 1.0 + 0.12 * motion_scale
			sy = 1.0 - 0.08 * motion_scale
			rot = swing * 0.09 * motion_scale
		"skill":
			bob_y = (-7.0 + sin(anim_time * 10.0) * 3.0) * motion_scale
			sx = 1.0 + 0.08 * motion_scale
			sy = 1.0 + 0.08 * motion_scale
		"dodge":
			sx = 1.0 + 0.18 * motion_scale
			sy = 1.0 - 0.14 * motion_scale
		"hurt":
			sx = 1.0 - 0.10 * motion_scale
			sy = 1.0 + 0.12 * motion_scale
			rot = -0.10 * motion_scale
		"defeat", "death":
			if not _multi_state_enabled:
				bob_y = 10.0
				sx = 1.18
				sy = 0.55
				rot = 0.35
		"victory":
			bob_y = -absf(sin(anim_time * 6.5)) * 10.0 * motion_scale
			sx = 1.0 + 0.04 * motion_scale
			sy = 1.0 + 0.06 * motion_scale
		_:
			# Archetype-specific idle silhouettes remain subtle to preserve readability.
			var breath_rate := 3.2
			var breath_height := 1.8
			match motion_style:
				"swarmer":
					breath_rate = 5.0
					breath_height = 1.1
				"cultist":
					breath_rate = 2.6
					breath_height = 3.8
				"charger":
					breath_rate = 2.4
					breath_height = 1.5
				"elite":
					breath_rate = 2.0
					breath_height = 1.2
				"mini_boss":
					breath_rate = 1.7
					breath_height = 2.4
			if motion_scale > 0.0:
				var breath := sin(anim_time * breath_rate)
				bob_y = breath * breath_height
				sx = 1.0 - breath * 0.02
				sy = 1.0 + breath * 0.025

	if _enraged:
		sx *= 1.08
		sy *= 1.08

	var flash_strength := clampf(_attack_flash_timer / ATTACK_FLASH_DURATION, 0.0, 1.0) * 0.9
	sprite.modulate = _resolved_tint().lerp(ATTACK_FLASH_TINT, flash_strength)
	sprite.position = Vector2(0.0, base_offset_y + bob_y)
	sprite.scale = Vector2(base_scale.x * sx, base_scale.y * sy)
	sprite.rotation = rot

	if is_hero_walk and not _gait_hero_id.is_empty():
		_ensure_gait_material()
	if _gait_material:
		var directional := _is_current_strip_directional()
		var walk_val := _gait_walk_blend if (is_hero_walk and directional) else 0.0
		_gait_material.set_shader_parameter("u_hframes", float(maxi(1, sprite.hframes)))
		_gait_material.set_shader_parameter("u_walk_amount", walk_val)
		_gait_material.set_shader_parameter("u_stride_phase", _gait_stride_phase)
		if walk_val > 0.005:
			var prof: Dictionary = HERO_GAIT_PROFILES.get(_gait_hero_id, HERO_GAIT_PROFILES["shadow_hunter"])
			var idx := clampi(current_direction_index, 0, 7)
			var splits: Array = prof.get("splits", [])
			var modes: Array = prof.get("modes", [])
			_gait_material.set_shader_parameter("u_leg_split_x", float(splits[idx]) if idx < splits.size() else 0.5)
			_gait_material.set_shader_parameter("u_dir_mode", float(modes[idx]) if idx < modes.size() else 1.0)
			_gait_material.set_shader_parameter("u_leg_half_w", float(prof.get("half_w", 0.145)))
			_gait_material.set_shader_parameter("u_hip_y", float(prof.get("hip_y", 0.73)))
