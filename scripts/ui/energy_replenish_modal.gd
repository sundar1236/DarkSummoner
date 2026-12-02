class_name EnergyReplenishModal
extends Control

signal energy_purchased(amount: int)
signal closed()

@export var lbl_current_energy: Label
@export var lbl_timer: Label
@export var btn_free: Button
@export var btn_gems: Button
@export var btn_ad: Button
@export var btn_close: Button

const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

var _timer_secs: int = 245
var _t: float = 0.0

func _ready() -> void:
	var backdrop := get_node_or_null("Backdrop") as Control
	if backdrop:
		backdrop.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				if AudioManager: AudioManager.play_sfx("ui_click")
				visible = false
				closed.emit()
		)
	if btn_close:
		btn_close.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			visible = false
			closed.emit()
		)
	if btn_free:
		btn_free.pressed.connect(_on_claim_free)
	if btn_gems:
		btn_gems.pressed.connect(_on_buy_gems)
	if btn_ad:
		btn_ad.pressed.connect(_on_watch_ad)
		
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)
	refresh_modal()
	if SaveManager:
		SaveManager.energy_changed.connect(func(_c, _m): refresh_modal())

func _apply_responsive_layout() -> void:
	var vp := size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(vp)
	var card_w := clampf(vp.x - float(safe.get("left", 14.0)) - float(safe.get("right", 14.0)) - 16.0, 290.0, 500.0)
	var card := get_node_or_null("CenterContainer/Card") as Control
	if card:
		card.custom_minimum_size = Vector2(card_w, 0.0)
	var btn_w := clampf(card_w - 52.0, 220.0, 420.0)
	var compact := vp.y < 820.0
	for btn in [btn_free, btn_gems, btn_ad]:
		if btn:
			btn.custom_minimum_size = Vector2(btn_w, 50.0 if compact else 58.0)
			btn.add_theme_font_size_override("font_size", 18 if compact else 21)
	if btn_close:
		btn_close.custom_minimum_size = Vector2(clampf(btn_w * 0.6, 160.0, 240.0), 46.0 if compact else 52.0)

func open_modal() -> void:
	visible = true
	refresh_modal()
	if AudioManager: AudioManager.play_sfx("ui_click")

func refresh_modal() -> void:
	var cur := SaveManager.energy if SaveManager else 45
	var max_e := SaveManager.max_energy if SaveManager else 50
	if lbl_current_energy:
		lbl_current_energy.text = "Current Energy: %d / %d ⚡" % [cur, max_e]
		
	if btn_free and SaveManager:
		if SaveManager.daily_free_energy_claimed:
			btn_free.text = "CLAIMED TODAY"
			btn_free.disabled = true
		else:
			btn_free.text = "CLAIM +20 FREE ⚡"
			btn_free.disabled = false
	if btn_ad and SaveManager:
		if SaveManager.energy >= SaveManager.max_energy:
			btn_ad.text = "ENERGY FULL"
			btn_ad.disabled = true
		else:
			var rest_gain := mini(15, SaveManager.max_energy - SaveManager.energy)
			btn_ad.text = "SANCTUARY REST (+%d ⚡)" % rest_gain
			btn_ad.disabled = false

func _on_claim_free() -> void:
	if SaveManager and SaveManager.claim_daily_free_energy(20):
		if AudioManager: AudioManager.play_sfx("upgrade")
		refresh_modal()
		energy_purchased.emit(20)

func _on_buy_gems() -> void:
	if SaveManager:
		if SaveManager.spend_gems(50):
			SaveManager.add_energy(30)
			if AudioManager: AudioManager.play_sfx("shop_buy")
			refresh_modal()
			energy_purchased.emit(30)
		else:
			if AudioManager: AudioManager.play_sfx("ui_error")

func _on_watch_ad() -> void:
	if SaveManager and SaveManager.energy < SaveManager.max_energy:
		var rest_gain := mini(15, SaveManager.max_energy - SaveManager.energy)
		SaveManager.add_energy(rest_gain)
		if AudioManager: AudioManager.play_sfx("upgrade")
		refresh_modal()
		energy_purchased.emit(rest_gain)

func _process(delta: float) -> void:
	if not visible: return
	_t += delta
	if _t >= 1.0:
		_t -= 1.0
		if _timer_secs > 0:
			_timer_secs -= 1
		else:
			_timer_secs = 300
			if SaveManager and SaveManager.energy < SaveManager.max_energy:
				SaveManager.add_energy(1)
		if lbl_timer:
			@warning_ignore("integer_division")
			var mins := _timer_secs / 60
			lbl_timer.text = "Next +1 Energy in: %02d:%02d" % [mins, _timer_secs % 60]
