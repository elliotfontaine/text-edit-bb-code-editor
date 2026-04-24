@tool
extends VBoxContainer

signal text_changed

enum Tabs { EDIT, PREVIEW }
enum ViewMode { TABS, SPLIT_H, SPLIT_V }
enum TagMenuItems {
	CODE,
	URL,
	DROPCAP,
}

const TAG_OPTIONS: Dictionary = {
	TagMenuItems.URL: {
		&"tag": "url",
		&"options": ["href", "underline", "tooltip"],
		&"placeholders": { "href": "https://example.com", "underline": "always (default), never, hover" },
		&"tooltips": {
			"href": "URL target address.",
			"underline": "URL underlining mode.",
			"tooltip": "URL tooltip.",
		},
	},
	TagMenuItems.DROPCAP: {
		&"tag": "dropcap",
		&"options": ["font", "font_size", "color", "outline_size", "outline_color", "margins"],
		&"placeholders": { "margins": "left,top,right,bottom" },
		&"tooltips": {
			"font": "Font resource path",
			"font_size": "Font size in pixels",
			"color": "Text color, e.g. #ff0000",
			"outline_size": "Outline thickness in pixels",
			"outline_color": "Outline color, e.g. #000000",
			"margins": "Space around the drop cap (left,top,right,bottom)",
		},
	},
}

var expression: bool = false
var monospaced: bool = false
var wrap_lines: bool = true

var _view_mode: ViewMode = ViewMode.TABS
var _active_split_container: SplitContainer = null
var _position_map: PackedInt32Array

## Maps each button to its BBCode tag name.
var _tag_buttons: Dictionary = { }

#@onready var tabs_area: MarginContainer = %MarginContainer
#@onready var split_area: VBoxContainer = %SplitArea
@onready var tab_container: TabContainer = %TabContainer
@onready var v_split_container: VSplitContainer = %VSplitContainer
@onready var h_split_container: HSplitContainer = %HSplitContainer

@onready var text_edit: TextEdit = %TextEdit
@onready var preview_rich_text_label: RichTextLabel = %PreviewRichTextLabel

# Toolbar and buttons
@onready var toolbar: HBoxContainer = %Toolbar
@onready var toolbar_spacer: Control = %ToolbarSpacer
@onready var bold_button: Button = %BoldButton
@onready var italics_button: Button = %ItalicsButton
@onready var underlined_button: Button = %UnderlinedButton
@onready var strikethrough_button: Button = %StrikethroughButton
@onready var align_left_button: Button = %AlignLeftButton
@onready var align_center_button: Button = %AlignCenterButton
@onready var align_right_button: Button = %AlignRightButton
@onready var align_justify_button: Button = %AlignJustifyButton
@onready var more_tools_button: MenuButton = %MoreToolsButton
@onready var view_mode_button: Button = %ViewModeButton


func _ready() -> void:
	if not Engine.is_editor_hint() or EditorInterface.get_edited_scene_root() == self:
		return

	tab_container.tab_changed.connect(_on_tab_container_tab_changed)
	text_edit.text_changed.connect(_on_text_edit_changed)
	text_edit.caret_changed.connect(_on_text_edit_caret_changed)
	preview_rich_text_label.gui_input.connect(_on_preview_rich_text_label_gui_input)
	more_tools_button.get_popup().index_pressed.connect(_on_more_tools_index_pressed)
	view_mode_button.pressed.connect(_on_view_mode_button_pressed)
	_update_view_mode_button()

	_register_tag_button(bold_button, "b", KEY_B, "Bold")
	_register_tag_button(italics_button, "i", KEY_I, "Italics")
	_register_tag_button(underlined_button, "u", KEY_U, "Underlined")
	_register_tag_button(strikethrough_button, "s", KEY_S, "Strikethrough")
	_register_tag_button(align_left_button, "left", KEY_L, "Align Left")
	_register_tag_button(align_center_button, "center", KEY_E, "Center Text")
	_register_tag_button(align_right_button, "right", KEY_R, "Align Right")
	_register_tag_button(align_justify_button, "fill", KEY_J, "Justify Text")

	_register_tag_menu_item([&"_apply_tag", "code"], TagMenuItems.CODE, KEY_NONE, "[code] Format as code")
	_register_tag_menu_item([&"_open_complex_tag_dialog", TagMenuItems.URL], TagMenuItems.URL, KEY_NONE, "[url] Format as hyperlink")
	_register_tag_menu_item([&"_open_complex_tag_dialog", TagMenuItems.DROPCAP], TagMenuItems.DROPCAP, KEY_NONE, "[dropcap] Drop cap letter")

	update_theme()


