@tool
extends CodeEdit

const CONSTANTS := preload("uid://bptxjeut4j41a")
const TAG_DATA: Dictionary[TagItems, Dictionary] = CONSTANTS.TAG_DATA
const TagItems := CONSTANTS.TagItems

var _tag_to_item: Dictionary[String, TagItems]


func _ready() -> void:
	if not Engine.is_editor_hint() or EditorInterface.get_edited_scene_root() == self:
		return

	_tag_to_item = CONSTANTS.get_tag_to_item_dict()

	#syntax_highlighter = BBCodeSyntaxHighLighter.new() # Set from inspector
	text_changed.connect(_text_changed)
	symbol_hovered.connect(_on_symbol_hovered)
	caret_changed.connect(_line_col_changed)

	#func _handle_unicode_input(unicode_char: int, caret_idx: int) -> void:
	#prints(unicode_char, caret_idx)


func _request_code_completion(force: bool) -> void:
	for item: TagItems in TAG_DATA:
		var data := TAG_DATA[item]
		var display_text := "%s (%s)" % [data[&"tag"], data[&"name"]]
		var insert_text: String = data[&"tag"]
		if CONSTANTS.is_always_single_option(item):
			insert_text += '=""'

		add_code_completion_option(
			CodeEdit.KIND_PLAIN_TEXT,
			display_text,
			insert_text,
			BBCodeSyntaxHighlighter.COLOR_TAG,
			data.get(&"icon"),
			item,
		)
	update_code_completion_options(true)

	#func _confirm_code_completion(replace: bool) -> void:
	#var opt := get_code_completion_option(get_code_completion_selected_index())
	#is_in_string()
	#get_delimiter_end_position()
	#insert_text_at_caret(opt["insert_text"])


## Returns a String text with the word at line, column
func get_word(line: int, column: int) -> String:
	return get_word_at_pos(get_pos_at_line_column(line, column))


## Returns selection bounds as a dictionary.
func get_selection() -> Dictionary:
	return {
		&"text": get_selected_text(),
		&"from_line": get_selection_from_line(),
		&"from_col": get_selection_from_column(),
		&"to_line": get_selection_to_line(),
		&"to_col": get_selection_to_column(),
	}


## Replaces the current selection with new text as a single undo operation.
func replace_selection(new_text: String, caret_index: int = -1) -> void:
	begin_complex_operation()
	delete_selection(caret_index)
	insert_text_at_caret(new_text, caret_index)
	end_complex_operation()


func apply_tag(item: TagItems) -> void:
	var tag: String = TAG_DATA[item].get(&"tag")
	var open_tag := "[%s]" % tag
	var close_tag := "[/%s]" % tag
	if _has_surrounding_tags(open_tag, close_tag):
		_remove_tags(open_tag, close_tag)
	else:
		_insert_tags(open_tag, close_tag)


func apply_single_value_tag(item: TagItems, single_value: String) -> void:
	var tag_data := TAG_DATA[item]
	var tag := tag_data.get(&"tag")
	var open_tag = "[%s=%s]" % [tag, _quote_value_if_needed(single_value)]
	var close_tag := "[/%s]" % tag
	_insert_tags(open_tag, close_tag)


func apply_complex_tag(item: TagItems, filled_options: Dictionary[String, String]) -> void:
	var attrs := ""
	var tag_data := TAG_DATA[item]
	var tag := tag_data.get(&"tag")
	var options := tag_data.get(&"options", [])
	var required_options := tag_data.get(&"required_options", [])
	var allowed_single_options := tag_data.get(&"allowed_single_options", [])

	for required in required_options:
		if not filled_options.has(required):
			push_error("BBCode tag [%s] is missing required option: %s" % [tag, required])
			return

	var open_tag: String
	if filled_options.size() == 1 and filled_options.keys().front() in allowed_single_options:
		var single_value: String = _quote_value_if_needed(filled_options.values().front())
		open_tag = "[%s=%s]" % [tag, single_value]
	else:
		for option in filled_options:
			attrs += " %s=%s" % [option, _quote_value_if_needed(filled_options[option])]
		open_tag = "[%s%s]" % [tag, attrs]

	var close_tag := "[/%s]" % tag
	_insert_tags(open_tag, close_tag)


func _insert_tags(open_tag: String, close_tag: String) -> void:
	if has_selection():
		var sel := get_selection()
		replace_selection(open_tag + sel.text + close_tag)
		select(
			sel.from_line,
			sel.from_col + open_tag.length(),
			sel.to_line,
			sel.to_col + (open_tag.length() if sel.from_line == sel.to_line else 0),
		)
	else:
		var caret_line := get_caret_line()
		var caret_col := get_caret_column()
		insert_text_at_caret(open_tag + close_tag)
		set_caret_line(caret_line)
		set_caret_column(caret_col + open_tag.length())


func _remove_tags(open_tag: String, close_tag: String) -> void:
	var sel := get_selection()
	var selected: String = sel.text

	# If selection includes the tags, strip them from the content.
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		var inner := selected.substr(
			open_tag.length(),
			selected.length() - open_tag.length() - close_tag.length(),
		)
		replace_selection(inner)
		var end := _text_end_pos(inner, sel.from_line, sel.from_col)
		select(sel.from_line, sel.from_col, end.x, end.y)
		return

	# Tags are outside the selection: expand, delete, reinsert inner text.
	var expanded_from_col: int = sel.from_col - open_tag.length()
	select(
		sel.from_line,
		expanded_from_col,
		sel.to_line,
		sel.to_col + close_tag.length(),
	)
	replace_selection(selected)
	var end := _text_end_pos(selected, sel.from_line, expanded_from_col)
	select(sel.from_line, expanded_from_col, end.x, end.y)


func _has_surrounding_tags(open_tag: String, close_tag: String) -> bool:
	var selected := get_selected_text()
	if selected.begins_with(open_tag) and selected.ends_with(close_tag):
		return true
	var sel := get_selection()
	return _surrounding_tags_match(sel, open_tag, close_tag)


func _surrounding_tags_match(selection: Dictionary, open_tag: String, close_tag: String) -> bool:
	var line_before = get_line(selection.from_line)
	if selection.from_col < open_tag.length():
		return false
	var before := line_before.substr(selection.from_col - open_tag.length(), open_tag.length())

	var line_after := get_line(selection.to_line)
	if selection.to_col + close_tag.length() > line_after.length():
		return false
	var after := line_after.substr(selection.to_col, close_tag.length())

	return before == open_tag and after == close_tag


func _quote_value_if_needed(value: String) -> String:
	if not value.is_valid_unicode_identifier():
		if '"' in value:
			return "'%s'" % value
		return '"%s"' % value
	return value


## Returns the (line, col) reached after writing `text` starting at (start_line, start_col).
func _text_end_pos(text: String, start_line: int, start_col: int) -> Vector2i:
	var nl := text.rfind("\n")
	if nl == -1:
		return Vector2i(start_line, start_col + text.length())
	return Vector2i(start_line + text.count("\n"), text.length() - nl - 1)


func _line_col_changed() -> void:
	pass


func _text_changed() -> void:
	pass


func _on_symbol_hovered(symbol: String, line: int, column: int) -> void:
	if symbol in _tag_to_item:
		var item: TagItems = _tag_to_item[symbol]
		var data := TAG_DATA[item]
		prints(symbol, data.get(&"options"), line, column)
#
#
#func _get_tooltip(at_position: Vector2) -> String:
##code_edit.get_line_column_at_pos()
##print(code_edit.get_text_for_symbol_lookup())
#tooltip_text = "My Tooltip Text"
#return "My Tooltip"
