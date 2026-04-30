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
	CUSTOM_FX,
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
		&"editor_icon_name": &"PackedColorArray",
	},
	TagItems.BGCOLOR: {
		&"tag": "bgcolor",
		&"name": "Background Color",
		&"editor_type": TagEditorType.COLOR_PICKER,
		&"editor_icon_name": &"Bucket",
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
		&"editor_icon_name": &"Popup",
		&"options": ["tooltip_text"],
		&"required_options": ["tooltip_text"],
		&"allowed_single_options": ["tooltip_text"],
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