func get_text() -> String:
	return text_edit.text


func set_text(text: String) -> void:
	text_edit.text = text
	preview_rich_text_label.text = text
	_update_position_map()


func update_theme() -> void:
	var font: Font
	var font_size: int
	if expression:
		font = get_theme_font(&"expression", &"EditorFonts")
		font_size = get_theme_font_size(&"expression_size", &"EditorFonts")
		text_edit.syntax_highlighter = GDScriptSyntaxHighlighter.new()
	elif monospaced:
		font = get_theme_font(&"source", &"EditorFonts")
		font_size = get_theme_font_size(&"source_size", &"EditorFonts")
	else:
		font = get_theme_font(&"font", &"TextEdit")
		font_size = get_theme_font_size(&"font_size", &"TextEdit")
	text_edit.add_theme_font_override(&"font", font)
	text_edit.add_theme_constant_override(&"font_size", font_size)

	text_edit.wrap_mode = (
		TextEdit.LINE_WRAPPING_BOUNDARY
		if wrap_lines
		else TextEdit.LINE_WRAPPING_NONE
	)

	var editor_textedit_normal_stylebox := get_theme_stylebox(&"normal", &"TextEdit")
	preview_rich_text_label.add_theme_stylebox_override(&"normal", editor_textedit_normal_stylebox)

	if _view_mode == ViewMode.TABS:
		var tabs_total_width: float
		var tab_bar := tab_container.get_tab_bar()
		for tab_idx in tab_bar.tab_count:
			tabs_total_width += tab_bar.get_tab_rect(tab_idx).size.x
		toolbar_spacer.custom_minimum_size.x = tabs_total_width
	else:
		toolbar_spacer.custom_minimum_size.x = 0

	# HARDCODED: find a way to build from editor state
	preview_rich_text_label.add_theme_constant_override(&"line_separation", 13)
	text_edit.add_theme_constant_override(&"wrap_offset", 0)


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


## [param callback_data] must be a array with 2 elements: [ callback (StringName), parameters(Array) ]
## See [method _on_more_tools_index_pressed]
func _register_tag_menu_item(callback_data: Array, item_id: TagMenuItems, key: Key = KEY_NONE, label: String = "") -> void:
	var popup := more_tools_button.get_popup()
	var item_idx := popup.item_count
	popup.add_item(label, item_id, key)
	popup.set_item_metadata(item_idx, callback_data)


func _update_position_map() -> void:
	var raw_text := text_edit.text
	var map: PackedInt32Array = []
	var i := 0
	while i < raw_text.length():
		if raw_text[i] == "[":
			var close := raw_text.find("]", i)
			if close != -1:
				i = close + 1
				continue
		map.append(i)
		i += 1
	# Append an extra entry for end-of-text positions.
	map.append(i)
	_position_map = map


## Plain text = text without BBCode tags. Raw text = text with BBCode tags.
## _position_map must be up-to-date for this to work
func _plain_to_raw_index(plain_index: int) -> int:
	if plain_index < 0:
		return 0
	if plain_index >= _position_map.size():
		return _position_map[_position_map.size() - 1]
	return _position_map[plain_index]


## Returns the (line, col) reached after writing `text` starting at (start_line, start_col).
func _text_end_pos(text: String, start_line: int, start_col: int) -> Vector2i:
	var nl := text.rfind("\n")
	if nl == -1:
		return Vector2i(start_line, start_col + text.length())
	return Vector2i(start_line + text.count("\n"), text.length() - nl - 1)


## Converts a TextEdit flat character index into a Vector2i(line, column).
func _flat_to_line_col(text: String, index: int) -> Vector2i:
	var line := 0
	var col := 0
	for i in mini(index, text.length()):
		if text[i] == "\n":
			line += 1
			col = 0
		else:
			col += 1
	return Vector2i(line, col)


## Syncs a RichTextLabel selection to the TextEdit by converting plain positions to raw positions.
func _sync_preview_selection_to_text_edit() -> void:
	var plain_from := preview_rich_text_label.get_selection_from()
	var plain_to := preview_rich_text_label.get_selection_to()
	if plain_from < 0 or plain_to < 0:
		return

	var raw_text := text_edit.text
	var raw_from := _plain_to_raw_index(plain_from)
	var raw_to := _plain_to_raw_index(plain_to) + 1

	var from_pos := _flat_to_line_col(raw_text, raw_from)
	var to_pos := _flat_to_line_col(raw_text, raw_to)

	text_edit.select(from_pos.x, from_pos.y, to_pos.x, to_pos.y)


