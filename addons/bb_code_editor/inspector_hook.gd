extends EditorInspectorPlugin

const BIG_TEXT_DIALOG_CONTENT := preload("uid://u6c54xy5q6xr")
const BigTextDialogContent := preload("uid://cao25yathangi")


func _init() -> void:
	var editor_tree: SceneTree = EditorInterface.get_base_control().get_tree()
	editor_tree.node_added.connect(_on_editor_node_added)


func _can_handle(object: Object) -> bool:
	return true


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


func _setup_big_text_dialog(editor_property: EditorProperty, dialog: AcceptDialog) -> void:
	var original_big_text: TextEdit = find_node_by_pattern(dialog, { "type": "TextEdit" })
	if not is_instance_valid(original_big_text):
		printerr("BBCodeEditor: Could not find TextEdit in EditorPropertyMultilineText > AcceptDialog")
		return
	original_big_text.hide()

	var dialog_content: BigTextDialogContent = BIG_TEXT_DIALOG_CONTENT.instantiate()

	var property_dict := _get_edited_property_dict(editor_property)
	var hint_string: String = property_dict[&"hint_string"]
	if property_dict[&"hint"] == PROPERTY_HINT_EXPRESSION:
		dialog_content.expression = true
	if "monospace" in hint_string:
		dialog_content.monospaced = true
	if "no_wrap" in hint_string:
		dialog_content.wrap_lines = false

	dialog.add_child(dialog_content)
	dialog_content.set_text(_get_edited_property_value(editor_property))

	dialog_content.text_changed.connect(_on_dialog_content_text_changed.bind(editor_property, dialog_content))
	dialog.about_to_popup.connect(
		_on_dialog_about_to_popup.bind(editor_property, dialog_content),
	)


func _get_edited_property_value(editor_property: EditorProperty) -> Variant:
	if not editor_property:
		return null
	var edited_object: Object = editor_property.get_edited_object()
	return edited_object.get(editor_property.get_edited_property())


func _get_edited_property_dict(editor_property: EditorProperty) -> Dictionary:
	if not editor_property:
		return { }
	var edited_object: Object = editor_property.get_edited_object()
	var edited_property: StringName = editor_property.get_edited_property()
	var property_list := edited_object.get_property_list()
	for prop: Dictionary in property_list:
		if prop[&"name"] == edited_property:
			return prop
	return { }


func _on_editor_node_added(node: Node) -> void:
	if not node.get_class() == "EditorPropertyMultilineText":
		return

	var editor_property = node as EditorProperty
	editor_property.child_entered_tree.connect(
		func(child: Node) -> void:
			if not child is AcceptDialog:
				return
			_setup_big_text_dialog.call_deferred(editor_property, child as AcceptDialog)
	)


func _on_dialog_content_text_changed(editor_property: EditorProperty, dialog_content: BigTextDialogContent) -> void:
	if not editor_property:
		return

	var ed_property: StringName = editor_property.get_edited_property()
	editor_property.emit_changed(ed_property, dialog_content.get_text(), "", true)
	editor_property.update_property()


func _on_dialog_about_to_popup(editor_property: EditorProperty, dialog_content: BigTextDialogContent) -> void:
	var text := _get_edited_property_value(editor_property)
	if text != null:
		dialog_content.set_text(text)
