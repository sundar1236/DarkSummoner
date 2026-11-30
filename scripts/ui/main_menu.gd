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

func _ready() -> void:
	_setup_signals()
	_refresh_state()
	
	visibility_changed.connect(func():
		if visible:
			_refresh_state()
	)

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
	
	# Check if an ongoing run exists
	var has_run: bool = GameManager.is_in_run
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
	if lbl_shades_quick and SaveManager:
		lbl_shades_quick.text = "◆ %d Shades Collected" % SaveManager.shades

func _update_profile_label() -> void:
	if not lbl_player_name or not SaveManager:
		return
	var display_name := SaveManager.player_name.strip_edges()
	if display_name.is_empty():
		display_name = "WANDERER"
	lbl_player_name.text = "%s  •  Lv. %d" % [display_name, maxi(1, SaveManager.player_level)]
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
