extends Node

signal selection_changed(new_selection: Node3D)

var selected_object: Node3D = null
var camera: Camera3D


func select_object(object: Node3D) -> void:
	if selected_object == object:
		return

	if selected_object != null:
		if selected_object.has_method("set_selected"):
			selected_object.set_selected(false)

	selected_object = object

	if selected_object.has_method("set_selected"):
		selected_object.set_selected(true)

	selection_changed.emit(selected_object)


func clear_selection() -> void:
	if selected_object == null:
		return

	if selected_object.has_method("set_selected"):
		selected_object.set_selected(false)

	selected_object = null
	selection_changed.emit(null)


func get_selection_type(object: Node) -> String:
	if object.is_in_group("selectable_entity"):
		return "entity"

	if object.is_in_group("selectable_interactable"):
		return "interactable"

	if object.is_in_group("selectable_tile"):
		return "tile"

	return "unknown"


func get_object_under_mouse() -> Node3D:
	if camera == null:
		return null

	var mouse_position = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_position)
	var ray_direction = camera.project_ray_normal(mouse_position)

	var ray_end = ray_origin + ray_direction * 1000.0

	var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_end
	)

	var result = camera.get_world_3d().direct_space_state.intersect_ray(query)

	if result.is_empty():
		return null

	return result["collider"] as Node3D


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var object: Node3D = get_object_under_mouse()

			if selected_object is CharacterBody3D:
				if object != null and object.is_in_group("selectable_tile"):
					MovementManager.handle_destination_click(object)
					return

			handle_selection()


func handle_selection() -> void:
	var object = get_object_under_mouse()

	if object == null:
		clear_selection()
		return

	var selection_type = get_selection_type(object)

	if selection_type == "unknown":
		clear_selection()
		return

	select_object(object)

	print("Selected: ", selection_type)
