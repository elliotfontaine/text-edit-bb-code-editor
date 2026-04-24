@tool
extends EditorPlugin

const INSPECTOR_PLUGIN := preload("uid://pg0icftmn1a4")

var _inspector_plugin: EditorInspectorPlugin


func _enter_tree() -> void:
	_inspector_plugin = INSPECTOR_PLUGIN.new()
	add_inspector_plugin(_inspector_plugin)
	var edited_object := EditorInterface.get_inspector().get_edited_object()
	if edited_object:
		EditorInterface.get_inspector().edit(null)
		EditorInterface.get_inspector().edit(edited_object)


func _exit_tree() -> void:
	if _inspector_plugin:
		remove_inspector_plugin(_inspector_plugin)
		_inspector_plugin = null
		var edited_object := EditorInterface.get_inspector().get_edited_object()
		if edited_object:
			EditorInterface.get_inspector().edit(null)
			EditorInterface.get_inspector().edit(edited_object)
