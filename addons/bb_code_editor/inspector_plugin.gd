extends EditorInspectorPlugin

const CONSTANTS := preload("uid://bptxjeut4j41a")
const BIG_TEXT_DIALOG_CONTENT := preload("uid://u6c54xy5q6xr")
const BigTextDialogContent := preload("uid://cao25yathangi")


func _init() -> void:
	var editor_tree: SceneTree = EditorInterface.get_base_control().get_tree()
	editor_tree.node_added.connect(_on_editor_node_added)


func _can_handle(object: Object) -> bool:
	return true


func _setup_big_text_dialog(editor_property: EditorProperty, dialog: AcceptDialog) -> void:
	var original_big_text: TextEdit = CONSTANTS.find_node_by_pattern(dialog, { "type": "TextEdit" })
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
