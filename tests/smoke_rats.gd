extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var rats: Node2D = gameplay.get_node("Rats")
	if rats.get_child_count() != 0:
		_fail("The first level must not have enemies.")
		return
	gameplay._setup_level(1, preload("res://tests/fixtures/mechanics.tres"))
	if rats.get_child_count() != 2:
		_fail("The test arena must spawn two rats.")
		return
	var rat: CaveRat = rats.get_child(0)
	var second_rat: CaveRat = rats.get_child(1)
	if rat.tactic != CaveRat.Tactic.DIRECT or second_rat.tactic != CaveRat.Tactic.FLANK or second_rat.partner != rat:
		_fail("Rats must have distinct direct and flank tactics.")
		return
	if rat.collision_mask & 4 == 0 or second_rat.collision_mask & 4 == 0:
		_fail("Rats must physically collide with other rats.")
		return
	var blocked_cell: Vector2i = Vector2i(11, 8)
	var start_cell: Vector2i = Vector2i(10, 8)
	var end_cell: Vector2i = Vector2i(12, 8)
	var old_path: Array[Vector2i] = terrain.open_path(start_cell, end_cell)
	if not terrain.navigation_grid.is_point_solid(blocked_cell) or old_path.has(blocked_cell):
		_fail("Rats must treat Dirt as blocked.")
		return
	terrain.advance_drilling(blocked_cell, terrain.settings.drill_duration_seconds)
	var new_path: Array[Vector2i] = terrain.open_path(start_cell, end_cell)
	if terrain.navigation_grid.is_point_solid(blocked_cell) or not new_path.has(blocked_cell) or new_path.size() >= old_path.size():
		_fail("Drilling must open a shorter route for the rats immediately.")
		return
	joe.position = terrain.map_to_local(Vector2i(9, 4))
	for frame in range(25):
		await physics_frame
	if second_rat.state == CaveRat.State.CHASE:
		_fail("A Cave Rat must not spot Joe through Rock.")
		return
	joe.position = terrain.map_to_local(Vector2i(2, 2))
	var patrol_start: Vector2 = rat.position
	var patrol_min_x: float = rat.position.x
	var patrol_max_x: float = rat.position.x
	var idle_seen: bool = false
	for frame in range(180):
		await physics_frame
		patrol_min_x = minf(patrol_min_x, rat.position.x)
		patrol_max_x = maxf(patrol_max_x, rat.position.x)
		idle_seen = idle_seen or rat.state == CaveRat.State.IDLE
	if patrol_max_x - patrol_min_x < 90.0 or not idle_seen:
		print("patrol diagnostic: ", patrol_start, " min=", patrol_min_x, " max=", patrol_max_x, " idle=", idle_seen, " end=", rat.position, " state=", rat.state, " goal=", rat.chase_goal)
		_fail("A distant Cave Rat must cross its patrol route and pause at an endpoint.")
		return
	joe.position = terrain.map_to_local(Vector2i(10, 9))
	var original_distance: float = rat.position.distance_to(joe.position)
	for frame in range(120):
		await physics_frame
		var rat_cell: Vector2i = terrain.local_to_map(rat.position)
		if terrain.navigation_grid.is_point_solid(rat_cell):
			_fail("A Cave Rat must not enter Rock or Dirt.")
			return
	if rat.state != CaveRat.State.CHASE or rat.position.distance_to(joe.position) > 20.0 or original_distance <= 20.0:
		_fail("A nearby Cave Rat must chase Joe through open cells.")
		return
	rat.position = terrain.map_to_local(Vector2i(12, 9))
	second_rat.position = terrain.map_to_local(Vector2i(11, 9))
	rat.velocity = Vector2.ZERO
	second_rat.velocity = Vector2.ZERO
	rat.has_waypoint = false
	second_rat.has_waypoint = false
	joe.position = terrain.map_to_local(Vector2i(10, 9))
	for chase_rat in [rat, second_rat]:
		chase_rat.state = CaveRat.State.CHASE
		chase_rat.last_seen_cell = Vector2i(10, 9)
		chase_rat.has_chase_goal = false
		chase_rat.plan_delay = 0.0
		chase_rat.path.clear()
	rat._choose_waypoint()
	second_rat._choose_waypoint()
	if rat.path.back() != Vector2i(10, 9) or second_rat.path.back() != Vector2i(9, 9) or second_rat.path.has(Vector2i(10, 9)):
		print("chase diagnostic: direct=", rat.path, " flank=", second_rat.path, " state=", rat.state, ",", second_rat.state, " position=", rat.position, ",", second_rat.position)
		_fail("The flanker must route around Joe toward his far side.")
		return
	var closest_distance: float = rat.global_position.distance_to(second_rat.global_position)
	for frame in range(180):
		await physics_frame
		closest_distance = minf(closest_distance, rat.global_position.distance_to(second_rat.global_position))
	if closest_distance < 35.5:
		_fail("Rats must remain physically separate while pursuing Joe.")
		return
	if rat.position.distance_to(joe.position) > 25.0 or second_rat.position.distance_to(terrain.map_to_local(Vector2i(9, 9))) > 25.0:
		_fail("Both pursuit tactics must make progress toward their different targets.")
		return
	joe.position = terrain.map_to_local(Vector2i(2, 2))
	for frame in range(80):
		await physics_frame
		if rat.last_seen_cell != Vector2i(10, 9) or second_rat.last_seen_cell != Vector2i(10, 9):
			_fail("A partner must not relay Joe's hidden position.")
			return
	if rat.state != CaveRat.State.CHASE or rat.search_left <= 0.0:
		_fail("The rat must search locally after reaching the last sighting.")
		return
	for frame in range(245):
		await physics_frame
	if rat.state == CaveRat.State.CHASE or second_rat.state == CaveRat.State.CHASE:
		_fail("Rats must eventually abandon a lost trail.")
		return
	gameplay._load_level(1)
	rat = rats.get_child(0)
	rat.position = terrain.map_to_local(Vector2i(25, 19))
	rat.state = CaveRat.State.CHASE
	rat.last_seen_cell = Vector2i(25, 19)
	rat.seen_direction = Vector2i.DOWN
	rat.memory_left = rat.settings.rat_memory_seconds
	for frame in range(ceili(rat.settings.rat_search_seconds * Engine.physics_ticks_per_second) + 10):
		await physics_frame
	if rat.search_route.size() < 5 or rat.home_cell == Vector2i(29, 11) or rat.patrol_cell == rat.home_cell:
		_fail("The rat must explore beyond three cells and patrol the lost trail.")
		return
	joe.position = terrain.map_to_local(Vector2i(28, 22))
	for frame in range(180):
		await physics_frame
		if rat.state == CaveRat.State.CHASE:
			break
	if rat.state != CaveRat.State.CHASE or not rat.search_route.is_empty():
		_fail("The same rat must be able to spot Joe again on the return route.")
		return
	gameplay._load_level(2)
	rat = rats.get_child(0)
	second_rat = rats.get_child(1)
	rat.state = CaveRat.State.CHASE
	second_rat.sees_joe = true
	second_rat.last_seen_cell = Vector2i(21, 14)
	second_rat.seen_direction = Vector2i.RIGHT
	var intercept: Array[Vector2i] = second_rat._chase_path(Vector2i(24, 13), [])
	if intercept.is_empty() or intercept.back() != Vector2i(24, 14):
		_fail("The flanker must cut off a reachable junction ahead of Joe.")
		return
	var follow: Array[Vector2i] = second_rat._chase_path(Vector2i(19, 14), [])
	if follow.is_empty() or follow.back() != second_rat.last_seen_cell:
		_fail("A late flanker must follow instead of taking a losing detour.")
		return
	gameplay.queue_free()
	for frame in range(20):
		await physics_frame
	print("PASS: distinct tactics, rat separation, patrol, line of sight, opened route")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
