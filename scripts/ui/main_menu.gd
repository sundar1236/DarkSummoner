class_name MainMenu
extends Control

# Main Menu controller for Abyssal Altar.
# Cohesive dark-fantasy UI presentation with tower background, logo treatment,
# Continue button for active runs, character selection, sanctuary, settings, and version info.

signal play_pressed()
signal continue_pressed()
signal characters_pressed()
signal sanctuary_pressed()
signal prologue_pressed()
signal settings_pressed()

@export var logo_rect: TextureRect
@export var btn_continue: Button
@export var btn_play: Button
@export var btn_characters: Button
@export var btn_sanctuary: Button
@export var btn_prologue: Button
@export var btn_settings: Button
@export var btn_quit: Button
@export var lbl_shades_quick: Label
@export var lbl_player_name: Label
@export var lbl_version: Label
@export var hero_pedestal: HeroPedestalView = null
@export var lbl_active_hero: Label = null
var _quit_confirmation: ConfirmationDialog = null
var _layout_scale: float = 1.0
const SafeAreaHelperClass = preload("res://scripts/ui/safe_area_helper.gd")

func _ready() -> void:
	_setup_signals()
	_refresh_state()
	_apply_responsive_layout()
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	if not get_tree().root.size_changed.is_connected(_apply_responsive_layout):
		get_tree().root.size_changed.connect(_apply_responsive_layout)
	
	visibility_changed.connect(func():
		if visible:
			_refresh_state()
	)

func _apply_responsive_layout() -> void:
	var viewport_size := size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var safe: Dictionary = SafeAreaHelperClass.get_safe_margins(viewport_size)
	var top_inset := float(safe.get("top", 24.0))
	var bottom_inset := float(safe.get("bottom", 16.0))
	var left_inset := float(safe.get("left", 12.0))
	var right_inset := float(safe.get("right", 12.0))
	_layout_scale = clampf(minf(viewport_size.x / 720.0, viewport_size.y / 1280.0), 0.72, 1.0)
	var layout := get_node_or_null("MainLayout") as VBoxContainer
	if layout:
		var max_layout_w := minf(viewport_size.x - left_inset - right_inset - 12.0, 760.0)
		var side_x := (viewport_size.x - max_layout_w) * 0.5
		layout.offset_left = side_x
		layout.offset_right = -side_x
		layout.offset_top = maxf(16.0, top_inset)
		layout.offset_bottom = -maxf(12.0, bottom_inset)
		layout.add_theme_constant_override("separation", roundi(12.0 * _layout_scale))
	var sparks := get_node_or_null("Sparks") as CPUParticles2D
	if sparks:
		sparks.position = Vector2(viewport_size.x * 0.5, viewport_size.y - 20.0)
		sparks.emission_rect_extents = Vector2(viewport_size.x * 0.48, 10.0)
	if logo_rect:
		logo_rect.custom_minimum_size.y = clampf(viewport_size.y * 0.145, 112.0, 180.0)
	if hero_pedestal:
		hero_pedestal.custom_minimum_size = Vector2(minf(240.0, viewport_size.x * 0.52), clampf(viewport_size.y * 0.15, 112.0, 180.0))
	for button in [btn_continue, btn_play]:
		if button:
			button.custom_minimum_size.y = 60.0 * _layout_scale
			button.add_theme_font_size_override("font_size", roundi((24.0 if button == btn_continue else 26.0) * _layout_scale))
	for button in [btn_characters, btn_sanctuary]:
		if button:
			button.custom_minimum_size.y = 54.0 * _layout_scale
			button.add_theme_font_size_override("font_size", roundi(19.0 * _layout_scale))
	for button in [btn_prologue, btn_settings]:
		if button:
			button.custom_minimum_size.y = 48.0 * _layout_scale
			button.add_theme_font_size_override("font_size", roundi(17.0 * _layout_scale))
	if btn_quit:
		btn_quit.custom_minimum_size.y = 44.0 * _layout_scale
		btn_quit.add_theme_font_size_override("font_size", roundi(16.0 * _layout_scale))
	if lbl_active_hero:
		lbl_active_hero.add_theme_font_size_override("font_size", roundi(20.0 * _layout_scale))
	if lbl_player_name:
		lbl_player_name.add_theme_font_size_override("font_size", roundi(18.0 * _layout_scale))
	if lbl_shades_quick:
		lbl_shades_quick.add_theme_font_size_override("font_size", roundi(19.0 * _layout_scale))
	for row in [get_node_or_null("MainLayout/ButtonsVBox/QuickNavRow1"), get_node_or_null("MainLayout/ButtonsVBox/QuickNavRow2")]:
		if row is HBoxContainer:
			row.add_theme_constant_override("separation", 8 if viewport_size.x < 420.0 else 12)

