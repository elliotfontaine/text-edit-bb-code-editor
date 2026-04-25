@tool
extends SyntaxHighlighter

var color_tag := Color(0.4, 0.78, 1.0)
var color_key_equals := Color(0.98, 0.78, 0.28)
var color_value := Color(0.56, 0.95, 0.56)

var _tag_re := RegEx.new()
var _tagname_re := RegEx.new()
var _single_val_re := RegEx.new()
var _opts_re := RegEx.new()


func _init() -> void:
	# [^\[\]"]* stops at double quotes so "str]i[ng" doesn't break the tag boundary
	_tag_re.compile("\\[/?[^\\[\\]\"]*(?:\"[^\"]*\"[^\\[\\]\"]*)*\\]")
	# Captures tag name right after [ or [/
	_tagname_re.compile("^\\[/?([a-zA-Z][a-zA-Z0-9_]*)")
	# Direct value with no key name: e.g. [color=RED] → anchored at opts start
	_single_val_re.compile("^(\\s*=\\s*)(\"[^\"]*\"|[^\\s\\]\"]+)")
	# Named options: key=value (value may be double-quoted)
	_opts_re.compile("([a-zA-Z_][a-zA-Z0-9_-]*)(\\s*=\\s*)(\"[^\"]*\"|[^\\s\\]\"]+)")


func _get_line_syntax_highlighting(line: int) -> Dictionary:
	var text := get_text_edit().get_line(line)
	var colors: Dictionary = { }
	var default_color := get_text_edit().get_theme_color(&"font_color", &"TextEdit")

	colors[0] = { "color": default_color }

	for tag_match in _tag_re.search_all(text):
		var tag_start := tag_match.get_start()
		var tag_end := tag_match.get_end()
		var tag_str := tag_match.get_string()

		colors[tag_start] = { "color": color_tag }

		var name_match := _tagname_re.search(tag_str)
		var name_end: int = name_match.get_end() if name_match else 1
		var opts_str := tag_str.substr(name_end)

		# Single value directly after the tag name, no key — e.g. [color=#ff0000]
		var direct_val := _single_val_re.search(opts_str)
		if direct_val:
			var eq_col := tag_start + name_end + direct_val.get_start(1)
			var val_col := tag_start + name_end + direct_val.get_start(2)
			var val_end := tag_start + name_end + direct_val.get_end(2)
			colors[eq_col] = { "color": color_key_equals }
			colors[val_col] = { "color": color_value }
			if val_end < tag_end - 1:
				colors[val_end] = { "color": color_tag }

		# Named key=value options — e.g. [img width=100 height=200]
		for opt in _opts_re.search_all(opts_str):
			var key_col := tag_start + name_end + opt.get_start(1)
			var val_col := tag_start + name_end + opt.get_start(3)
			var val_end := tag_start + name_end + opt.get_end(3)
			colors[key_col] = { "color": color_key_equals }
			colors[val_col] = { "color": color_value }
			if val_end < tag_end - 1:
				colors[val_end] = { "color": color_tag }

		colors[tag_end - 1] = { "color": color_tag }

		if tag_end < text.length():
			colors[tag_end] = { "color": default_color }

	return colors
