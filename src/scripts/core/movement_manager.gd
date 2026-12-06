extends Node
var selected_character: CharacterBody3D = null
var highlighted_tiles: Array[Vector2i] = []
var movement_speed: float = 5.0

func _ready() -> void:
	SelectionManager.selection_changed.connect(_on_selection_changed)


func _on_selection_changed(new_selection: Node3D) -> void:
	clear_movement_highlights()

	if new_selection is CharacterBody3D:
		selected_character = new_selection
		show_movement_highlights(selected_character)
	else:
		selected_character = null

func handle_destination_click(destination: StaticBody3D) -> void:
	if selected_character == null:
		return

	var route: Array[Vector2i] = get_movement_route(
		selected_character,
		destination
	)

	if route.is_empty():
		SelectionManager.clear_selection()
		return

	var route_cost: float = AStar.calculate_path_cost(route)

	selected_character.remaining_movement -= route_cost

	move_character(selected_character, route)

func get_movement_route(character: CharacterBody3D, destination: StaticBody3D)-> Array[Vector2i]:
	var start_id: int = AStar.grid_to_id[character.current_tile]
	var destination_id: int = AStar.grid_to_id[destination.coordinates]

	var route: Array[Vector2i] = AStar.shortest_path(start_id, destination_id)

	if route.is_empty():
		return []

	var route_cost: float = AStar.calculate_path_cost(route)

	if route_cost > character.remaining_movement:
		return []

	return route


func clear_movement_highlights() -> void:
	for tile_coords in highlighted_tiles:
		var tile: StaticBody3D = AStar.grid_tiles[tile_coords]
		tile.set_movable(false)

	highlighted_tiles.clear()

func show_movement_highlights(character: CharacterBody3D) -> void:
	clear_movement_highlights()

	var start_id: int = AStar.grid_to_id[character.current_tile]
	var reachable_tiles: Array[Vector2i] = AStar.get_reachable_tiles(
		start_id,
		character.remaining_movement
	)

	for tile_coords in reachable_tiles:
		if tile_coords == character.current_tile:
			continue

		var tile: StaticBody3D = AStar.grid_tiles[tile_coords]
		tile.set_movable(true)
		highlighted_tiles.append(tile_coords)

func move_character(character: CharacterBody3D, route: Array[Vector2i]) -> void:
	if route.size() < 2:
		return

	for i in range(1, route.size()):
		var tile_coords: Vector2i = route[i]
		var tile: StaticBody3D = AStar.grid_tiles[tile_coords]

		var distance: float = AStar.astar.get_point_position(
			AStar.grid_to_id[route[i - 1]]
		).distance_to(
			AStar.astar.get_point_position(
				AStar.grid_to_id[tile_coords]
			)
		)

		var duration: float = distance / movement_speed

		var tween: Tween = create_tween()
		tween.tween_property(
			character,
			"global_position",
			tile.global_position + Vector3.UP,
			duration
		)

		await tween.finished

		character.current_tile = tile_coords
		show_movement_highlights(character)
