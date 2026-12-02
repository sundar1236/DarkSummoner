class_name GearPickup
extends Area2D

const ItemDatabaseClass = preload("res://scripts/items/item_database.gd")
const ItemInstanceClass = preload("res://scripts/items/item_instance.gd")

var item_id: String = ""
var item_data: ItemData
var target_player: Node2D
var magnetize_delay: float = 0.35
var magnetized: bool = false
var pickup_speed: float = 360.0
var collected: bool = false
var granted_to_profile: bool = false
var visual: Sprite2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false
	z_index = 18
	visual = Sprite2D.new()
	visual.name = "GearIcon"
	visual.scale = Vector2(0.48, 0.48)
	add_child(visual)
	_apply_item_visual()

func setup(p_item_id: String, start_position: Vector2) -> void:
	item_id = p_item_id
	item_data = ItemDatabaseClass.get_item(item_id)
	global_position = start_position
	if item_data and not granted_to_profile:
		var saved_instance = ItemInstanceClass.new(item_data)
		granted_to_profile = SaveManager.add_gear_item(saved_instance)
		if granted_to_profile:
			GameManager.recalculate_stats_and_synergies()
	_apply_item_visual()
	queue_redraw()

func _apply_item_visual() -> void:
	if is_instance_valid(visual) and item_data:
		visual.texture = item_data.get_icon_texture()
		visual.modulate = Color.WHITE

func _draw() -> void:
	var tier_color := Color(0.72, 0.78, 0.88, 0.95)
	if item_data:
		match item_data.tier:
			2: tier_color = Color(0.35, 0.75, 1.0, 0.98)
			3: tier_color = Color(0.78, 0.38, 1.0, 0.98)
	draw_circle(Vector2(0, 8), 26.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.10))
	draw_arc(Vector2(0, 8), 23.0, 0.0, TAU, 36, tier_color, 2.5)
	draw_circle(Vector2.ZERO, 3.0, Color.WHITE)

func _physics_process(delta: float) -> void:
	if collected:
		return
	if not magnetized:
		magnetize_delay -= delta
		if magnetize_delay <= 0.0:
			magnetized = true
	if not is_instance_valid(target_player):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			target_player = players[0] as Node2D
	if not magnetized or not is_instance_valid(target_player):
		return
	var to_player := target_player.global_position - global_position
	if to_player.length() <= 26.0:
		_collect()
		return
	global_position += to_player.normalized() * minf(pickup_speed * delta, to_player.length())

func _collect() -> void:
	if collected or not item_data:
		return
	if not granted_to_profile:
		var instance = ItemInstanceClass.new(item_data)
		if not SaveManager.add_gear_item(instance):
			return
		granted_to_profile = true
		GameManager.recalculate_stats_and_synergies()
	collected = true
	for hud in get_tree().get_nodes_in_group("combat_hud"):
		if is_instance_valid(hud) and hud.has_method("show_announcement"):
			hud.show_announcement("✦ GEAR ACQUIRED: %s ✦" % item_data.name.to_upper(), 2.2, Color(0.42, 0.82, 1.0))
	if AudioManager:
		AudioManager.play_sfx("item_merge")
	queue_free()
