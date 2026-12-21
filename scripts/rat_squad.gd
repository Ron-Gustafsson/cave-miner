class_name RatSquad
extends Node2D

signal rat_sound(chasing: bool)

var hiss_delay: float = 0.0


func update_chase_audio(delta: float) -> float:
	# Joe senses the closest threat, even when a different rat enters the beam.
	hiss_delay = maxf(0.0, hiss_delay - delta)
	var revealed: CaveRat
	var revealed_distance: float = INF
	var nearest_distance: float = INF
	for child in get_children():
		var rat: CaveRat = child
		if rat.state != CaveRat.State.CHASE:
			# Brief yielding in a crowded tunnel is still the same pursuit.
			rat.off_chase_seconds += delta
			if rat.off_chase_seconds >= 1.5:
				rat.hissed = false
			continue
		rat.off_chase_seconds = 0.0
		var distance: float = rat.global_position.distance_to(rat.player.global_position) / rat.settings.tile_size
		nearest_distance = minf(nearest_distance, distance)
		if rat.hissed or not rat.in_beam or not rat.is_visible_in_tree():
			continue
		if not rat.get_viewport_rect().has_point(rat.get_global_transform_with_canvas().origin):
			continue
		# Consume simultaneous reveals together so none queue up for later.
		rat.hissed = true
		if distance < revealed_distance:
			revealed_distance = distance
			revealed = rat
	if revealed != null and hiss_delay <= 0.0:
		revealed.hiss.play()
		rat_sound.emit(true)
		hiss_delay = revealed.hiss.stream.get_length() + 0.4
	return nearest_distance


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
