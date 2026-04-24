@tool
extends VBoxContainer

signal text_changed

enum Tabs { EDIT, PREVIEW }
enum ViewMode { TABS, SPLIT_H, SPLIT_V }
enum TagItems {
	BOLD,
	ITALICS,
	UNDERLINED,
	STRIKETHROUGH,
	CHARACTER,
	PARAGRAPH,
	LINE_BREAK,
	H_RULE,
	CENTER,
	LEFT,
	RIGHT,
	FILL,
	INDENT,
	URL,
	HINT,
	IMAGE,
	FONT,
	FONT_SIZE,
	DROPCAP,
	OPENTYPE,
	LANG,
	COLOR,
	BGCOLOR,
	FGCOLOR,
	OUTLINE_SIZE,
	OUTLINE_COLOR,
	TABLE,
	CELL,
	UNORDERED_LIST,
	ORDERED_LIST,
	L_BRACKET,
	R_BRACKET,
	CODE,
	UNICODE_LRM,
	UNICODE_RLM,
	UNICODE_LRE,
	UNICODE_RLE,
	UNICODE_LRO,
	UNICODE_RLO,
	UNICODE_PDF,
	UNICODE_ALM,
	UNICODE_LRI,
	UNICODE_RLI,
	UNICODE_FSI,
	UNICODE_PDI,
	UNICODE_ZWJ,
	UNICODE_ZWNJ,
	UNICODE_WJ,
	UNICODE_SHY,
	CUSTOM_FX,
}

