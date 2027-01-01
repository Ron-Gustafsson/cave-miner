extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame

	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var drill_sound: AudioStreamPlayer = joe.get_node("DrillSound")
	var drill_stream: AudioStreamWAV = drill_sound.stream
	if drill_stream == null or drill_stream.data.is_empty() or drill_stream.loop_mode != AudioStreamWAV.LOOP_FORWARD or drill_stream.loop_end <= drill_stream.loop_begin:
		_fail("The drill sound must load a non-empty waveform with a valid loop range.")
		return
	var dirt_cell: Vector2i = Vector2i(7, 3)
	var rock_cell: Vector2i = Vector2i(1, 3)
	if not terrain.is_dirt(dirt_cell) or not terrain.is_rock(rock_cell):
		_fail("The test map must contain Dirt and Rock at the expected cells.")
		return
	var dirt_tile: TileData = terrain.get_cell_tile_data(dirt_cell)
	if dirt_tile.get_occluder(0) == null or dirt_tile.get_collision_polygons_count(0) != 1:
		_fail("Dirt must block light and movement before drilling.")
		return

	var removed_count: Array[int] = [0]
	terrain.tile_removed.connect(func(_cell: Vector2i) -> void: removed_count[0] += 1)
	joe.position = terrain.map_to_local(dirt_cell + Vector2i.LEFT)
	Input.action_press("ui_right")
	for frame in range(90):
		await physics_frame
		if terrain.drill_progress.has(dirt_cell):
			break
	Input.action_release("ui_right")
	if not terrain.drill_progress.has(dirt_cell) or not terrain.is_dirt(dirt_cell):
		_fail("Moving into Dirt must start automatic drilling.")
		return
	if not joe.drilling or joe.drilling_fraction <= 0.0 or not drill_sound.playing:
		_fail("Drilling must show progress and play its sound while active.")
		return

	var partial_progress: float = terrain.drill_progress[dirt_cell]
	for frame in range(5):
		await physics_frame
	if not is_equal_approx(terrain.drill_progress[dirt_cell], partial_progress):
		_fail("Stopped drilling must retain its progress without continuing.")
		return
	if joe.drilling or joe.drilling_fraction != 0.0 or drill_sound.playing:
		_fail("The drill feedback must stop when movement stops.")
		return
	if joe.drill_burst_seconds > 0.0:
		_fail("Stopping a partial dig must not trigger the completion burst.")
		return

	Input.action_press("ui_right")
	for frame in range(90):
		await physics_frame
		if not terrain.is_dirt(dirt_cell):
			break
	Input.action_release("ui_right")
	if terrain.is_dirt(dirt_cell) or terrain.drill_progress.has(dirt_cell) or removed_count[0] != 1:
		_fail("Completed drilling must remove Dirt exactly once.")
		return
	if joe.drill_burst_seconds <= 0.0 or joe.drill_burst_position.distance_to(terrain.to_global(terrain.map_to_local(dirt_cell))) > 0.1:
		_fail("Completed drilling must start a burst at the removed tile.")
		return
	if terrain.get_cell_tile_data(dirt_cell) != null:
		_fail("Removing Dirt must also remove its collision and light occluder.")
		return
	if joe.drilling or drill_sound.playing:
		_fail("The drill feedback must stop when the tile is removed.")
		return
	if not terrain.is_rock(rock_cell):
		_fail("Drilling must leave Rock intact.")
		return

	Input.action_press("ui_right")
	for frame in range(20):
		await physics_frame
	Input.action_release("ui_right")
	if terrain.local_to_map(joe.position) != dirt_cell:
		_fail("Joe must pass through the removed tile after collision updates.")
		return
	for frame in range(3):
		await physics_frame
	for frame in range(30):
		await physics_frame
	if joe.drill_burst_seconds > 0.0:
		_fail("The completion burst must finish on its own.")
		return

	print("PASS: Dirt and Rock, automatic drill, impact burst, pause preserves progress, removal updates collision")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
