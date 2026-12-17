@tool
@icon("remote_container.svg")

class_name RemoteContainer extends Container


## RemoteContainer pushes its own transform and/or offset transform to another
## [Control] derived node in the scene.
##
## [b]RemoteContainer[/b] combines the functionality of [RemoteTransform2D]
## and [Container], it remotely updates another [b]Control[/b] node's size,
## position (in global or local coordinates), rotation, scale, pivot offset,
## minimum and/or maximum size.[br][br]
## It can use values from the base transform of the RemoteContainer,
## the custom offset transform or both. The input and output order of the
## values can be changed as well (transform to custom offset,
## custom offset to transform, etc...).


enum TransformMode {
	## Sets the remote node's transform to be the same as that
	## of the RemoteContainer.
	TRANSFORM_TO_TRANSFORM,
	## Sets the remote node's offset transform to be the same as that
	## of the RemoteContainer's transform.
	TRANSFORM_TO_OFFSET,
	## Sets the remote node's transform to be the same as that
	## of the RemoteContainer's offset transform.
	OFFSET_TO_TRANSFORM,
	## Sets the remote node's offfset transform to be the same as that
	## of the RemoteContainer.
	OFFSET_TO_OFFSET,
	## Set both the transform and offfset transform of the remote node
	## to be the same as that of the RemoteContainer.
	ONE_TO_ONE,
}


## The [NodePath] to the remote node, relative to the RemoteContainer's
## position in the scene.
@export_node_path("Control") var remote_path: NodePath = ^"": get = get_remote_path, set = set_remote_path

## The transform input from the [b]RemoteContainer[/b] and output to the remote node.[br][br]
## [b]Note:[/b] When using [enum TransformMode.TRANSFORM_TO_OFFSET],
## [enum TransformMode.OFFSET_TO_TRANSFORM],
## [enum TransformMode.OFFSET_TO_OFFSET],
## or [enum TransformMode.ONE_TO_ONE], make sure the
## [member Control.offset_transform_enabled] property on the remote node
## is set to [code]true[/code] so that the changes take effect.[br][br]
@export var transform_mode := TransformMode.TRANSFORM_TO_TRANSFORM: get = get_transform_mode, set = set_transform_mode

## If [code]true[/code], [member Control.global_position] is used for the
## coordinates of the remote node. Else, [member Control.position] is used.[br][br]
@export var use_global_coordinates: bool = true: get = get_use_global_coordinates, set = set_use_global_coordinates

@export_group("Update", "update_")

## If [code]true[/code], the remote node's size is updated.[br][br]
## [b]Note:[/b] The behavior of this property is not tied to how
## [member transform_mode] is set.
@export var update_size: bool = true: get = get_update_size, set = set_update_size

## If [code]true[/code], the remote node's position is updated.
@export var update_position: bool = true: get = get_update_position, set = set_update_position

## If [code]true[/code], the remote node's position ratio is updated.[br][br]
## [b]Note:[/b] The behavior of this property is not tied to how
## [member transform_mode] or [member use_global_coordianes] is set
## and will only be applied to the [member Control.offset_transform_position_ratio]
## property of the remote node.
@export var update_position_ratio: bool = true: get = get_update_position_ratio, set = set_update_position_ratio

## If [code]true[/code], the remote node's rotation is updated.
@export var update_rotation: bool = true: get = get_update_rotation, set = set_update_rotation

## If [code]true[/code], the remote node's scale is updated.
@export var update_scale: bool = true: get = get_update_scale, set = set_update_scale

## If [code]true[/code], the remote node's pivot offset is updated.
@export var update_pivot_offset: bool = true: get = get_update_pivot_offset, set = set_update_pivot_offset

## If [code]true[/code], the remote node's pivot offset ratio is updated.[br][br]
@export var update_pivot_ratio: bool = true: get = get_update_pivot_ratio, set = set_update_pivot_ratio

## If [code]true[/code], the remote node's custom minimum size is updated.[br][br]
## [b]Note:[/b] The behavior of this property is not tied to how
## [member transform_mode] is set.
@export var update_custom_minimum_size: bool = false: get = get_update_custom_minimum_size, set = set_update_custom_minimum_size

