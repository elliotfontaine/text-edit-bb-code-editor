@tool
extends HBoxContainer

signal tag_requested(item: TagItems)
signal single_value_tag_requested(item: TagItems, value: String)
signal complex_tag_requested(item: TagItems, options: Dictionary[String, String])

const CONSTANTS := preload("uid://bptxjeut4j41a")
const TagItems := CONSTANTS.TagItems
const TagEditorType := CONSTANTS.TagEditorType
const TAG_DATA: Dictionary[TagItems, Dictionary] = CONSTANTS.TAG_DATA

@onready var toolbar_spacer: Control = %ToolbarSpacer
@onready var more_tools_button: MenuButton = %MoreToolsButton


func _ready() -> void:
	if not Engine.is_editor_hint() or EditorInterface.get_edited_scene_root() == self:
		return
	
	more_tools_button.get_popup().index_pressed.connect(_on_more_tools_index_pressed)


func update_theme() -> void:
	for node: Control in get_children():
		if node is Button:
			node.theme_type_variation = &"FlatMenuButton"


func set_spacer_width(width: float) -> void:
	toolbar_spacer.custom_minimum_size.x = width


func add_toolbar_button(item: TagItems, button: Button = null) -> void:
	var tag_data = TAG_DATA.get(item)
	if not tag_data:
		return

	if not button:
		button = Button.new()
		add_child(button)
		move_child(more_tools_button, get_child_count() - 1)

	button.tooltip_text = tag_data.get(&"name", "") + str(" [", tag_data[&"tag"], "]")
	button.icon = tag_data.get(&"icon")
	if not button.icon:
		button.icon = get_theme_icon(
			tag_data.get(&"editor_icon_name", &""),
			&"EditorIcons",
		)

	if not button.icon:
		button.text = tag_data.get(&"name", "?")
	var key: Key = tag_data.get(&"default_shortcut", KEY_NONE)
	if key:
		var shortcut := Shortcut.new()
		var key_event := InputEventKey.new()
		key_event.keycode = key
		key_event.command_or_control_autoremap = tag_data.get(
			&"cmd_or_ctrl_autoremap",
			false,
		)
		shortcut.events.append(key_event)
		button.shortcut = shortcut
		button.shortcut_context = self

	match tag_data.get(&"editor_type"):
		TagEditorType.OPTIONS:
			button.pressed.connect(_open_complex_tag_dialog.bind(item))
		TagEditorType.COLOR_PICKER:
			var color_picker_button := _add_twin_color_picker_button(button)
			button.pressed.connect(
				func() -> void:
					button.hide()
					color_picker_button.show()
					# deferred for the color_picker_button.position to be updated
					call_deferred(&"_popup_color_picker", color_picker_button)
			)
			color_picker_button.popup_closed.connect(
				func() -> void:
					color_picker_button.hide()
					button.show()
					if not Input.is_action_just_pressed(&"ui_cancel"):
						var color_code := "#" + color_picker_button.color.to_html()
						single_value_tag_requested.emit(item, color_code)
			)
		TagEditorType.NONE:
			button.pressed.connect(tag_requested.emit.bind(item))
		_:
			button.pressed.connect(tag_requested.emit.bind(item))


## [param callback_data] must be a array with 2 elements: [ callback (StringName), parameters(Array) ]
## See [method _on_more_tools_index_pressed]
func add_more_tools_menu_item(tag_item: TagItems) -> void:
	var popup := more_tools_button.get_popup()
	var tag_data := TAG_DATA[tag_item]
	var menu_item_idx := popup.item_count

	popup.add_item(tag_data.get(&"name") + str(" [", tag_data[&"tag"], "]"), tag_item)

	var callback: Callable
	match tag_data.get(&"editor_type"):
		TagEditorType.OPTIONS:
			callback = _open_complex_tag_dialog.bind(tag_item)
		TagEditorType.NONE:
			callback = tag_requested.emit.bind(tag_item)
		_:
			callback = tag_requested.emit.bind(tag_item)

	var icon = tag_data.get(&"icon")
	if not icon and tag_data.has(&"editor_icon_name"):
		icon = get_theme_icon(tag_data.get(&"editor_icon_name"), &"EditorIcons")

	popup.set_item_metadata(menu_item_idx, callback)
	if icon:
		popup.set_item_icon(menu_item_idx, icon)


func add_toolbar_vsep():
	add_child(VSeparator.new())


func _add_twin_color_picker_button(toolbar_button: Button) -> ColorPickerButton:
	var color_picker_button := ColorPickerButton.new()
	color_picker_button.icon = toolbar_button.icon # these 2 lines are used
	color_picker_button.text = toolbar_button.text # to give it a size
	toolbar_button.add_sibling(color_picker_button)
	color_picker_button.force_update_transform()
	color_picker_button.hide()
	return color_picker_button


func _popup_color_picker(color_picker_button: ColorPickerButton) -> void:
	var popup := color_picker_button.get_popup()
	var picker := color_picker_button.get_picker()
	var minsize := popup.get_contents_minimum_size()
	var viewport_height := color_picker_button.get_viewport_rect().size.y

	popup.reset_size()

	var btn_pos := color_picker_button.get_global_position()
	var btn_size := color_picker_button.get_size()
	var show_above := (btn_pos.y + btn_size.y + minsize.y > viewport_height) and (btn_pos.y * 2.0 + btn_size.y > viewport_height)

	var h_offset := (btn_size.x - minsize.x) / 2.0
	var v_offset := -minsize.y if show_above else btn_size.y
	popup.set_position(color_picker_button.get_screen_position() + Vector2(h_offset, v_offset))
	popup.popup()

	if not picker.is_hex_visible() and picker.get_picker_shape() != ColorPicker.PickerShapeType.SHAPE_NONE:
		pass
		#picker.set_focus_on_picker_shape.call_deferred()
	elif DisplayServer.has_hardware_keyboard():
		pass
		#var line_edit: LineEdit = CONSTANTS.find_node_by_pattern(picker, {"type": "LineEdit"})
		#if line_edit:
		#line_edit.grab_focus()


func _open_complex_tag_dialog(item: TagItems) -> void:
	var tag_data: Dictionary = TAG_DATA[item]
	var tag: String = tag_data[&"tag"]
	var tag_name: String = tag_data[&"name"]
	var options: Array = tag_data[&"options"]
	var placeholders: Dictionary = tag_data.get(&"option_placeholders", { })
	var tooltips: Dictionary = tag_data.get(&"option_tooltips", { })

	var dialog := ConfirmationDialog.new()
	dialog.title = "Insert %s Tag" % (tag_name if tag_name else str("[", tag, "]"))

	var grid := GridContainer.new()
	grid.columns = 2
	dialog.add_child(grid)

	var line_edits: Dictionary[String, LineEdit] = { }
	for option in options:
		var label := Label.new()
		label.text = option
		label.tooltip_text = tooltips.get(option, "")
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var line_edit := LineEdit.new()
		line_edit.placeholder_text = placeholders.get(option, "")
		line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(label)
		grid.add_child(line_edit)
		line_edits[option] = line_edit

	add_child(dialog)
	dialog.confirmed.connect(
		func() -> void:
			var filled_options: Dictionary[String, String] = { }
			for option in line_edits:
				var value: String = line_edits[option].text.strip_edges()
				if not value.is_empty():
					filled_options[option] = value
			complex_tag_requested.emit(item, filled_options)
			dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()


func _on_more_tools_index_pressed(index: int) -> void:
	var callback: Callable = more_tools_button.get_popup().get_item_metadata(index)
	callback.call()
