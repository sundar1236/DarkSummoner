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

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var half_w := clampf((vp.x - float(safe.get("left", 14.0)) - float(safe.get("right", 14.0)) - 24.0) * 0.5, 140.0, 260.0)
	var vbox := get_node_or_null("VBox") as Control
	if vbox:
		vbox.offset_left = -half_w
		vbox.offset_right = half_w

func setup(floor_num: int, level_num: int) -> void:
	if lbl_title:
		if level_num == 5:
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
