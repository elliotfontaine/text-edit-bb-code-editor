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
	_register_tag_button(bold_button, "b", KEY_B, "Bold")
	_register_tag_button(italics_button, "i", KEY_I, "Italics")
	_register_tag_button(underlined_button, "u", KEY_U, "Underlined")
	_register_tag_button(strikethrough_button, "s", KEY_S, "Strikethrough")


func _register_tag_button(button: Button, tag: String, key: Key = KEY_NONE, tooltip: String = "") -> void:
	_tag_buttons[button] = tag
	button.pressed.connect(_on_tag_button_pressed.bind(button))
	button.tooltip_text = tooltip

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


## Returns selection bounds as a dictionary.
func _get_selection() -> Dictionary:
	return {
		&"text": text_edit.get_selected_text(),
		&"from_line": text_edit.get_selection_from_line(),
		&"from_col": text_edit.get_selection_from_column(),
		&"to_line": text_edit.get_selection_to_line(),
		&"to_col": text_edit.get_selection_to_column(),
	}


## Replaces the current selection with new text as a single undo operation.
func _replace_selection(new_text: String) -> void:
	text_edit.begin_complex_operation()
	text_edit.delete_selection()
	text_edit.insert_text_at_caret(new_text)
	text_edit.end_complex_operation()


func _insert_tags(open_tag: String, close_tag: String) -> void:
	if text_edit.has_selection():
		var sel := _get_selection()
		_replace_selection(open_tag + sel.text + close_tag)
		text_edit.select(
			sel.from_line, sel.from_col + open_tag.length(),
			sel.to_line, sel.to_col + open_tag.length()
		)
	else:
		var caret_line := text_edit.get_caret_line()
		var caret_col := text_edit.get_caret_column()
		text_edit.insert_text_at_caret(open_tag + close_tag)
		text_edit.set_caret_line(caret_line)
		text_edit.set_caret_column(caret_col + open_tag.length())


func _remove_tags(open_tag: String, close_tag: String) -> void:
	var sel := _get_selection()
	var selected: String = sel.text

	# If selection includes the tags, strip them from the content.
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		var inner := selected.substr(open_tag.length(),
				selected.length() - open_tag.length() - close_tag.length())
		_replace_selection(inner)
		text_edit.select(sel.from_line, sel.from_col,
				sel.from_line, sel.from_col + inner.length())
		return

	# Tags are outside the selection: expand, delete, reinsert inner text.
	var expanded_from_col: int = sel.from_col - open_tag.length()
	text_edit.select(sel.from_line, expanded_from_col,
			sel.to_line, sel.to_col + close_tag.length())
	_replace_selection(selected)
	text_edit.select(sel.from_line, expanded_from_col,
			sel.to_line, expanded_from_col + selected.length())


func _has_surrounding_tags(open_tag: String, close_tag: String) -> bool:
	var selected := text_edit.get_selected_text()
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		return true
	var sel := _get_selection()
	return _surrounding_tags_match(sel, open_tag, close_tag)


func _surrounding_tags_match(selection: Dictionary, open_tag: String, close_tag: String) -> bool:
	var line_before = text_edit.get_line(selection.from_line)
	if selection.from_col < open_tag.length():
		return false
	var before := line_before.substr(selection.from_col - open_tag.length(), open_tag.length())

	var line_after := text_edit.get_line(selection.to_line)
	if selection.to_col + close_tag.length() > line_after.length():
		return false
	var after := line_after.substr(selection.to_col, close_tag.length())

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
