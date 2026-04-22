@tool
extends EditorPlugin

const INSPECTOR_HOOK := preload("uid://pg0icftmn1a4")

var _inspector_plugin: EditorInspectorPlugin


func _enter_tree() -> void:
	_inspector_plugin = INSPECTOR_HOOK.new()
	add_inspector_plugin(_inspector_plugin)


func _exit_tree() -> void:
	if _inspector_plugin:
		remove_inspector_plugin(_inspector_plugin)
		_inspector_plugin = null
