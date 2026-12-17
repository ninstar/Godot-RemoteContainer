extends Node


@onready var remote_container: RemoteContainer = %RemoteContainer
@onready var transform_mode: OptionButton = $Options/Box/TransformMode
@onready var global_coordinates: CheckButton = $Options/Box/GlobalCoordinates
@onready var update_size: CheckButton = $Options/Box/Size
@onready var update_position: CheckButton = $Options/Box/Position
@onready var update_rotation: CheckButton = $Options/Box/Rotation
@onready var update_scale: CheckButton = $Options/Box/Scale
@onready var update_pivot: CheckButton = $Options/Box/Pivot
@onready var options: Window = $Options


func _ready() -> void:
	transform_mode.item_selected.connect(func(index: int) -> void: remote_container.transform_mode = index as RemoteContainer.TransformMode)
	global_coordinates.toggled.connect(func(toggled_on: bool) -> void: remote_container.use_global_coordinates = toggled_on)
	update_size.toggled.connect(func(toggled_on: bool) -> void: remote_container.update_size = toggled_on)
	update_position.toggled.connect(func(toggled_on: bool) -> void: remote_container.update_position = toggled_on)
	update_rotation.toggled.connect(func(toggled_on: bool) -> void: remote_container.update_rotation = toggled_on)
	update_scale.toggled.connect(func(toggled_on: bool) -> void: remote_container.update_scale = toggled_on)
	update_pivot.toggled.connect(func(toggled_on: bool) -> void: remote_container.update_pivot_offset = toggled_on)
	
	transform_mode.select(remote_container.transform_mode)
	global_coordinates.set_pressed_no_signal(remote_container.use_global_coordinates)
	update_size.set_pressed_no_signal(remote_container.update_size)
	update_position.set_pressed_no_signal(remote_container.update_position)
	update_rotation.set_pressed_no_signal(remote_container.update_rotation)
	update_scale.set_pressed_no_signal(remote_container.update_scale)
	update_pivot.set_pressed_no_signal(remote_container.update_pivot_offset)


func _on_options_close_requested() -> void:
	options.popup_centered()


func _on_reset_pressed() -> void:
	var remote_node: Control = remote_container.get_node(remote_container.remote_path)
	
	if not is_instance_valid(remote_node):
		return
	
	remote_node.position = Vector2.ZERO
	remote_node.size = remote_node.custom_minimum_size
	remote_node.rotation = 0.0
	remote_node.scale = Vector2.ONE
	remote_node.pivot_offset = Vector2.ZERO

	remote_node.offset_transform_position = Vector2.ZERO
	remote_node.offset_transform_rotation = 0.0
	remote_node.offset_transform_scale = Vector2.ONE
	remote_node.offset_transform_pivot = Vector2.ZERO