## AVAILABLE KEYS IN SUBDICTIONARIES:
## &"tag":
## &"name":
## &"default_shortcut":
## &"cmd_or_ctrl_autoremap":
## &"icon":
## &"editor_icon_name":
## &"options":
## &"option_placeholders":
## &"option_tooltips":
const TAG_DATA: Dictionary[TagItems, Dictionary] = {
	TagItems.BOLD: {
		&"tag": "b",
		&"name": "Bold",
		&"default_shortcut": KEY_B,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://dgtfdktp8socl"),
	},
	TagItems.ITALICS: {
		&"tag": "i",
		&"name": "Italics",
		&"default_shortcut": KEY_I,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://3figal6dtsj5"),
	},
	TagItems.UNDERLINED: {
		&"tag": "u",
		&"name": "Underlined",
		&"default_shortcut": KEY_U,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://bkrywktvttj7f"),
	},
	TagItems.STRIKETHROUGH: {
		&"tag": "s",
		&"name": "Strikethrough",
		&"default_shortcut": KEY_K,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://duojclf1opxv6"),
	},
	TagItems.LEFT: {
		&"tag": "left",
		&"name": "Align Left",
		&"default_shortcut": KEY_L,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://d1egsd2fescea"),
	},
	TagItems.CENTER: {
		&"tag": "center",
		&"name": "Center Text",
		&"default_shortcut": KEY_E,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://bbyfi0vq1rth2"),
	},
	TagItems.RIGHT: {
		&"tag": "right",
		&"name": "Align Right",
		&"default_shortcut": KEY_R,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://cf87dob26g2xf"),
	},
	TagItems.FILL: {
		&"tag": "fill",
		&"name": "Justify Text",
		&"default_shortcut": KEY_J,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://c0s3550umn35h"),
	},
	TagItems.FONT: {
		&"tag": "font",
		&"name": "Custom Font",
		&"editor_icon_name": &"FontItem",
		&"options": [
			"name", "size", "glyph_spacing", "space_spacing",
			"top_spacing", "bottom_spacing", "embolden", "face_index",
			"slant", "opentype_variation", "opentype_features"
		],
		&"required_options": ["name"], # name is the font resource path
		&"allowed_single_options": ["name"],
	},
	TagItems.FONT_SIZE: {
		&"tag": "font_size",
		&"name": "Font Size",
		&"editor_icon_name": &"FontSize",
		&"options": ["size"],
		&"required_options": ["size"],
		&"allowed_single_options": ["size"],
		&"option_placeholders": { "size": "16"},
	},
	TagItems.COLOR: {
		&"tag": "color",
		&"name": "Text Color",
		&"editor_icon_name": &"PackedColorArray",
		&"options": ["color"],
		&"required_options": ["color"],
		&"allowed_single_options": ["color"],
		&"option_placeholders": { "color": "RED or #ff0000"},
	},
	TagItems.IMAGE: {
		&"tag": "img",
		&"name": "Image",
		&"editor_icon_name": &"Image",
		&"options": ["color", "height", "width", "region", "pad", "tooltip", "align", "alt"],
		&"allowed_single_options": ["width", "align"],
		&"option_placeholders": { "pad": "false (default), true"},
		&"option_tooltips": {
			"color": "Color tint of the image (modulation).",
			"height": "Target height of the image in pixels.",
			"width": "Target width of the image in pixels.",
			"region": "Region rect of the image. This can be used to display a single image from a spritesheet.",
			"pad": "If set to true, and the image is smaller than the size specified by width and height, the image padding is added to match the size instead of upscaling.",
			"tooltip": "Image tooltip.",
			"align": "Image alignment to the surrounding text.",
			"alt": "Image description for assistive apps (screen reader).",
		},
	},
	TagItems.URL: {
		&"tag": "url",
		&"name": "URL Link",
		&"editor_icon_name": &"Instance",
		&"options": ["href", "underline", "tooltip"],
		&"allowed_single_options": ["href"],
		&"option_placeholders": { "href": "https://example.com", "underline": "always (default), never, hover" },
		&"option_tooltips": {
			"href": "URL target address.",
			"underline": "URL underlining mode.",
			"tooltip": "URL tooltip.",
		},
	},
	TagItems.CODE: {
		&"tag": "code",
		&"name": "Code",
	},
	TagItems.DROPCAP: {
		&"tag": "dropcap",
		&"name": "Dropcap",
		&"options": ["font", "font_size", "color", "outline_size", "outline_color", "margins"],
		&"option_placeholders": { "margins": "left,top,right,bottom" },
		&"option_tooltips": {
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
var _tag_buttons: Dictionary[Button, TagItems] = { }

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

	_add_toolbar_button(TagItems.BOLD)
	_add_toolbar_button(TagItems.ITALICS)
	_add_toolbar_button(TagItems.UNDERLINED)
	_add_toolbar_button(TagItems.STRIKETHROUGH)
	_add_toolbar_button(TagItems.COLOR)
	_add_toolbar_button(TagItems.FONT)
	_add_toolbar_button(TagItems.FONT_SIZE)
	_add_toolbar_vsep()
	
	_add_toolbar_button(TagItems.IMAGE)
	_add_toolbar_button(TagItems.URL)
	_add_toolbar_vsep()
	
	_add_toolbar_button(TagItems.LEFT)
	_add_toolbar_button(TagItems.CENTER)
	_add_toolbar_button(TagItems.RIGHT)
	_add_toolbar_button(TagItems.FILL)
	_add_toolbar_vsep()

	_add_more_tools_menu_item(TagItems.CODE)
	_add_more_tools_menu_item(TagItems.DROPCAP)

	toolbar.move_child(more_tools_button, toolbar.get_child_count() - 1)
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


func _add_toolbar_button(item: TagItems, button: Button = null) -> void:
	var tag_data = TAG_DATA.get(item)
	if not tag_data:
		return
	
	if not button:
		button = Button.new()
		toolbar.add_child(button)
	
	button.tooltip_text = tag_data.get(&"name", "") + str(" [", tag_data[&"tag"], "]")
	button.icon = tag_data.get(&"icon")
	if not button.icon:
		button.icon = get_theme_icon(
			tag_data.get(&"editor_icon_name", &""), &"EditorIcons"
		)
	if not button.icon:
		button.text = tag_data.get(&"name", "?")
	var key: Key = tag_data.get(&"default_shortcut", KEY_NONE)
	if key:
		var shortcut := Shortcut.new()
		var key_event := InputEventKey.new()
		key_event.keycode = key
		key_event.command_or_control_autoremap = tag_data.get(
			&"cmd_or_ctrl_autoremap", false
		)
		shortcut.events.append(key_event)
		button.shortcut = shortcut
		button.shortcut_context = self
	
	_tag_buttons[button] = item
	
	if tag_data.get(&"options"):
		button.pressed.connect(_open_complex_tag_dialog.bind(item))
	else:
		button.pressed.connect(_apply_tag.bind(item))


## [param callback_data] must be a array with 2 elements: [ callback (StringName), parameters(Array) ]
## See [method _on_more_tools_index_pressed]
func _add_more_tools_menu_item(tag_item: TagItems) -> void:
	var popup := more_tools_button.get_popup()
	var tag_data := TAG_DATA[tag_item]
	var menu_item_idx := popup.item_count
	
	popup.add_item(tag_data.get(&"name") + str(" [", tag_data[&"tag"], "]"), tag_item)
	
	var callback: Callable = (
		_open_complex_tag_dialog.bind(tag_item)
		if tag_data.get(&"options")
		else _apply_tag.bind(tag_item)
	)
	var icon = tag_data.get(&"icon")
	if not icon and tag_data.has(&"editor_icon_name"):
		icon = get_theme_icon(tag_data.get(&"editor_icon_name"), &"EditorIcons")
	
	popup.set_item_metadata(menu_item_idx, callback)
	if icon:
		popup.set_item_icon(menu_item_idx, icon)


func _add_toolbar_vsep():
	toolbar.add_child(VSeparator.new())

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


func _apply_tag(item: TagItems) -> void:
	var tag: String = TAG_DATA[item].get(&"tag")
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


func _open_complex_tag_dialog(item: TagItems) -> void:
	var tag_data: Dictionary = TAG_DATA[item]
	var tag: String = tag_data[&"tag"]
	var tag_name: String = tag_data[&"name"]
	var options: Array = tag_data[&"options"]
	var placeholders: Dictionary = tag_data.get(&"option_placeholders", { })
	var tooltips: Dictionary = tag_data.get(&"option_tooltips", { })

	var dialog := ConfirmationDialog.new()
	dialog.title = "Insert %s Tag" % (tag_name if tag_name else str("[", tag, "]"))

	var grid := GridContainer.new()
	grid.columns = 2
	dialog.add_child(grid)

	var line_edits: Dictionary[String, LineEdit] = { }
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
			_apply_complex_tag(item, line_edits)
			dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()


func _apply_complex_tag(item: TagItems, option_line_edits: Dictionary[String, LineEdit]) -> void:
	var attrs := ""
	var tag_data := TAG_DATA[item]
	var tag := tag_data.get(&"tag")
	var options := tag_data.get(&"options", [])
	var required_options := tag_data.get(&"required_options", [])
	var allowed_single_options := tag_data.get(&"allowed_single_options", [])
	
	var filled_options: Dictionary[String, String] = {}
	for option in options:
		var value: String = option_line_edits[option].text.strip_edges()
		if not value.is_empty():
			filled_options[option] = value

	for required in required_options:
		if not filled_options.has(required):
			push_error("BBCode tag [%s] is missing required option: %s" % [tag, required])
			return

	var open_tag: String
	if filled_options.size() == 1 and filled_options.keys().front() in allowed_single_options:
		var single_value: String = filled_options.values().front()
		open_tag = "[%s=%s]" % [tag, single_value]
	else:
		for option in filled_options:
			attrs += " %s=%s" % [option, filled_options[option]]
		open_tag = "[%s%s]" % [tag, attrs]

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
	var item: TagItems = _tag_buttons[button]
	_apply_tag(item)


func _on_more_tools_index_pressed(index: int) -> void:
	var callback: Callable = more_tools_button.get_popup().get_item_metadata(index)
	callback.call()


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
