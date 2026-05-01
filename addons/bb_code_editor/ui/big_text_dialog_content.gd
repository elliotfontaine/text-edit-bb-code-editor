@tool
extends VBoxContainer

signal text_changed

enum Tabs { EDIT, PREVIEW }
enum ViewMode { TABS, SPLIT_H, SPLIT_V }

const CONSTANTS := preload("uid://bptxjeut4j41a")
const TAG_DATA: Dictionary[TagItems, Dictionary] = CONSTANTS.TAG_DATA

const Toolbar := preload("uid://cu4aey8xr0dhr")
const BBCodeEdit := preload("uid://ckwd0igikqo2")
const TagItems := CONSTANTS.TagItems

var expression: bool = false
var monospaced: bool = false
var wrap_lines: bool = true

var _view_mode: ViewMode = ViewMode.TABS
var _active_split_container: SplitContainer = null
var _position_map: PackedInt32Array

@onready var tab_container: TabContainer = %TabContainer
@onready var v_split_container: VSplitContainer = %VSplitContainer
@onready var h_split_container: HSplitContainer = %HSplitContainer
@onready var toolbar: Toolbar = %Toolbar
@onready var bbcode_edit: BBCodeEdit = %BBCodeEdit
@onready var preview_rich_text_label: RichTextLabel = %PreviewRichTextLabel
@onready var view_mode_button: Button = %ViewModeButton


func _ready() -> void:
	if not Engine.is_editor_hint() or EditorInterface.get_edited_scene_root() == self:
		return
	
	toolbar.shortcut_context = self
	bbcode_edit.shortcut_context = self
	
	toolbar.tag_requested.connect(_on_toolbar_tag_requested)
	toolbar.single_value_tag_requested.connect(_on_toolbar_single_value_tag_requested)
	toolbar.complex_tag_requested.connect(_on_toolbar_complex_tag_requested)
	tab_container.tab_changed.connect(_on_tab_container_tab_changed)
	bbcode_edit.text_changed.connect(_on_bbcode_edit_changed)
	bbcode_edit.caret_changed.connect(_on_bbcode_edit_caret_changed)
	preview_rich_text_label.gui_input.connect(_on_preview_rich_text_label_gui_input)
	view_mode_button.pressed.connect(_on_view_mode_button_pressed)

	toolbar.add_toolbar_button(TagItems.BOLD)
	toolbar.add_toolbar_button(TagItems.ITALICS)
	toolbar.add_toolbar_button(TagItems.UNDERLINED)
	toolbar.add_toolbar_button(TagItems.STRIKETHROUGH)
	toolbar.add_toolbar_button(TagItems.CODE)
	toolbar.add_toolbar_button(TagItems.COLOR)
	toolbar.add_toolbar_button(TagItems.BGCOLOR)
	toolbar.add_toolbar_button(TagItems.FGCOLOR)
	toolbar.add_toolbar_button(TagItems.FONT)
	toolbar.add_toolbar_button(TagItems.FONT_SIZE)
	toolbar.add_toolbar_vsep()

	toolbar.add_toolbar_button(TagItems.IMAGE)
	toolbar.add_toolbar_button(TagItems.URL)
	toolbar.add_toolbar_button(TagItems.HINT)
	toolbar.add_toolbar_vsep()

	toolbar.add_toolbar_button(TagItems.LEFT)
	toolbar.add_toolbar_button(TagItems.CENTER)
	toolbar.add_toolbar_button(TagItems.RIGHT)
	toolbar.add_toolbar_button(TagItems.FILL)
	toolbar.add_toolbar_button(TagItems.INDENT)
	toolbar.add_toolbar_vsep()

	toolbar.add_more_tools_menu_item(TagItems.DROPCAP)
	toolbar.add_more_tools_menu_item(TagItems.OPENTYPE)
	toolbar.add_more_tools_menu_item(TagItems.LANGUAGE)
	toolbar.add_more_tools_menu_item(TagItems.OUTLINE_SIZE)
	toolbar.add_more_tools_menu_item(TagItems.OUTLINE_COLOR)
	toolbar.add_more_tools_menu_item(TagItems.TABLE)
	toolbar.add_more_tools_menu_item(TagItems.CELL)
	toolbar.add_more_tools_menu_item(TagItems.UNORDERED_LIST)
	toolbar.add_more_tools_menu_item(TagItems.ORDERED_LIST)
	toolbar.add_more_tools_menu_item(TagItems.L_BRACKET)
	toolbar.add_more_tools_menu_item(TagItems.R_BRACKET)
	toolbar.add_more_tools_menu_item(TagItems.FX_PULSE)
	toolbar.add_more_tools_menu_item(TagItems.FX_WAVE)
	toolbar.add_more_tools_menu_item(TagItems.FX_TORNADO)
	toolbar.add_more_tools_menu_item(TagItems.FX_SHAKE)
	toolbar.add_more_tools_menu_item(TagItems.FX_FADE)
	toolbar.add_more_tools_menu_item(TagItems.FX_RAINBOW)
	
	_set_view_mode(ViewMode.SPLIT_H)
	update_theme()


