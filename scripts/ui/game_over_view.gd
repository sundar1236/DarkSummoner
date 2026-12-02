class_name GameOverView
extends Control

# Defeat / Floor Retry modal.
# Preserves permanent Shades and restarts the player at Level 1 of the same floor.
# Offers Revive when available via divine blessings or talent perks.

signal retry_requested()
signal sanctuary_requested()
signal revive_requested()

@export var lbl_title: Label
@export var lbl_floor_info: Label
@export var lbl_shades_saved: Label
@export var lbl_run_shades_saved: Label = null
@export var btn_revive: Button = null
@export var btn_retry: Button
@export var btn_sanctuary: Button

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

func _ready() -> void:
	_apply_styles()
	if btn_revive:
		btn_revive.pressed.connect(func():
			if GameManager.use_revive():
				btn_revive.disabled = true
				btn_revive.text = "✦ REVIVED — RETURN TO BATTLE ✦"
				revive_requested.emit()
		)
	if btn_retry:
		btn_retry.pressed.connect(func(): retry_requested.emit())
	if btn_sanctuary:
		btn_sanctuary.pressed.connect(func(): sanctuary_requested.emit())
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)

func _make_style(bg: Color, border: Color, border_w: int = 1, radius: int = 10, pad: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb

func _apply_styles() -> void:
	var card := get_node_or_null("Card") as PanelContainer
	if card:
		card.add_theme_stylebox_override("panel", _make_style(Color(0.10, 0.05, 0.08, 0.96), Color(0.76, 0.24, 0.30, 0.90), 2, 16, 26))
	if btn_revive:
		btn_revive.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45, 1.0))
		btn_revive.add_theme_stylebox_override("normal", _make_style(Color(0.24, 0.18, 0.08, 0.96), Color(0.95, 0.78, 0.30, 0.95), 2, 10, 10))
		btn_revive.add_theme_stylebox_override("hover", _make_style(Color(0.32, 0.24, 0.10, 0.98), Color(1.0, 0.86, 0.40, 1.0), 2, 10, 10))
		btn_revive.add_theme_stylebox_override("pressed", _make_style(Color(0.18, 0.13, 0.06, 0.98), Color(0.95, 0.78, 0.30, 0.95), 2, 10, 10))
	if btn_retry:
		btn_retry.add_theme_color_override("font_color", Color(0.98, 0.90, 0.72, 1.0))
		btn_retry.add_theme_stylebox_override("normal", _make_style(Color(0.28, 0.11, 0.15, 0.96), Color(0.88, 0.35, 0.42, 0.92), 2, 10, 10))
		btn_retry.add_theme_stylebox_override("hover", _make_style(Color(0.36, 0.15, 0.20, 0.98), Color(0.96, 0.45, 0.50, 1.0), 2, 10, 10))
		btn_retry.add_theme_stylebox_override("pressed", _make_style(Color(0.22, 0.08, 0.12, 0.98), Color(0.88, 0.35, 0.42, 0.92), 2, 10, 10))
	if btn_sanctuary:
		btn_sanctuary.text = "RETURN TO CAMPAIGN"
		btn_sanctuary.add_theme_color_override("font_color", Color(0.86, 0.82, 0.94, 1.0))
		btn_sanctuary.add_theme_stylebox_override("normal", _make_style(Color(0.13, 0.11, 0.20, 0.95), Color(0.48, 0.40, 0.65, 0.82), 1, 10, 10))
		btn_sanctuary.add_theme_stylebox_override("hover", _make_style(Color(0.19, 0.16, 0.28, 0.98), Color(0.65, 0.54, 0.85, 0.95), 1, 10, 10))
		btn_sanctuary.add_theme_stylebox_override("pressed", _make_style(Color(0.10, 0.08, 0.16, 0.98), Color(0.48, 0.40, 0.65, 0.82), 1, 10, 10))

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var half_w := clampf((vp.x - float(safe.get("left", 14.0)) - float(safe.get("right", 14.0)) - 28.0) * 0.5, 140.0, 260.0)
	var half_h := clampf((vp.y - float(safe.get("top", 24.0)) - float(safe.get("bottom", 20.0)) - 48.0) * 0.5, 180.0, 240.0)
	var target := get_node_or_null("Card") as Control
	if not target:
		target = get_node_or_null("VBox") as Control
	if target:
		target.offset_left = -half_w
		target.offset_right = half_w
		target.offset_top = -half_h
		target.offset_bottom = half_h

func setup(floor_num: int, level_num: int) -> void:
	if lbl_title:
		if level_num == 5 and floor_num == 1:
			lbl_title.text = "BROKEN BY THE HOLLOW SENTINEL"
		elif level_num == 5:
			lbl_title.text = "SLAIN BY LORD MALAKAR"
		else:
			lbl_title.text = "FALLEN IN THE ABYSS"
			
	if lbl_floor_info:
		lbl_floor_info.text = "Floor %d — Level %d\nRetrying restarts at Floor %d, Level 1." % [floor_num, level_num, floor_num]
		
	if lbl_shades_saved:
		lbl_shades_saved.text = "PERMANENT SHADES  %d" % SaveManager.shades
	if lbl_run_shades_saved:
		lbl_run_shades_saved.text = "+%d SHADES SECURED THIS RUN" % GameManager.last_death_shades_saved
		
	var revs: int = GameManager.get_available_revives()
	if btn_revive:
		btn_revive.visible = (revs > 0)
		btn_revive.text = "✦ REVIVE HERO (%d Remaining) ✦" % revs
