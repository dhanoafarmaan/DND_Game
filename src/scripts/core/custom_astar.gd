class_name CustomAStar
extends AStar2D

var tile_types: Dictionary = {}

func set_tile_type(point_id: int, tile_type: TileType) -> void:
	tile_types[point_id] = tile_type


func get_movement_cost(from_id: int, to_id: int) -> float:
	var to_tile_type: TileType = tile_types[to_id]

	if not to_tile_type.is_walkable:
		return INF

	var from_position: Vector2 = get_point_position(from_id)
	var to_position: Vector2 = get_point_position(to_id)

	var difference: Vector2 = (to_position - from_position).abs()

	var base_cost: float = 5.0

	if difference.x > 0.0 and difference.y > 0.0:
		base_cost = 10.0

	return base_cost * (to_tile_type.movement_cost / 5.0)



func _compute_cost(from_id: int, to_id: int) -> float:
	return get_movement_cost(from_id, to_id)


func _estimate_cost(from_id: int, end_id: int) -> float:
	var from_position: Vector2 = get_point_position(from_id)
	var end_position: Vector2 = get_point_position(end_id)

	var difference: Vector2 = (end_position - from_position).abs()

	return (difference.x + difference.y) * 5.0