func get_text() -> String:
	return bbcode_edit.text


func set_text(text: String) -> void:
	bbcode_edit.text = text
	preview_rich_text_label.text = text
	_update_position_map()


func update_theme() -> void:
	var font: Font
	var font_size: int
	if expression:
		font = get_theme_font(&"expression", &"EditorFonts")
		font_size = get_theme_font_size(&"expression_size", &"EditorFonts")
		bbcode_edit.syntax_highlighter = GDScriptSyntaxHighlighter.new()
	elif monospaced:
		font = get_theme_font(&"source", &"EditorFonts")
		font_size = get_theme_font_size(&"source_size", &"EditorFonts")
	else:
		font = get_theme_font(&"font", &"CodeEdit")
		font_size = get_theme_font_size(&"font_size", &"CodeEdit")
	bbcode_edit.add_theme_font_override(&"font", font)
	bbcode_edit.add_theme_constant_override(&"font_size", font_size)

	bbcode_edit.wrap_mode = (
		TextEdit.LINE_WRAPPING_BOUNDARY
		if wrap_lines
		else TextEdit.LINE_WRAPPING_NONE
	)

	var editor_textedit_normal_stylebox := get_theme_stylebox(&"normal", &"TextEdit")
	var mono_font := get_theme_font(&"source", &"EditorFonts")
	preview_rich_text_label.add_theme_stylebox_override(&"normal", editor_textedit_normal_stylebox)
	preview_rich_text_label.add_theme_font_override(&"mono_font", mono_font)

	if _view_mode == ViewMode.TABS:
		var tab_bar := tab_container.get_tab_bar()
		var tabs_total_width: float
		for tab_idx in tab_bar.tab_count:
			tabs_total_width += tab_bar.get_tab_rect(tab_idx).size.x
		toolbar.set_spacer_width(tabs_total_width)
	else:
		toolbar.set_spacer_width(0.0)

	toolbar.update_theme()

	# HARDCODED: find a way to build from editor state
	preview_rich_text_label.add_theme_constant_override(&"line_separation", 13)
	bbcode_edit.add_theme_constant_override(&"wrap_offset", 0)


func _update_position_map() -> void:
	var raw_text := bbcode_edit.text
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


## Converts a BBCodeEdit flat character index into a Vector2i(line, column).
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


## Syncs a RichTextLabel selection to the BBCodeEdit by converting plain positions to raw positions.
func _sync_preview_selection_to_bbcode_edit() -> void:
	var plain_from := preview_rich_text_label.get_selection_from()
	var plain_to := preview_rich_text_label.get_selection_to()
	if plain_from < 0 or plain_to < 0:
		return

	var raw_text := bbcode_edit.text
	var raw_from := _plain_to_raw_index(plain_from)
	var raw_to := _plain_to_raw_index(plain_to) + 1

	var from_pos := _flat_to_line_col(raw_text, raw_from)
	var to_pos := _flat_to_line_col(raw_text, raw_to)

	bbcode_edit.select(from_pos.x, from_pos.y, to_pos.x, to_pos.y)


