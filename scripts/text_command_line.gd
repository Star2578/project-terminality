extends HBoxContainer
class_name TextCommandLine

signal command_submitted(command: String)
signal history_up
signal history_down

@onready var rich_text_label: RichTextLabel = %RichTextLabel
@onready var line_edit: LineEdit = %LineEdit

var prefix: String = "> "
var locked: bool = false


func _ready():
	rich_text_label.text = prefix
	line_edit.text_submitted.connect(_on_text_submitted)
	line_edit.gui_input.connect(_on_line_edit_gui_input)


func focus_input():
	line_edit.grab_focus()
	line_edit.set_caret_column(line_edit.text.length())


func lock():
	locked = true
	# Show the final command in the label and hide the LineEdit
	rich_text_label.text = prefix + line_edit.text
	line_edit.hide()


func set_input_text(text: String):
	if locked:
		return
	line_edit.text = text
	line_edit.set_caret_column(text.length())


func _on_text_submitted(text: String):
	if locked:
		return
	command_submitted.emit(text)
	line_edit.clear()


func _on_line_edit_gui_input(event: InputEvent):
	if locked:
		return
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_UP:
				history_up.emit()
				get_viewport().set_input_as_handled()
			KEY_DOWN:
				history_down.emit()
				get_viewport().set_input_as_handled()
