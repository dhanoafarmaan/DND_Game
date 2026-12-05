extends Node3D

@export var columns: int = 10
@export var rows: int = 10
@export var tile_spacing: float = 1.05

@export var tile_scene: PackedScene


func _ready() -> void:
	generate_grid()


func generate_grid() -> void:
	for x in range(columns):
		for z in range(rows):
			var tile = tile_scene.instantiate()

			tile.coordinates = Vector2i(x, z)

			tile.position = Vector3(
				x * tile_spacing,
				0.0,
				z * tile_spacing
			)

			add_child(tile)
			AStar.register_tile(tile)
	
	AStar.connect_neighbours()
