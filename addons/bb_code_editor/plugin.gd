@tool
extends EditorPlugin

const RICH_TEXT_EDITOR_SCENE := preload("uid://bxny7udoainw2")

var _dialog: AcceptDialog

func _enter_tree() -> void:
	RICH_TEXT_EDITOR_SCENE
	_dialog = RICH_TEXT_EDITOR_SCENE.instantiate() as AcceptDialog
	get_editor_interface().get_base_control().add_child(_dialog)
	_dialog.popup_centered_ratio(0.5)
	_dialog.popup_centered_clamped(Vector2(1500.0, 1400.0),0.8)

func _exit_tree() -> void:
	if _dialog:
		_dialog.queue_free()
		_dialog = null