func _get_preview_selection() -> Dictionary:
	return {
		&"text": preview_rich_text_label.get_selected_text(),
		&"from_idx": preview_rich_text_label.get_selection_from(),
		&"to_idx": preview_rich_text_label.get_selection_to(),
	}


func _has_selection_bbcode_edit() -> bool:
	return (
		bbcode_edit.get_selection_from_line() != bbcode_edit.get_selection_to_line()
		or bbcode_edit.get_selection_from_column() != bbcode_edit.get_selection_to_column()
	)


func _has_selection_preview() -> bool:
	return preview_rich_text_label.get_selection_from() != preview_rich_text_label.get_selection_to()


func _are_selections_equal() -> bool:
	var plain_from := preview_rich_text_label.get_selection_from()
	var plain_to := preview_rich_text_label.get_selection_to()
	if -1 in [plain_from, plain_to]:
		return not _has_selection_bbcode_edit()
	var raw_text := bbcode_edit.text
	var from_pos := _flat_to_line_col(raw_text, _plain_to_raw_index(plain_from))
	var to_pos := _flat_to_line_col(raw_text, _plain_to_raw_index(plain_to) + 1)
	return (
		bbcode_edit.get_selection_from_line() == from_pos.x
		and bbcode_edit.get_selection_from_column() == from_pos.y
		and bbcode_edit.get_selection_to_line() == to_pos.x
		and bbcode_edit.get_selection_to_column() == to_pos.y
	)


func _set_view_mode(mode: ViewMode) -> void:
	if _view_mode == mode:
		return

	_view_mode = mode

	if mode == ViewMode.TABS:
		bbcode_edit.reparent(tab_container, false)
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

		for text_view in [bbcode_edit, preview_rich_text_label]:
			text_view.reparent(_active_split_container, false)
			text_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
			text_view.show()
		preview_rich_text_label.text = bbcode_edit.text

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


func _on_bbcode_edit_changed() -> void:
	text_changed.emit()
	preview_rich_text_label.text = bbcode_edit.text
	_update_position_map()


func _on_view_mode_button_pressed() -> void:
	match _view_mode:
		ViewMode.TABS:
			_set_view_mode(ViewMode.SPLIT_H)
		ViewMode.SPLIT_H:
			_set_view_mode(ViewMode.SPLIT_V)
		ViewMode.SPLIT_V:
			_set_view_mode(ViewMode.TABS)


func _on_tab_container_tab_changed(tab: int) -> void:
	if _view_mode != ViewMode.TABS:
		return
	match tab:
		Tabs.PREVIEW:
			preview_rich_text_label.text = bbcode_edit.text
		Tabs.EDIT:
			_sync_preview_selection_to_bbcode_edit()
			bbcode_edit.grab_focus()


func _on_bbcode_edit_caret_changed() -> void:
	if not _are_selections_equal():
		# deselect 'cause RTL doesn't allow selection via code
		preview_rich_text_label.deselect()


func _on_toolbar_tag_requested(item: TagItems) -> void:
	_sync_preview_selection_to_bbcode_edit()
	bbcode_edit.apply_tag(item)
	if bbcode_edit.is_visible_in_tree():
		bbcode_edit.grab_focus()


func _on_toolbar_single_value_tag_requested(item: TagItems, value: String) -> void:
	_sync_preview_selection_to_bbcode_edit()
	bbcode_edit.apply_single_value_tag(item, value)
	if bbcode_edit.is_visible_in_tree():
		bbcode_edit.grab_focus()


func _on_toolbar_complex_tag_requested(item: TagItems, options: Dictionary[String, String]) -> void:
	_sync_preview_selection_to_bbcode_edit()
	bbcode_edit.apply_complex_tag(item, options)
	if bbcode_edit.is_visible_in_tree():
		bbcode_edit.grab_focus()


func _on_preview_rich_text_label_gui_input(event: InputEvent) -> void:
	if _view_mode == ViewMode.TABS:
		return
	elif _has_selection_preview():
		_sync_preview_selection_to_bbcode_edit()
