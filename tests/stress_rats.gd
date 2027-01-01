extends SceneTree

const RAT_SCENE: PackedScene = preload("res://scenes/cave_rat.tscn")
const CASES: Array[Dictionary] = [
	{"name": "single-file passage", "joe": Vector2i(8, 2), "rats": [Vector2i(12, 2), Vector2i(13, 2)]},
	{"name": "vertical approach", "joe": Vector2i(2, 8), "rats": [Vector2i(2, 9), Vector2i(2, 10)]},
	{"name": "open pursuit", "joe": Vector2i(10, 9), "rats": [Vector2i(12, 9), Vector2i(13, 9)]},
	{"name": "eight rats and moving target", "joe": Vector2i(10, 9), "rats": [Vector2i(12, 9), Vector2i(13, 9), Vector2i(12, 8), Vector2i(13, 8), Vector2i(12, 10), Vector2i(13, 10), Vector2i(10, 8), Vector2i(11, 10)]},
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for case_data in CASES:
		var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
		root.add_child(gameplay)
		gameplay._setup_level(1, preload("res://tests/fixtures/mechanics.tres"))
		# Keep the target alive while isolating long pursuit and crowd behavior.
		gameplay.invulnerable_seconds = 1000.0
		var terrain: CaveTerrain = gameplay.get_node("Terrain")
		var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
		var squad: RatSquad = gameplay.get_node("Rats")
		joe.position = terrain.map_to_local(case_data["joe"])
		var rat_nodes: Array[CaveRat] = []
		var pair_leader: CaveRat
		for i in range(case_data["rats"].size()):
			var cell: Vector2i = case_data["rats"][i]
			var rat: CaveRat
			if i < 2:
				rat = squad.get_child(i)
			else:
				rat = RAT_SCENE.instantiate()
				rat.configure(terrain, joe, cell, CaveRat.Tactic.DIRECT if i % 2 == 0 else CaveRat.Tactic.FLANK, i)
				squad.add_child(rat)
			rat.position = terrain.map_to_local(cell)
			rat.home_cell = cell
			rat.patrol_cell = cell + Vector2i.RIGHT
			rat.has_waypoint = false
			rat.plan_delay = 0.0
			if i % 2 == 0:
				pair_leader = rat
			else:
				rat.partner = pair_leader
			rat_nodes.append(rat)
		var initial_nearest: float = _nearest_distance(rat_nodes, joe)
		var minimum_separation: float = INF
		var progress: float = 0.0
		var previous_positions: Array[Vector2] = []
		for rat in rat_nodes:
			previous_positions.append(rat.position)
		for frame in range(300):
			if case_data["name"] == "eight rats and moving target" and frame % 75 == 0:
				joe.position = terrain.map_to_local([Vector2i(10, 9), Vector2i(9, 10), Vector2i(8, 10), Vector2i(10, 10)][int(frame / 75)])
			await physics_frame
			for i in range(rat_nodes.size()):
				var rat: CaveRat = rat_nodes[i]
				if frame >= 180:
					progress += rat.position.distance_to(previous_positions[i])
				previous_positions[i] = rat.position
				if terrain.navigation_grid.is_point_solid(terrain.local_to_map(rat.position)):
					_fail("%s: rat entered a wall" % case_data["name"])
					return
				for j in range(i + 1, rat_nodes.size()):
					var other: CaveRat = rat_nodes[j]
					minimum_separation = minf(minimum_separation, rat.position.distance_to(other.position))
					if minimum_separation < 35.5:
						_fail("%s: rats overlap (%.2f px)" % [case_data["name"], minimum_separation])
						return
					if rat.has_waypoint and other.has_waypoint and rat.waypoint_cell == other.waypoint_cell:
						_fail("%s: two rats reserved the same next cell" % case_data["name"])
						return
					if rat.state == CaveRat.State.CHASE and other.state == CaveRat.State.CHASE and rat.has_chase_goal and other.has_chase_goal and rat.chase_goal == other.chase_goal:
						_fail("%s: two rats selected the same chase goal" % case_data["name"])
						return
		var target_is_moving: bool = case_data["name"] == "eight rats and moving target"
		if (target_is_moving and (progress < 60.0 or _nearest_distance(rat_nodes, joe) > 90.0)) or (not target_is_moving and _nearest_distance(rat_nodes, joe) >= initial_nearest and _nearest_distance(rat_nodes, joe) > 65.0):
			print("diagnostic: ", case_data["name"], " progress=", progress, " nearest=", _nearest_distance(rat_nodes, joe), " initial=", initial_nearest)
			for rat in rat_nodes:
				print("  rat ", rat.agent_index, " ", rat.position, " state=", rat.state, " waypoint=", rat.waypoint_cell, " has=", rat.has_waypoint, " goal=", rat.chase_goal)
			_fail("%s: pursuit or congestion recovery stalled" % case_data["name"])
			return
		print("PASS: ", case_data["name"], " min separation=", snappedf(minimum_separation, 0.1), " movement=", snappedf(progress, 0.1))
		gameplay.free()
	# Let the audio mixer release the last pack's active streams before shutdown.
	await create_timer(0.35).timeout
	quit()


func _nearest_distance(rats: Array[CaveRat], joe: CharacterBody2D) -> float:
	var nearest: float = INF
	for rat in rats:
		nearest = minf(nearest, rat.global_position.distance_to(joe.global_position))
	return nearest


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