func _setup_signals() -> void:
	if btn_continue:
		btn_continue.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			continue_pressed.emit()
		)
	if btn_play:
		btn_play.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			play_pressed.emit()
		)
	if btn_characters:
		btn_characters.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			characters_pressed.emit()
		)
	if btn_sanctuary:
		btn_sanctuary.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			sanctuary_pressed.emit()
		)
	if btn_prologue:
		btn_prologue.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			prologue_pressed.emit()
		)
	if btn_settings:
		btn_settings.pressed.connect(func():
			if AudioManager: AudioManager.play_sfx("ui_click")
			settings_pressed.emit()
		)
	if btn_quit:
		btn_quit.pressed.connect(_on_quit_pressed)
		
	if SaveManager:
		SaveManager.shades_changed.connect(func(_s: int):
			_update_shades_label()
		)
		SaveManager.profile_changed.connect(_update_profile_label)

func _refresh_state() -> void:
	if AudioManager:
		AudioManager.play_ambience(true)
		AudioManager.play_music("horror_menu")
		
	_update_shades_label()
	_update_profile_label()
	_apply_responsive_layout()
	
	# Check if an ongoing run exists
	var has_run: bool = GameManager.is_in_run if GameManager else false
	if btn_continue:
		btn_continue.visible = has_run
		if has_run:
			btn_continue.text = "RESUME RUN (FLOOR %d - L%d)" % [GameManager.floor_number, GameManager.level_number]
			
	# Update play button text
	if btn_play:
		btn_play.text = "NEW DESCENT" if has_run else "ENTER THE TOWER"
		
	if lbl_version:
		lbl_version.text = "Abyssal Altar v1.2.0 • Godot 4.3 Mobile"
		
	_update_active_hero_display()

func _update_active_hero_display() -> void:
	# The saved selection is authoritative across app restarts. GameManager can
	# still hold a default runtime character before the next descent begins.
	var char_id := "kael_varyn"
	if SaveManager and not SaveManager.active_character_id.is_empty():
		char_id = SaveManager.active_character_id
	elif GameManager and GameManager.current_character:
		char_id = GameManager.current_character.id
	if not CharacterDatabase.has_character(char_id):
		char_id = "kael_varyn"
	var character: CharacterData = CharacterDatabase.get_character(char_id)
	if hero_pedestal:
		hero_pedestal.character_id = character.id
		hero_pedestal.set_character(character.id)
	if lbl_active_hero:
		lbl_active_hero.text = "✦ %s ✦" % character.name.to_upper()

func _update_shades_label() -> void:
	if lbl_shades_quick:
		var shades := SaveManager.shades if SaveManager else 0
		lbl_shades_quick.text = "◆ %d Shades" % shades

func _update_profile_label() -> void:
	if not lbl_player_name:
		return
	var display_name := SaveManager.player_name.strip_edges() if SaveManager else ""
	if display_name.is_empty():
		display_name = "WANDERER"
	var level := maxi(1, SaveManager.player_level) if SaveManager else 1
	lbl_player_name.text = "%s  •  Lv. %d" % [display_name, level]
	_update_active_hero_display()

func _on_quit_pressed() -> void:
	if not is_instance_valid(_quit_confirmation):
		_quit_confirmation = ConfirmationDialog.new()
		_quit_confirmation.name = "QuitConfirmation"
		_quit_confirmation.title = "Leave the Tower?"
		_quit_confirmation.dialog_text = "Are you sure you want to quit DarkSummoner?"
		_quit_confirmation.ok_button_text = "QUIT GAME"
		_quit_confirmation.cancel_button_text = "STAY"
		_quit_confirmation.confirmed.connect(func():
			get_tree().quit()
		)
		add_child(_quit_confirmation)
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	_quit_confirmation.popup_centered(Vector2i(440, 190))
