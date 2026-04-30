@tool
class_name BBCodeSyntaxHighlighter
extends SyntaxHighlighter

const COLOR_TAG := Color(0.4, 0.78, 1.0)
const COLOR_KEY_EQUALS := Color(0.98, 0.78, 0.28)
const COLOR_VALUE := Color(0.56, 0.95, 0.56)

var _parser := BBCodeParser.new()


func _get_line_syntax_highlighting(line: int) -> Dictionary:
	var text := get_text_edit().get_line(line)
	var colors: Dictionary = {}
	var default_color := get_text_edit().get_theme_color(&"font_color", &"TextEdit")

	colors[0] = { "color": default_color }

	for tag in _parser.parse_line(text):
		colors[tag.start] = { "color": COLOR_TAG }

		for opt in tag.options:
			if opt.key_start != -1:
				colors[opt.key_start] = { "color": COLOR_KEY_EQUALS }
			colors[opt.eq_start] = { "color": COLOR_KEY_EQUALS }
			colors[opt.value_start] = { "color": COLOR_VALUE }
			if opt.value_end < tag.end - 1:
				colors[opt.value_end] = { "color": COLOR_TAG }

		colors[tag.end - 1] = { "color": COLOR_TAG }

		if tag.end < text.length():
			colors[tag.end] = { "color": default_color }

	return colors