## Returns selection bounds as a dictionary.
func _get_text_edit_selection() -> Dictionary:
	return {
		&"text": text_edit.get_selected_text(),
		&"from_line": text_edit.get_selection_from_line(),
		&"from_col": text_edit.get_selection_from_column(),
		&"to_line": text_edit.get_selection_to_line(),
		&"to_col": text_edit.get_selection_to_column(),
	}


func _get_preview_selection() -> Dictionary:
	return {
		&"text": preview_rich_text_label.get_selected_text(),
		&"from_idx": preview_rich_text_label.get_selection_from(),
		&"to_idx": preview_rich_text_label.get_selection_to(),
	}


func _has_selection_text_edit() -> bool:
	return (
		text_edit.get_selection_from_line() != text_edit.get_selection_to_line()
		or text_edit.get_selection_from_column() != text_edit.get_selection_to_column()
	)


func _has_selection_preview() -> bool:
	return preview_rich_text_label.get_selection_from() != preview_rich_text_label.get_selection_to()


func are_selections_equal() -> bool:
	var plain_from := preview_rich_text_label.get_selection_from()
	var plain_to := preview_rich_text_label.get_selection_to()
	if -1 in [plain_from, plain_to]:
		return not _has_selection_text_edit()
	var raw_text := text_edit.text
	var from_pos := _flat_to_line_col(raw_text, _plain_to_raw_index(plain_from))
	var to_pos := _flat_to_line_col(raw_text, _plain_to_raw_index(plain_to) + 1)
	return (
		text_edit.get_selection_from_line() == from_pos.x
		and text_edit.get_selection_from_column() == from_pos.y
		and text_edit.get_selection_to_line() == to_pos.x
		and text_edit.get_selection_to_column() == to_pos.y
	)


## Replaces the current selection with new text as a single undo operation.
func _replace_selection(new_text: String) -> void:
	text_edit.begin_complex_operation()
	text_edit.delete_selection()
	text_edit.insert_text_at_caret(new_text)
	text_edit.end_complex_operation()


func _apply_tag(tag: String) -> void:
	var open_tag := "[%s]" % tag
	var close_tag := "[/%s]" % tag

	if _view_mode != ViewMode.TABS or tab_container.current_tab == Tabs.EDIT:
		if _has_surrounding_tags(open_tag, close_tag):
			_remove_tags(open_tag, close_tag)
		else:
			_insert_tags(open_tag, close_tag)
		text_edit.grab_focus()
	else:
		if preview_rich_text_label.get_selection_from() != -1:
			_sync_preview_selection_to_text_edit()
			if _has_surrounding_tags(open_tag, close_tag):
				_remove_tags(open_tag, close_tag)
			else:
				_insert_tags(open_tag, close_tag)


func _insert_tags(open_tag: String, close_tag: String) -> void:
	if text_edit.has_selection():
		var sel := _get_text_edit_selection()
		_replace_selection(open_tag + sel.text + close_tag)
		text_edit.select(
			sel.from_line,
			sel.from_col + open_tag.length(),
			sel.to_line,
			sel.to_col + (open_tag.length() if sel.from_line == sel.to_line else 0),
		)
	else:
		var caret_line := text_edit.get_caret_line()
		var caret_col := text_edit.get_caret_column()
		text_edit.insert_text_at_caret(open_tag + close_tag)
		text_edit.set_caret_line(caret_line)
		text_edit.set_caret_column(caret_col + open_tag.length())


func _remove_tags(open_tag: String, close_tag: String) -> void:
	var sel := _get_text_edit_selection()
	var selected: String = sel.text

	# If selection includes the tags, strip them from the content.
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		var inner := selected.substr(
			open_tag.length(),
			selected.length() - open_tag.length() - close_tag.length(),
		)
		_replace_selection(inner)
		var end := _text_end_pos(inner, sel.from_line, sel.from_col)
		text_edit.select(sel.from_line, sel.from_col, end.x, end.y)
		return

	# Tags are outside the selection: expand, delete, reinsert inner text.
	var expanded_from_col: int = sel.from_col - open_tag.length()
	text_edit.select(
		sel.from_line,
		expanded_from_col,
		sel.to_line,
		sel.to_col + close_tag.length(),
	)
	_replace_selection(selected)
	var end := _text_end_pos(selected, sel.from_line, expanded_from_col)
	text_edit.select(sel.from_line, expanded_from_col, end.x, end.y)


