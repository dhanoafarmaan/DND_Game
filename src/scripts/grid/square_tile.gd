
extends StaticBody3D

@export var tile_type: TileType

@export var coordinates: Vector2i = Vector2i.ZERO

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var default_material: Material
var selected_material: StandardMaterial3D
var movement_material: StandardMaterial3D

var is_selected: bool = false
var is_movable: bool = false


func _ready() -> void:
	default_material = mesh_instance.material_override

	selected_material = StandardMaterial3D.new()
	selected_material.albedo_color = Color.YELLOW

	movement_material = StandardMaterial3D.new()
	movement_material.albedo_color = Color.CORNFLOWER_BLUE


func set_selected(selected: bool) -> void:
	is_selected = selected
	update_highlight()


func set_movable(movable: bool) -> void:
	is_movable = movable
	update_highlight()


func update_highlight() -> void:
	if is_selected:
		mesh_instance.material_override = selected_material
	elif is_movable:
		mesh_instance.material_override = movement_material
	else:
		mesh_instance.material_override = default_material