## If [code]true[/code], the remote node's custom maximum size is updated.[br][br]
## [b]Note:[/b] The behavior of this property is not tied to how
## [member transform_mode] is set.
@export var update_custom_maximum_size: bool = false: get = get_update_custom_maximum_size, set = set_update_custom_maximum_size


var __remote_node: Control


## [b]RemoteContainer[/b] caches the remote node. It may not notice if the
## remote node disappears; [method force_update_cache] forces it to update
## the cache again.
func force_update_cache() -> void:
	__remote_node = get_node_or_null(remote_path) as Control


#region Virtual methods

func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		# Notify changes made to the transform of this node
		set_notify_transform(true)
		set_notify_local_transform(true)
	elif(
			what == NOTIFICATION_DRAW
			or what == NOTIFICATION_TRANSFORM_CHANGED
			or what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED
	):
		# Return if there is no valid target
		if not is_instance_valid(__remote_node) or __remote_node == self:
			return
		
		# Update properties of the target node
		if update_custom_minimum_size:
			__remote_node.custom_minimum_size = custom_minimum_size
		
		if update_custom_maximum_size:
			__remote_node.custom_maximum_size = custom_maximum_size
		
		if update_size:
			__remote_node.size = size
		
		if update_position:
			if use_global_coordinates:
				match transform_mode:
					TransformMode.TRANSFORM_TO_TRANSFORM:
						__remote_node.global_position = global_position
					TransformMode.TRANSFORM_TO_OFFSET:
						__remote_node.offset_transform_position = global_position
					TransformMode.OFFSET_TO_TRANSFORM:
						__remote_node.global_position = offset_transform_position
					TransformMode.OFFSET_TO_OFFSET:
						__remote_node.offset_transform_position = offset_transform_position
					TransformMode.ONE_TO_ONE:
						__remote_node.global_position = global_position
						__remote_node.offset_transform_position = offset_transform_position
			else:
				match transform_mode:
					TransformMode.TRANSFORM_TO_TRANSFORM:
						__remote_node.position = position
					TransformMode.TRANSFORM_TO_OFFSET:
						__remote_node.offset_transform_position = position
					TransformMode.OFFSET_TO_TRANSFORM:
						__remote_node.position = offset_transform_position
					TransformMode.OFFSET_TO_OFFSET:
						__remote_node.offset_transform_position = offset_transform_position
					TransformMode.ONE_TO_ONE:
						__remote_node.position = position
						__remote_node.offset_transform_position = offset_transform_position
		
		if update_position_ratio:
			__remote_node.offset_transform_position_ratio = offset_transform_position_ratio
		
		if update_rotation:
			match transform_mode:
				TransformMode.TRANSFORM_TO_TRANSFORM:
					__remote_node.rotation = rotation
				TransformMode.TRANSFORM_TO_OFFSET:
					__remote_node.offset_transform_rotation = rotation
				TransformMode.OFFSET_TO_TRANSFORM:
					__remote_node.rotation = offset_transform_rotation
				TransformMode.OFFSET_TO_OFFSET:
					__remote_node.offset_transform_rotation = offset_transform_rotation
				TransformMode.ONE_TO_ONE:
					__remote_node.rotation = rotation
					__remote_node.offset_transform_rotation = offset_transform_rotation

		if update_scale:
			match transform_mode:
				TransformMode.TRANSFORM_TO_TRANSFORM:
					__remote_node.scale = scale
				TransformMode.TRANSFORM_TO_OFFSET:
					__remote_node.offset_transform_scale = scale
				TransformMode.OFFSET_TO_TRANSFORM:
					__remote_node.scale = offset_transform_scale
				TransformMode.OFFSET_TO_OFFSET:
					__remote_node.offset_transform_scale = offset_transform_scale
				TransformMode.ONE_TO_ONE:
					__remote_node.scale = scale
					__remote_node.offset_transform_scale = offset_transform_scale
		
		if update_pivot_offset:
			match transform_mode:
				TransformMode.TRANSFORM_TO_TRANSFORM:
					__remote_node.pivot_offset = pivot_offset
				TransformMode.TRANSFORM_TO_OFFSET:
					__remote_node.offset_transform_pivot = pivot_offset
				TransformMode.OFFSET_TO_TRANSFORM:
					__remote_node.pivot_offset = offset_transform_pivot
				TransformMode.OFFSET_TO_OFFSET:
					__remote_node.offset_transform_pivot = offset_transform_pivot
				TransformMode.ONE_TO_ONE:
					__remote_node.pivot_offset = pivot_offset
					__remote_node.offset_transform_pivot = offset_transform_pivot
	
		if update_pivot_ratio:
			match transform_mode:
				TransformMode.TRANSFORM_TO_TRANSFORM:
					__remote_node.pivot_offset_ratio = pivot_offset_ratio
				TransformMode.TRANSFORM_TO_OFFSET:
					__remote_node.offset_transform_pivot_ratio = pivot_offset_ratio
				TransformMode.OFFSET_TO_TRANSFORM:
					__remote_node.pivot_offset_ratio = offset_transform_pivot_ratio
				TransformMode.OFFSET_TO_OFFSET:
					__remote_node.offset_transform_pivot_ratio = offset_transform_pivot_ratio
				TransformMode.ONE_TO_ONE:
					__remote_node.pivot_offset_ratio = pivot_offset_ratio
					__remote_node.offset_transform_pivot_ratio = offset_transform_pivot_ratio
	
	elif what == NOTIFICATION_PRE_SORT_CHILDREN:
		
		# Apply size flags to child Control nodes
		for child: Node in get_children():
			if child is Control:
				var control := child as Control
				
				# Skip if Control is top level
				if not control.is_visible_in_tree() or control.top_level:
					continue
				fit_child_in_rect(control, Rect2(Vector2.ZERO, size))