func _has_surrounding_tags(open_tag: String, close_tag: String) -> bool:
	var selected := text_edit.get_selected_text()
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		return true
	var sel := _get_text_edit_selection()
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


func _open_complex_tag_dialog(item_id: int) -> void:
	var config: Dictionary = TAG_OPTIONS[item_id]
	var tag: String = config[&"tag"]
	var options: Array = config[&"options"]
	var placeholders: Dictionary = config.get(&"placeholders", { })
	var tooltips: Dictionary = config.get(&"tooltips", { })

	var dialog := ConfirmationDialog.new()
	dialog.title = "Insert [%s] Tag" % tag

	var grid := GridContainer.new()
	grid.columns = 2
	dialog.add_child(grid)

	var line_edits: Dictionary = { }
	for option in options:
		var label := Label.new()
		label.text = option
		label.tooltip_text = tooltips.get(option, "")
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var line_edit := LineEdit.new()
		line_edit.placeholder_text = placeholders.get(option, "")
		line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(label)
		grid.add_child(line_edit)
		line_edits[option] = line_edit

	add_child(dialog)
	dialog.confirmed.connect(
		func() -> void:
			_apply_complex_tag(tag, options, line_edits)
			dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()


func _apply_complex_tag(tag: String, options: Array, line_edits: Dictionary) -> void:
	var attrs := ""
	for option in options:
		var value: String = line_edits[option].text.strip_edges()
		if not value.is_empty():
			attrs += " %s=%s" % [option, value]
	var open_tag := "[%s%s]" % [tag, attrs]
	var close_tag := "[/%s]" % tag
	_insert_tags(open_tag, close_tag)


func _set_view_mode(mode: ViewMode) -> void:
	if _view_mode == mode:
		return

	_view_mode = mode

	if mode == ViewMode.TABS:
		text_edit.reparent(tab_container, false)
		preview_rich_text_label.reparent(tab_container, false)
		tab_container.set_tab_title(0, "Write")
		tab_container.set_tab_title(1, "Preview")
		_active_split_container = null
		tab_container.current_tab = Tabs.EDIT
		v_split_container.hide()
		h_split_container.hide()
		tab_container.show()
	else:
		_active_split_container = (
			v_split_container if mode == ViewMode.SPLIT_V else h_split_container
		)

		for text_view in [text_edit, preview_rich_text_label]:
			text_view.reparent(_active_split_container, false)
			text_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
			text_view.show()
		preview_rich_text_label.text = text_edit.text

		for container in [v_split_container, h_split_container, tab_container]:
			container.hide()
		_active_split_container.show()

	_update_view_mode_button()
	update_theme()


func _update_view_mode_button() -> void:
	var icon_name: StringName
	match _view_mode:
		ViewMode.TABS:
			icon_name = &"Panels1"
		ViewMode.SPLIT_H:
			icon_name = &"Panels2Alt"
		ViewMode.SPLIT_V:
			icon_name = &"Panels2"
	view_mode_button.icon = get_theme_icon(icon_name, &"EditorIcons")


func _on_text_edit_changed() -> void:
	text_changed.emit()
	preview_rich_text_label.text = text_edit.text
	_update_position_map()


func _on_view_mode_button_pressed() -> void:
	match _view_mode:
		ViewMode.TABS:
			_set_view_mode(ViewMode.SPLIT_H)
		ViewMode.SPLIT_H:
			_set_view_mode(ViewMode.SPLIT_V)
		ViewMode.SPLIT_V:
			_set_view_mode(ViewMode.TABS)


func _on_tag_button_pressed(button: Button) -> void:
	var tag: String = _tag_buttons[button]
	_apply_tag(tag)


func _on_more_tools_index_pressed(index: int) -> void:
	var callback_data: Array = more_tools_button.get_popup().get_item_metadata(index)
	call(callback_data[0], callback_data[1])


func _on_tab_container_tab_changed(tab: int) -> void:
	if _view_mode != ViewMode.TABS:
		return
	match tab:
		Tabs.PREVIEW:
			preview_rich_text_label.text = text_edit.text
		Tabs.EDIT:
			_sync_preview_selection_to_text_edit()


func _on_text_edit_caret_changed() -> void:
	if not are_selections_equal():
		# deselect 'cause RTL doesn't allow selection via code
		preview_rich_text_label.deselect()


func _on_preview_rich_text_label_gui_input(event: InputEvent) -> void:
	if _view_mode == ViewMode.TABS:
		return
	elif _has_selection_preview():
		_sync_preview_selection_to_text_edit()
