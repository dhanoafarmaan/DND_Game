
class_name CustomAStar
extends AStar2D


func get_movement_cost(from_id: int, to_id: int) -> float:
	var from_position: Vector2 = get_point_position(from_id)
	var to_position: Vector2 = get_point_position(to_id)

	var difference: Vector2 = (to_position - from_position).abs()

	if difference.x > 0.0 and difference.y > 0.0:
		return 10.0

	return 5.0


func _compute_cost(from_id: int, to_id: int) -> float:
	return get_movement_cost(from_id, to_id)


func _estimate_cost(from_id: int, end_id: int) -> float:
	var from_position: Vector2 = get_point_position(from_id)
	var end_position: Vector2 = get_point_position(end_id)

	var difference: Vector2 = (end_position - from_position).abs()

	return (difference.x + difference.y) * 5.0
