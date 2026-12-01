extends StaticBody3D

@export var coordinates: Vector2i = Vector2i.ZERO

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var default_material: Material
var selected_material: StandardMaterial3D


func _ready() -> void:
	default_material = mesh_instance.material_override

	selected_material = StandardMaterial3D.new()
	selected_material.albedo_color = Color.YELLOW


func set_selected(selected: bool) -> void:
	if selected:
		mesh_instance.material_override = selected_material
	else:
		mesh_instance.material_override = default_material
