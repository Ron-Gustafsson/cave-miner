class_name RatSquad
extends Node2D


func occupied_cells(requester: CaveRat) -> Array[Vector2i]:
	var occupied: Array[Vector2i] = []
	for child in get_children():
		var rat: CaveRat = child
		if rat == requester or rat.state == CaveRat.State.DEAD:
			continue
		var current: Vector2i = requester.world_to_cell(rat.global_position)
		if not occupied.has(current):
			occupied.append(current)
		if rat.has_waypoint:
			if not occupied.has(rat.departure_cell):
				occupied.append(rat.departure_cell)
			if not occupied.has(rat.waypoint_cell):
				occupied.append(rat.waypoint_cell)
	return occupied


func goal_taken(requester: CaveRat, cell: Vector2i) -> bool:
	for child in get_children():
		var rat: CaveRat = child
		if rat != requester and rat.state == CaveRat.State.CHASE and rat.has_chase_goal and rat.chase_goal == cell:
			return true
	return false
