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
	LANGUAGE,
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
	FX_PULSE,
	FX_WAVE,
	FX_TORNADO,
	FX_SHAKE,
	FX_FADE,
	FX_RAINBOW,
	FX_CUSTOM,
}

## What editor should be used to create the tag
enum TagEditorType {
	NONE,
	COLOR_PICKER,
	OPTIONS,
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
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_B,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://dgtfdktp8socl"),
	},
	TagItems.ITALICS: {
		&"tag": "i",
		&"name": "Italics",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_I,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://3figal6dtsj5"),
	},
	TagItems.UNDERLINED: {
		&"tag": "u",
		&"name": "Underlined",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_U,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://bkrywktvttj7f"),
	},
	TagItems.STRIKETHROUGH: {
		&"tag": "s",
		&"name": "Strikethrough",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_K,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://duojclf1opxv6"),
	},
	TagItems.LEFT: {
		&"tag": "left",
		&"name": "Align Left",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_L,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://d1egsd2fescea"),
	},
	TagItems.CENTER: {
		&"tag": "center",
		&"name": "Center Text",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_E,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://bbyfi0vq1rth2"),
	},
	TagItems.RIGHT: {
		&"tag": "right",
		&"name": "Align Right",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_R,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://cf87dob26g2xf"),
	},
	TagItems.FILL: {
		&"tag": "fill",
		&"name": "Justify Text",
		&"editor_type": TagEditorType.NONE,
		&"default_shortcut": KEY_J,
		&"cmd_or_ctrl_autoremap": true,
		&"icon": preload("uid://c0s3550umn35h"),
	},
	TagItems.FONT: {
		&"tag": "font",
		&"name": "Custom Font",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"FontItem",
		&"options": [
			"name",
			"size",
			"glyph_spacing",
			"space_spacing",
			"top_spacing",
			"bottom_spacing",
			"embolden",
			"face_index",
			"slant",
			"opentype_variation",
			"opentype_features",
		],
		&"required_options": ["name"], # name is the font resource path
		&"allowed_single_options": ["name"],
	},
	TagItems.FONT_SIZE: {
		&"tag": "font_size",
		&"name": "Font Size",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"FontSize",
		&"options": ["size"],
		&"required_options": ["size"],
		&"allowed_single_options": ["size"],
		&"option_placeholders": { "size": "16" },
	},
	TagItems.COLOR: {
		&"tag": "color",
		&"name": "Text Color",
		&"editor_type": TagEditorType.COLOR_PICKER,
		&"editor_icon_name": &"Color",
	},
	TagItems.BGCOLOR: {
		&"tag": "bgcolor",
		&"name": "Background Color",
		&"editor_type": TagEditorType.COLOR_PICKER,
		&"editor_icon_name": &"Bucket",
	},
	TagItems.FGCOLOR: {
		&"tag": "fgcolor",
		&"name": "Foreground Color",
		&"editor_type": TagEditorType.COLOR_PICKER,
		&"editor_icon_name": &"Paint",
	},
	TagItems.IMAGE: {
		&"tag": "img",
		&"name": "Image",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"Image",
		&"options": ["color", "height", "width", "region", "pad", "tooltip", "align", "alt"],
		&"allowed_single_options": ["width", "align"],
		&"option_placeholders": { "pad": "false (default), true" },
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
		&"editor_type": TagEditorType.OPTIONS,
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
		&"editor_type": TagEditorType.NONE,
		&"editor_icon_name": &"Terminal",
	},
	TagItems.DROPCAP: {
		&"tag": "dropcap",
		&"name": "Dropcap",
		&"editor_type": TagEditorType.OPTIONS,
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
	TagItems.HINT: {
		&"tag": "hint",
		&"name": "Hint",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"NodeInfo",
		&"options": ["tooltip_text"],
		&"required_options": ["tooltip_text"],
		&"allowed_single_options": ["tooltip_text"],
	},
	TagItems.CHARACTER: {
		&"tag": "char",
		&"name": "Unicode Character",
		&"editor_type": TagEditorType.OPTIONS,
		&"options": ["codepoint"],
		&"required_options": ["codepoint"],
		&"allowed_single_options": ["codepoint"],
		&"option_placeholders": { "codepoint": "e.g. 1F600 (hex UTF-32)" },
	},
	TagItems.PARAGRAPH: {
		&"tag": "p",
		&"name": "Paragraph",
		&"editor_type": TagEditorType.OPTIONS,
		&"options": ["align", "bidi_override", "justification_flags", "direction", "language", "tab_stops"],
		&"option_placeholders": {
			"align": "left (default), center, right, fill",
			"bidi_override": "default, uri, file, email, list, none, custom",
			"justification_flags": "word,kashida,skip_last,do_not_skip_single",
			"direction": "ltr, rtl, auto",
			"language": "ISO language code",
			"tab_stops": "e.g. 10.0,30.0",
		},
	},
	TagItems.LINE_BREAK: {
		&"tag": "br",
		&"name": "Line Break",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.H_RULE: {
		&"tag": "hr",
		&"name": "Horizontal Rule",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"GuiVsplitter",
		
		&"options": ["color", "height", "width", "align"],
		&"option_placeholders": {
			"color": "Color name or HEX",
			"height": "2 (default)",
			"width": "90% (default)",
			"align": "left (default), center, right",
		},
	},
	TagItems.INDENT: {
		&"tag": "indent",
		&"name": "Indent",
		&"editor_type": TagEditorType.NONE,
		&"editor_icon_name": &"MoveRight",
	},
	TagItems.OPENTYPE: {
		&"tag": "opentype_features",
		&"name": "OpenType Features",
		&"editor_type": TagEditorType.OPTIONS,
		&"options": ["features"],
		&"required_options": ["features"],
		&"allowed_single_options": ["features"],
		&"option_placeholders": { "features": "e.g. calt=0,zero=1" },
		&"option_tooltips": {
			"features": "Comma-separated list of OpenType feature tags (no spaces after commas).",
		},
	},
	TagItems.LANGUAGE: {
		&"tag": "lang",
		&"name": "Language Override",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"Translation",
		&"options": ["code"],
		&"required_options": ["code"],
		&"allowed_single_options": ["code"],
		&"option_placeholders": { "code": "ISO language code, e.g. en" },
	},
	TagItems.OUTLINE_SIZE: {
		&"tag": "outline_size",
		&"name": "Outline Size",
		&"editor_type": TagEditorType.OPTIONS,
		&"options": ["size"],
		&"required_options": ["size"],
		&"allowed_single_options": ["size"],
		&"option_placeholders": { "size": "e.g. 2" },
	},
	TagItems.OUTLINE_COLOR: {
		&"tag": "outline_color",
		&"name": "Outline Color",
		&"editor_type": TagEditorType.COLOR_PICKER,
	},
	TagItems.TABLE: {
		&"tag": "table",
		&"name": "Table",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"Grid",
		&"options": ["columns", "valign", "alignment_row", "name"],
		&"required_options": ["columns"],
		&"allowed_single_options": ["columns"],
		&"option_placeholders": {
			"columns": "number of columns",
			"valign": "top, center, baseline, bottom",
			"alignment_row": "row index (0-based) for baseline alignment",
			"name": "table name for screen reader",
		},
	},
	TagItems.CELL: {
		&"tag": "cell",
		&"name": "Table Cell",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"Stop",
		&"options": ["expand", "shrink", "border", "bg", "padding"],
		&"allowed_single_options": ["expand"],
		&"option_placeholders": {
			"expand": "expansion ratio",
			"shrink": "true (default), false",
			"border": "Color name or HEX",
			"bg": "Color or odd_color,even_color",
			"padding": "left,top,right,bottom",
		},
	},
	TagItems.UNORDERED_LIST: {
		&"tag": "ul",
		&"name": "Unordered List",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"FileList",
		&"options": ["bullet"],
		&"option_placeholders": { "bullet": "• (default), or any character" },
	},
	TagItems.ORDERED_LIST: {
		&"tag": "ol",
		&"name": "Ordered List",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"FileList",
		&"options": ["type"],
		&"required_options": ["type"],
		&"allowed_single_options": ["type"],
		&"option_placeholders": { "type": "1, a, A, i, I" },
		&"option_tooltips": {
			"type": "1: numbers, a/A: Latin letters, i/I: Roman numerals.",
		},
	},
	TagItems.L_BRACKET: {
		&"tag": "lb",
		&"name": "Left Bracket '['",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.R_BRACKET: {
		&"tag": "rb",
		&"name": "Right Bracket ']'",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_LRM: {
		&"tag": "lrm",
		&"name": "Left-to-right mark",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_RLM: {
		&"tag": "rlm",
		&"name": "Right-to-left mark",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_LRE: {
		&"tag": "lre",
		&"name": "Left-to-right embedding",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_RLE: {
		&"tag": "rle",
		&"name": "RLE (Right-to-left embedding",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_LRO: {
		&"tag": "lro",
		&"name": "Left-to-right override",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_RLO: {
		&"tag": "rlo",
		&"name": "Right-to-left override",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_PDF: {
		&"tag": "pdf",
		&"name": "Pop directional formatting",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_ALM: {
		&"tag": "alm",
		&"name": "Arabic letter mark",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_LRI: {
		&"tag": "lri",
		&"name": "Left-to-right isolate",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_RLI: {
		&"tag": "rli",
		&"name": "Right-to-left isolate",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_FSI: {
		&"tag": "fsi",
		&"name": "First strong isolate",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_PDI: {
		&"tag": "pdi",
		&"name": "Pop directional isolate",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_ZWJ: {
		&"tag": "zwj",
		&"name": "Zero-width joiner",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_ZWNJ: {
		&"tag": "zwnj",
		&"name": "Zero-width non-joiner",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_WJ: {
		&"tag": "wj",
		&"name": "Word joiner",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.UNICODE_SHY: {
		&"tag": "shy",
		&"name": "Soft hyphen",
		&"editor_type": TagEditorType.NONE,
	},
	TagItems.FX_PULSE: {
		&"tag": "pulse",
		&"name": "Pulse Effect",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"VisualShaderNodeExpression",
		&"options": ["freq", "color", "ease"],
		&"option_placeholders": { "freq": "1.0", "color": "#ffffff40", "ease": "-2.0" },
		&"option_tooltips": {
			"freq": "Frequency of the half-pulsing cycle (higher is faster).",
			"color": "Target color multiplier for blinking.",
			"ease": "Easing function exponent. Negative values provide in-out easing.",
		},
	},
	TagItems.FX_WAVE: {
		&"tag": "wave",
		&"name": "Wave Effect",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"VisualShaderNodeExpression",
		&"options": ["amp", "freq", "connected"],
		&"option_placeholders": { "amp": "50.0", "freq": "5.0", "connected": "1 (default), 0" },
		&"option_tooltips": {
			"amp": "How high and low the effect goes.",
			"freq": "How fast the text goes up and down.",
			"connected": "If 1, glyphs with ligatures are moved together.",
		},
	},
	TagItems.FX_TORNADO: {
		&"tag": "tornado",
		&"name": "Tornado Effect",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"VisualShaderNodeExpression",
		&"options": ["radius", "freq", "connected"],
		&"option_placeholders": { "radius": "10.0", "freq": "1.0", "connected": "1 (default), 0" },
		&"option_tooltips": {
			"radius": "Radius of the circle controlling the offset.",
			"freq": "How fast the text moves in a circle.",
			"connected": "If 1, glyphs with ligatures are moved together.",
		},
	},
	TagItems.FX_SHAKE: {
		&"tag": "shake",
		&"name": "Shake Effect",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"VisualShaderNodeExpression",
		&"options": ["rate", "level", "connected"],
		&"option_placeholders": { "rate": "20.0", "level": "5", "connected": "1 (default), 0" },
		&"option_tooltips": {
			"rate": "How fast the text shakes.",
			"level": "How far the text is offset from the origin.",
			"connected": "If 1, glyphs with ligatures are moved together.",
		},
	},
	TagItems.FX_FADE: {
		&"tag": "fade",
		&"name": "Fade Effect",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"VisualShaderNodeExpression",
		&"options": ["start", "length"],
		&"option_placeholders": { "start": "4", "length": "14" },
		&"option_tooltips": {
			"start": "Starting position of the falloff relative to the fade command.",
			"length": "Number of characters over which the fade out takes place.",
		},
	},
	TagItems.FX_RAINBOW: {
		&"tag": "rainbow",
		&"name": "Rainbow Effect",
		&"editor_type": TagEditorType.OPTIONS,
		&"editor_icon_name": &"VisualShaderNodeExpression",
		&"options": ["freq", "sat", "val", "speed"],
		&"option_placeholders": { "freq": "1.0", "sat": "0.8", "val": "0.8", "speed": "1.0" },
		&"option_tooltips": {
			"freq": "Number of letters the rainbow extends over before repeating.",
			"sat": "Saturation of the rainbow.",
			"val": "Value (brightness) of the rainbow.",
			"speed": "Full rainbow cycles per second. Negative plays backwards.",
		},
	},
}


static func is_always_single_option(item: TagItems) -> bool:
	var data := TAG_DATA[item]

	if data[&"editor_type"] == TagEditorType.COLOR_PICKER:
		return true

	var options: Array = data.get(&"options", [])
	if not options.size() == 1:
		return false

	var required_options: Array = data.get(&"required_options", [])
	var allowed_single_options: Array = data.get(&"allowed_single_options", [])
	return options == required_options and options == allowed_single_options


static func get_tag_to_item_dict() -> Dictionary[String, TagItems]:
	var dict: Dictionary[String, TagItems]
	for item in TAG_DATA:
		var tag := TAG_DATA[item].get(&"tag")
		if tag:
			dict[tag] = item
	return dict


# Edited from Godot-Debloat-Array
# MIT License - Copyright (c) 2025 Hamidreza Zamanian (zmn-hamid)
# https://github.com/zmn-hamid/Godot-Debloat-Array
static func find_node_by_pattern(start_node: Node, root_pattern: Dictionary, search_recursively: bool = true) -> Node:
	if not is_instance_valid(start_node) or not root_pattern is Dictionary or root_pattern.is_empty():
		printerr("Invalid arguments for find_node_by_pattern.")
		return null

	if not search_recursively:
		# Only search direct children of start_node
		for child_node in start_node.get_children():
			if _node_matches_pattern_recursive(child_node, root_pattern):
				return child_node # Return first direct child that matches
		return null # No direct child matched
	else:
		# Recursive search (BFS, top-down), including start_node itself
		var queue: Array[Node] = [start_node] # Start BFS with start_node
		var visited_nodes: Array[Node] = [] # To handle potential graph-like structures, though rare for scene trees

		while not queue.is_empty():
			var current_node: Node = queue.pop_front()

			if current_node in visited_nodes: # Avoid re-processing
				continue
			visited_nodes.append(current_node)

			if _node_matches_pattern_recursive(current_node, root_pattern):
				return current_node # Found it

			for child_node in current_node.get_children():
				# Add to queue if not already visited or planned to be visited.
				# Simple append is usually fine for trees, but this is safer.
				if not child_node in visited_nodes: # Strictly, also check if not already in queue for non-tree graphs
					queue.append(child_node)
		return null # No node matched


# Edited from Godot-Debloat-Array
# MIT License - Copyright (c) 2025 Hamidreza Zamanian (zmn-hamid)
# https://github.com/zmn-hamid/Godot-Debloat-Array
static func _get_trimmed_node_name(node_instance_name: StringName) -> String:
	var name_str: String = str(node_instance_name)

	if name_str.begins_with("@"):
		var first_at_pos = 0
		var second_at_pos = name_str.find("@", first_at_pos + 1)

		if second_at_pos != -1: # e.g. @Type@Id
			return name_str.substr(first_at_pos + 1, second_at_pos - (first_at_pos + 1))
		else: # e.g. @Type123 or @Type
			var base_name_part = name_str.substr(first_at_pos + 1)
			var trimmed_name = ""
			for i in range(base_name_part.length()):
				if base_name_part[i].is_digit():
					if i == 0: # Starts with digit immediately after "@", e.g., "@123Node"
						return base_name_part # Treat as is, type likely includes numbers
					break # Stop at first digit if not at the beginning
				trimmed_name += base_name_part[i]
			# If trimmed_name is empty, it means base_name_part was all digits (e.g. "@123")
			# or empty after "@". In this case, return base_name_part.
			return trimmed_name if not trimmed_name.is_empty() else base_name_part
	return name_str


# Edited from Godot-Debloat-Array
# MIT License - Copyright (c) 2025 Hamidreza Zamanian (zmn-hamid)
# https://github.com/zmn-hamid/Godot-Debloat-Array
static func _node_matches_pattern_recursive(node: Node, pattern_item: Dictionary) -> bool:
	if not is_instance_valid(node):
		return false

	var required_type: String = pattern_item.get("type", "")
	if required_type.is_empty():
		printerr("Pattern item is missing 'type' field: ", pattern_item)
		return false

	var actual_node_trimmed_name = _get_trimmed_node_name(node.name)

	if actual_node_trimmed_name != required_type:
		return false

	if pattern_item.has("children"):
		var required_child_patterns: Array = pattern_item.get("children")
		if not required_child_patterns is Array:
			printerr("Pattern item 'children' field must be an Array. Node: '", node.name, "', Pattern: ", pattern_item)
			return false

		# Handle "must_have_no_children" specifically if pattern_item.children is empty
		if required_child_patterns.is_empty() and pattern_item.get("must_have_no_children", false):
			if node.get_child_count() > 0:
				return false
		elif not required_child_patterns.is_empty(): # Only proceed if there are child patterns to check
			for child_pattern_item in required_child_patterns:
				if not child_pattern_item is Dictionary:
					printerr("Child pattern item must be a Dictionary. Node: '", node.name, "', Child pattern: ", child_pattern_item)
					return false # Malformed child pattern means parent pattern cannot match

				var found_matching_actual_child = false
				for actual_child_node in node.get_children():
					if _node_matches_pattern_recursive(actual_child_node, child_pattern_item):
						found_matching_actual_child = true
						break

				if not found_matching_actual_child:
					return false # One of the required child patterns was not satisfied

	return true
