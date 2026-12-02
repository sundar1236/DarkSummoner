class_name ArenaRoomLayout
extends Node2D

# Procedural architectural inlay layered over the authored floor paintings.
# The floor illustration supplies atmosphere; this node supplies readable room
# geometry, paths, landmarks and a distinct visual identity for each dominion.

const ROOM_SIZE := Vector2(720.0, 1280.0)
const ROOM_RECT := Rect2(42.0, 86.0, 636.0, 1080.0)

var floor_number: int = 1
var level_number: int = 1
var encounter_type: String = "normal"
var accent := Color(0.62, 0.28, 0.92, 0.38)
var edge := Color(0.12, 0.08, 0.18, 0.72)
var floor_line := Color(0.78, 0.68, 0.92, 0.10)

func _ready() -> void:
	set_room_context(GameManager.floor_number, GameManager.level_number, GameManager.current_encounter_type)

func set_room_context(p_floor: int, p_level: int, p_encounter: String = "normal") -> void:
	floor_number = maxi(p_floor, 1)
	level_number = maxi(p_level, 1)
	encounter_type = p_encounter
	match posmod(floor_number - 1, 5):
		0:
			accent = Color(0.70, 0.34, 1.0, 0.42)
			edge = Color(0.12, 0.07, 0.20, 0.82)
			floor_line = Color(0.75, 0.58, 1.0, 0.12)
		1:
			accent = Color(1.0, 0.38, 0.10, 0.40)
			edge = Color(0.22, 0.08, 0.035, 0.82)
			floor_line = Color(1.0, 0.62, 0.25, 0.13)
		2:
			accent = Color(0.28, 0.78, 1.0, 0.42)
			edge = Color(0.035, 0.12, 0.20, 0.82)
			floor_line = Color(0.62, 0.88, 1.0, 0.14)
		3:
			accent = Color(0.40, 0.90, 0.34, 0.38)
			edge = Color(0.045, 0.13, 0.07, 0.84)
			floor_line = Color(0.62, 0.95, 0.50, 0.12)
		4:
			accent = Color(1.0, 0.25, 0.34, 0.44)
			edge = Color(0.20, 0.035, 0.065, 0.86)
			floor_line = Color(1.0, 0.55, 0.60, 0.14)
	queue_redraw()

func _draw() -> void:
	_draw_room_boundary()
	_draw_floor_grid()
	_draw_corner_landmarks()
	match posmod(floor_number - 1, 5):
		0: _draw_abyssal_ruins()
		1: _draw_ember_catacombs()
		2: _draw_frostbound_crypt()
		3: _draw_blighted_sanctum()
		4: _draw_crimson_throne()
	if encounter_type == "elite":
		_draw_elite_seal()
	elif encounter_type == "boss" or level_number >= 5:
		_draw_boss_seal()

func _draw_room_boundary() -> void:
	var r := ROOM_RECT
	draw_rect(Rect2(r.position + Vector2(0, 8), r.size), edge, false, 10.0, true)
	draw_rect(r, accent, false, 2.0, true)
	# Corner brackets make the playable room read as a constructed chamber.
	for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var sx := 1.0 if corner.x < ROOM_SIZE.x * 0.5 else -1.0
		var sy := 1.0 if corner.y < ROOM_SIZE.y * 0.5 else -1.0
		draw_line(corner + Vector2(0, 28 * sy), corner, accent, 5.0, true)
		draw_line(corner, corner + Vector2(28 * sx, 0), accent, 5.0, true)

func _draw_floor_grid() -> void:
	for x in range(88, 650, 70):
		draw_line(Vector2(x, 112), Vector2(x, 1140), floor_line, 1.0, true)
	for y in range(154, 1140, 70):
		draw_line(Vector2(64, y), Vector2(656, y), floor_line, 1.0, true)
	# Broken seams vary with the encounter level without changing navigation.
	var phase := posmod(level_number * 3 + floor_number, 7)
	for i in range(5):
		var x := 118.0 + float(i) * 118.0
		var y := 260.0 + float(posmod(i * 173 + phase * 41, 690))
		draw_line(Vector2(x - 12, y - 9), Vector2(x + 8, y + 13), Color(accent.r, accent.g, accent.b, 0.16), 2.0, true)

func _draw_corner_landmarks() -> void:
	for p in [Vector2(92, 150), Vector2(628, 150), Vector2(92, 1100), Vector2(628, 1100)]:
		draw_circle(p + Vector2(0, 5), 28.0, Color(0, 0, 0, 0.22))
		draw_circle(p, 22.0, edge)
		draw_arc(p, 23.0, 0.0, TAU, 32, accent, 2.0)
		draw_circle(p, 5.0, accent)

