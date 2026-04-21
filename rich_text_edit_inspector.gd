extends AcceptDialog

enum Tabs { EDIT, PREVIEW }

@onready var edit: VBoxContainer = %Edit
@onready var preview: VBoxContainer = %Preview
@onready var text_edit: TextEdit = %TextEdit
@onready var preview_rich_text_label: RichTextLabel = %PreviewRichTextLabel

# Toolbar and buttons
@onready var toolbar: HBoxContainer = %Toolbar
@onready var bold_button: Button = %BoldButton
@onready var italics_button: Button = %ItalicsButton
@onready var underlined_button: Button = %UnderlinedButton
@onready var strikethrough_button: Button = %StrikethroughButton


## Maps each button to its BBCode tag name.
var _tag_buttons: Dictionary = {}


func _ready() -> void:
	_register_tag_button(bold_button, "b", KEY_B)
	_register_tag_button(italics_button, "i", KEY_I)
	_register_tag_button(underlined_button, "u", KEY_U)
	_register_tag_button(strikethrough_button, "s", KEY_S)


func _register_tag_button(button: Button, tag: String, key: Key = KEY_NONE) -> void:
	_tag_buttons[button] = tag
	button.pressed.connect(_on_tag_button_pressed.bind(button))

	if key != KEY_NONE:
		var shortcut := Shortcut.new()

		var ctrl_event := InputEventKey.new()
		ctrl_event.keycode = key
		ctrl_event.ctrl_pressed = true

		var meta_event := InputEventKey.new()
		meta_event.keycode = key
		meta_event.meta_pressed = true

		shortcut.events = [ctrl_event, meta_event]
		button.shortcut = shortcut
		button.shortcut_context = self


func _insert_tags(open_tag: String, close_tag: String) -> void:
	var from_line := text_edit.get_selection_from_line()
	var from_col := text_edit.get_selection_from_column()
	var to_line := text_edit.get_selection_to_line()
	var to_col := text_edit.get_selection_to_column()

	if text_edit.has_selection():
		var selected := text_edit.get_selected_text()
		var wrapped := open_tag + selected + close_tag
		text_edit.begin_complex_operation()
		text_edit.delete_selection()
		text_edit.insert_text_at_caret(wrapped)
		text_edit.end_complex_operation()
		# Re-select just the inner text (without tags).
		text_edit.select(
			from_line, from_col + open_tag.length(),
			to_line, to_col + open_tag.length()
		)
	else:
		var caret_line := text_edit.get_caret_line()
		var caret_col := text_edit.get_caret_column()
		text_edit.insert_text_at_caret(open_tag + close_tag)
		text_edit.set_caret_line(caret_line)
		text_edit.set_caret_column(caret_col + open_tag.length())


func _remove_tags(open_tag: String, close_tag: String) -> void:
	var selected := text_edit.get_selected_text()
	var from_line := text_edit.get_selection_from_line()
	var from_col := text_edit.get_selection_from_column()
	var to_line := text_edit.get_selection_to_line()
	var to_col := text_edit.get_selection_to_column()

	# If selection includes the tags, strip them from the content.
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		var inner := selected.substr(open_tag.length(),
				selected.length() - open_tag.length() - close_tag.length())
		text_edit.begin_complex_operation()
		text_edit.delete_selection()
		text_edit.insert_text_at_caret(inner)
		text_edit.end_complex_operation()
		text_edit.select(from_line, from_col,
				from_line, from_col + inner.length())
		return

	# Tags are outside the selection: expand, delete, reinsert inner text.
	var expanded_from_col := from_col - open_tag.length()
	var expanded_to_col := to_col + close_tag.length()
	text_edit.select(from_line, expanded_from_col, to_line, expanded_to_col)
	text_edit.begin_complex_operation()
	text_edit.delete_selection()
	text_edit.insert_text_at_caret(selected)
	text_edit.end_complex_operation()
	text_edit.select(from_line, expanded_from_col,
			to_line, expanded_from_col + selected.length())


func _has_surrounding_tags(open_tag: String, close_tag: String) -> bool:
	#if not text_edit.has_selection():
		#return false

	var selected := text_edit.get_selected_text()

	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		return true

	# Tags are just outside the selection.
	return _surrounding_tags_match(
			text_edit.get_selection_from_line(),
			text_edit.get_selection_from_column(),
			text_edit.get_selection_to_line(),
			text_edit.get_selection_to_column(),
			open_tag, close_tag)


func _surrounding_tags_match(from_line: int, from_col: int,
		to_line: int, to_col: int,
		open_tag: String, close_tag: String) -> bool:
	var line_before := text_edit.get_line(from_line)
	if from_col < open_tag.length():
		return false
	var before := line_before.substr(from_col - open_tag.length(), open_tag.length())

	var line_after := text_edit.get_line(to_line)
	if to_col + close_tag.length() > line_after.length():
		return false
	var after := line_after.substr(to_col, close_tag.length())

	return before == open_tag and after == close_tag


func _on_tag_button_pressed(button: Button) -> void:
	var tag: String = _tag_buttons[button]
	var open_tag := "[%s]" % tag
	var close_tag := "[/%s]" % tag

	if _has_surrounding_tags(open_tag, close_tag):
		_remove_tags(open_tag, close_tag)
	else:
		_insert_tags(open_tag, close_tag)

	text_edit.grab_focus()


func _on_tab_container_tab_changed(tab: int) -> void:
	if tab == Tabs.PREVIEW:
		preview_rich_text_label.text = text_edit.text
