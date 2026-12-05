class_name DialoguePresenter
extends CanvasLayer
## Small reusable interaction prompt and dialogue presentation; contains no authored story text.

var _prompt: Label
var _panel: PanelContainer
var _line_label: Label
var _continue_button: Button
var _lines: Array[String] = []
var _line_index := 0

func _ready() -> void:
	add_to_group("interaction_presenters")
	_build_ui()

func show_interaction_prompt(value: String) -> void:
	if _prompt != null:
		_prompt.text = value
		_prompt.visible = not value.is_empty()

func present_dialogue(lines: Array[String]) -> void:
	_lines = lines.duplicate()
	_line_index = 0
	if _lines.is_empty():
		return
	_panel.visible = true
	_show_current_line()

func is_dialogue_open() -> bool:
	return _panel != null and _panel.visible

func advance_dialogue() -> void:
	if not is_dialogue_open():
		return
	_line_index += 1
	if _line_index >= _lines.size():
		_panel.visible = false
		_lines.clear()
		_line_index = 0
		return
	_show_current_line()

func _show_current_line() -> void:
	_line_label.text = _lines[_line_index]
	_continue_button.text = "Continue" if _line_index < _lines.size() - 1 else "Close"

func _build_ui() -> void:
	_prompt = Label.new()
	_prompt.name = "InteractionPrompt"
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.anchor_left = 0.25
	_prompt.anchor_right = 0.75
	_prompt.anchor_top = 0.78
	_prompt.anchor_bottom = 0.84
	_prompt.add_theme_font_size_override("font_size", 22)
	_prompt.visible = false
	add_child(_prompt)
	_panel = PanelContainer.new()
	_panel.name = "DialoguePanel"
	_panel.anchor_left = 0.18
	_panel.anchor_right = 0.82
	_panel.anchor_top = 0.72
	_panel.anchor_bottom = 0.96
	_panel.visible = false
	add_child(_panel)
	var column := VBoxContainer.new()
	_panel.add_child(column)
	_line_label = Label.new()
	_line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_line_label)
	_continue_button = Button.new()
	_continue_button.text = "Continue"
	_continue_button.pressed.connect(advance_dialogue)
	column.add_child(_continue_button)