func _draw_abyssal_ruins() -> void:
	var c := Vector2(360, 640)
	draw_arc(c, 178.0, 0.0, TAU, 72, accent, 3.0)
	draw_arc(c, 150.0, 0.0, TAU, 72, floor_line, 2.0)
	for i in range(8):
		var a := TAU * float(i) / 8.0
		draw_line(c + Vector2.RIGHT.rotated(a) * 154.0, c + Vector2.RIGHT.rotated(a) * 210.0, accent, 3.0, true)
		draw_circle(c + Vector2.RIGHT.rotated(a) * 210.0, 8.0, accent)
	_draw_broken_pillar(Vector2(170, 430), 0.82)
	_draw_broken_pillar(Vector2(550, 850), 0.72)

func _draw_ember_catacombs() -> void:
	for y in [330.0, 640.0, 950.0]:
		for x in [180.0, 540.0]:
			var coffin := Rect2(Vector2(x - 34, y - 76), Vector2(68, 152))
			draw_rect(coffin, edge, true)
			draw_rect(coffin, accent, false, 3.0, true)
			draw_line(Vector2(x, y - 55), Vector2(x, y + 55), floor_line, 2.0, true)
	for x in [280.0, 440.0]:
		draw_line(Vector2(x, 160), Vector2(x, 1120), accent, 2.0, true)
		draw_circle(Vector2(x, 640), 10.0, accent)

func _draw_frostbound_crypt() -> void:
	var c := Vector2(360, 640)
	for radius in [120.0, 190.0, 260.0]:
		draw_arc(c, radius, 0.0, TAU, 64, floor_line, 2.0)
	for p in [Vector2(165, 330), Vector2(555, 330), Vector2(165, 950), Vector2(555, 950)]:
		var shard := PackedVector2Array([p + Vector2(0, -48), p + Vector2(28, 0), p + Vector2(0, 56), p + Vector2(-24, 0)])
		draw_colored_polygon(shard, Color(accent.r, accent.g, accent.b, 0.16))
		draw_polyline(PackedVector2Array([shard[0], shard[1], shard[2], shard[3], shard[0]]), accent, 2.0, true)

func _draw_blighted_sanctum() -> void:
	for side in [-1.0, 1.0]:
		for i in range(3):
			var y := 330.0 + float(i) * 300.0
			var start := Vector2(80.0 if side < 0.0 else 640.0, y)
			var points := PackedVector2Array([start, start + Vector2(42.0 * side, -34), start + Vector2(18.0 * side, 18), start + Vector2(64.0 * side, 72)])
			draw_polyline(points, Color(accent.r, accent.g, accent.b, 0.30), 13.0, true)
			draw_polyline(points, accent, 2.0, true)
	draw_arc(Vector2(360, 640), 150.0, 0.2, PI - 0.2, 48, accent, 3.0)

func _draw_crimson_throne() -> void:
	var dais := Rect2(Vector2(180, 180), Vector2(360, 920))
	draw_rect(dais, Color(accent.r, accent.g, accent.b, 0.035), true)
	draw_rect(dais, accent, false, 3.0, true)
	for y in [330.0, 640.0, 950.0]:
		draw_line(Vector2(205, y), Vector2(515, y), floor_line, 3.0, true)
	draw_arc(Vector2(360, 300), 82.0, 0.0, TAU, 64, accent, 4.0)
	draw_arc(Vector2(360, 300), 58.0, 0.0, TAU, 64, floor_line, 2.0)

func _draw_broken_pillar(p: Vector2, scale_value: float) -> void:
	var size := Vector2(38.0, 72.0) * scale_value
	var rect := Rect2(p - size * 0.5, size)
	draw_rect(rect.grow(5.0), Color(0, 0, 0, 0.20), true)
	draw_rect(rect, edge, true)
	draw_rect(rect, accent, false, 2.0, true)
	draw_line(rect.position + Vector2(6, 12), rect.end - Vector2(6, 12), floor_line, 2.0, true)

func _draw_elite_seal() -> void:
	var c := Vector2(360, 640)
	draw_arc(c, 248.0, 0.0, TAU, 72, Color(1.0, 0.46, 0.12, 0.28), 4.0)
	draw_arc(c, 232.0, 0.0, TAU, 72, Color(1.0, 0.46, 0.12, 0.18), 2.0)

func _draw_boss_seal() -> void:
	var c := Vector2(360, 640)
	draw_arc(c, 272.0, 0.0, TAU, 80, Color(1.0, 0.22, 0.30, 0.30), 5.0)
	draw_arc(c, 246.0, 0.0, TAU, 80, Color(1.0, 0.22, 0.30, 0.18), 2.0)