#endregion
#region Getters & Setters

# Getters

func get_remote_path() -> NodePath:
	return remote_path


func get_transform_mode() -> TransformMode:
	return transform_mode


func get_use_global_coordinates() -> bool:
	return use_global_coordinates


func get_update_size() -> bool:
	return update_size


func get_update_position() -> bool:
	return update_position


func get_update_position_ratio() -> bool:
	return update_position_ratio


func get_update_rotation() -> bool:
	return update_rotation


func get_update_scale() -> bool:
	return update_scale


func get_update_pivot_offset() -> bool:
	return update_pivot_offset


func get_update_pivot_ratio() -> bool:
	return update_pivot_ratio


func get_update_custom_minimum_size() -> bool:
	return update_custom_minimum_size


func get_update_custom_maximum_size() -> bool:
	return update_custom_maximum_size

# Setters

func set_transform_mode(value: TransformMode) -> void:
	transform_mode = value
	queue_redraw()


func set_use_global_coordinates(value: bool) -> void:
	use_global_coordinates = value
	queue_redraw()


func set_remote_path(value: NodePath) -> void:
	remote_path = value
	if not is_node_ready():
		await ready
	force_update_cache()
	queue_redraw()


func set_update_size(value: bool) -> void:
	update_size = value
	queue_redraw()


func set_update_position(value: bool) -> void:
	update_position = value
	queue_redraw()


func set_update_position_ratio(value: bool) -> void:
	update_position_ratio = value
	queue_redraw()


func set_update_rotation(value: bool) -> void:
	update_rotation = value
	queue_redraw()


func set_update_scale(value: bool) -> void:
	update_scale = value
	queue_redraw()


func set_update_pivot_offset(value: bool) -> void:
	update_pivot_offset = value
	queue_redraw()


func set_update_pivot_ratio(value: bool) -> void:
	update_pivot_ratio = value
	queue_redraw()


func set_update_custom_minimum_size(value: bool) -> void:
	update_custom_minimum_size = value
	queue_redraw()


func set_update_custom_maximum_size(value: bool) -> void:
	update_custom_maximum_size = value
	queue_redraw()

#endregion
