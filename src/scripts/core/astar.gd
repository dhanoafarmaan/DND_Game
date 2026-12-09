extends Node
	
var astar: CustomAStar = CustomAStar.new()
var grid_tiles: Dictionary = {} # Maps Vector2i coords -> Tile object
var grid_to_id: Dictionary = {} # Maps Vector2i coords -> AStar integer ID
var id_to_grid: Dictionary = {} # AStar integer ID -> Vector2i coords
var neighbour_directions: Array[Vector2i] = [
	Vector2i(-1, -1),
	Vector2i(0, -1),
	Vector2i(1, -1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
	Vector2i(-1, 1),
	Vector2i(0, 1),
	Vector2i(1, 1)
]

func register_tile(tile: StaticBody3D) -> void:
	# 1. Grab the variable directly from the tile's script
	var tile_coords: Vector2i = tile.coordinates
	
	# 2. Get a unique ID from AStar
	var unique_id: int = astar.get_available_point_id()
	
	# 3. Add the tile's custom coords to AStar (cast to Vector2)
	astar.add_point(unique_id, Vector2(tile_coords))
	
	astar.set_tile_type(unique_id, tile.tile_type)
	astar.set_point_disabled(unique_id, not tile.tile_type.is_walkable)
	
	# 4. Save references so you can look up the tile by its coords later
	grid_tiles[tile_coords] = tile
	grid_to_id[tile_coords] = unique_id
	id_to_grid[unique_id] = tile_coords

func connect_neighbours() -> void:
	for tile_coords in grid_to_id:
		var current_id: int = grid_to_id[tile_coords]

		for direction in neighbour_directions:
			var neighbour_coords: Vector2i = tile_coords + direction

			if not grid_to_id.has(neighbour_coords):
				continue

			var neighbour_id: int = grid_to_id[neighbour_coords]

			if not astar.are_points_connected(current_id, neighbour_id):
				astar.connect_points(current_id, neighbour_id, true)

func shortest_path(start_id: int, end_id: int) -> Array[Vector2i]:
	var route: Array[Vector2i] = []

	if not astar.has_point(start_id) or not astar.has_point(end_id):
		return route

	var path = astar.get_id_path(start_id, end_id)

	if path.is_empty():
		return route

	for tile_id in path:
		route.append(id_to_grid[tile_id])

	return route
	
func calculate_path_cost(route: Array[Vector2i]) -> float:
	var total_cost: float = 0.0

	if route.is_empty():
		return -1.0

	for i in range(route.size() - 1):
		var current_id: int = grid_to_id[route[i]]
		var next_id: int = grid_to_id[route[i + 1]]

		total_cost += astar.get_movement_cost(current_id, next_id)

	return total_cost


func get_reachable_tiles(start_id: int, max_cost: float) -> Array[Vector2i]:
	var reachable_tiles: Array[Vector2i] = []

	var distances: Dictionary = {start_id: 0.0}
	var visited: Dictionary = {}

	while true:
		var current_id: int = -1
		var current_cost: float = INF

		# Find the unvisited point with the lowest known cost.
		for point_id in distances:
			if visited.has(point_id):
				continue

			if distances[point_id] < current_cost:
				current_id = point_id
				current_cost = distances[point_id]

		# No more reachable points.
		if current_id == -1:
			break

		# All remaining points are too expensive.
		if current_cost > max_cost:
			break

		visited[current_id] = true
		reachable_tiles.append(id_to_grid[current_id])

		# Explore connected neighbours.
		for neighbour_id in astar.get_point_connections(current_id):
			if visited.has(neighbour_id):
				continue

			if astar.is_point_disabled(neighbour_id):
				continue

			var new_cost: float = current_cost + astar.get_movement_cost(current_id, neighbour_id)

			if new_cost > max_cost:
				continue

			if not distances.has(neighbour_id) or new_cost < distances[neighbour_id]:
				distances[neighbour_id] = new_cost

	return reachable_tiles
