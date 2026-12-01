
extends StaticBody3D

@export var coordinates: Vector2i = Vector2i.ZERO


func _ready() -> void:
	print("Square tile initialized at: ", coordinates)
