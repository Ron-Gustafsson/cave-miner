extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var test_path: String = "res://.godot/levels_test_%d.json" % OS.get_process_id()
	ProjectSettings.set_setting("cave_miner/save_path", test_path)
	var first_level: CaveLevel = load("res://resources/level_01.tres")
	var second_level: CaveLevel = load("res://resources/level_02.tres")
	var third_level: CaveLevel = CaveLevelCatalog.level(2)
	var fourth_level: CaveLevel = CaveLevelCatalog.level(3)
	for mine: CaveLevel in CaveLevelCatalog.LEVELS:
		if not mine.is_valid():
			_fail("Invalid terrain or objectives in " + mine.resource_name)
			return
	var unsupported: CaveLevel = first_level.duplicate()
	unsupported.timber_cells = [Vector2i(11, 19)]
	if unsupported.is_valid():
		_fail("Both ends of a timber beam must sit under solid rock.")
		return
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	current_scene = gameplay
	await physics_frame
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var key: Area2D = gameplay.get_node("Key")
	var exit_door: Area2D = gameplay.get_node("Exit")
	var exit_sound: AudioStreamPlayer = gameplay.get_node("ExitSound")
	if terrain.navigation_grid.region.size != Vector2i(35, 24) or gameplay.camera.limit_right != 2240 or gameplay.camera.limit_bottom != 1536:
		_fail("The camera must cover the whole first mine.")
		return
	if not exit_door.visible or exit_door.unlocked or key.visible or gameplay.get_node("Rats").get_child_count() != 0:
		_fail("Only the locked door should be visible at the safe start.")
		return
	if not terrain.open_path(first_level.spawn_cell, first_level.key_cell).is_empty():
		_fail("Reaching the key must require opening a tunnel.")
		return
	if exit_sound.stream == null or exit_sound.stream.get_length() < 0.8:
		_fail("The exit must have a complete door opening sound.")
		return
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	if gameplay.level_index != 0 or gameplay.has_key or exit_sound.playing or gameplay.get_node("HUD/Root/SaveError").visible:
		_fail("A locked exit must not advance the level.")
		return
	joe.position = terrain.map_to_local(Vector2i(12, 19))
	joe.facing = Vector2.LEFT
	await physics_frame
	await physics_frame
	if key.visible:
		_fail("Passing the lower junction must not reveal the key.")
		return
	Input.action_press("ui_up")
	await physics_frame
	Input.action_release("ui_up")
	await physics_frame
	if key.visible:
		_fail("Looking up from below must not reveal the key around the corner.")
		return
	joe.position = terrain.map_to_local(Vector2i(12, 11))
	for y in range(12, 16):
		var cell: Vector2i = Vector2i(12, y)
		if not terrain.is_dirt(cell) or terrain.get_cell_tile_data(cell).get_occluder(0) == null:
			_fail("Each of the four upper dirt tiles must block light.")
			return
	Input.action_press("ui_down")
	for frame in range(240):
		await physics_frame
		if gameplay.has_key or (key.visible and joe.position.y < key.position.y - terrain.settings.tile_size):
			Input.action_release("ui_down")
			_fail("Drilling straight down must not reveal the key through rock or collect it.")
			return
		if joe.position.y >= key.position.y:
			break
	Input.action_release("ui_down")
	await physics_frame
	var key_offset: Vector2 = key.position - joe.position
	var in_ambient_light: bool = key_offset.length() < terrain.settings.ambient_light_range_tiles * terrain.settings.tile_size
	if key.visible != in_ambient_light or gameplay.has_key or terrain.open_path(Vector2i(12, 10), first_level.key_cell).is_empty():
		_fail("The shortcut must reach the side passage. Only nearby keys should be visible before turning.")
		return
	Input.action_press("ui_left")
	await physics_frame
	await physics_frame
	if not key.visible or key.modulate.a < 0.9:
		Input.action_release("ui_left")
		_fail("Turning the lamp into the side passage must reveal the key.")
		return
	for frame in range(50):
		await physics_frame
		if gameplay.has_key:
			break
	Input.action_release("ui_left")
	if not gameplay.has_key or key.visible or not exit_door.unlocked:
		_fail("Touching the key must collect it and unlock the exit.")
		return
	if not gameplay.get_node("PickupSound").playing:
		_fail("Collecting the key must play the success chime.")
		return
	var dirt_cell: Vector2i = Vector2i(7, 3)
	terrain.advance_drilling(dirt_cell, 0.1)
	if not terrain.drill_progress.has(dirt_cell):
		_fail("The first level must contain a partially drilled cell before leaving.")
		return
	gameplay.lives = 1
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	await process_frame
	if gameplay.level_index != 1 or gameplay.has_key or not terrain.drill_progress.is_empty():
		_fail("The exit must load a fresh second level and reset the key and drilling.")
		return
	var size: Vector2i = Vector2i(second_level.layout[0].length(), second_level.layout.size())
	if terrain.navigation_grid.region.size != size or Vector2i(gameplay.camera.limit_right, gameplay.camera.limit_bottom) != size * terrain.settings.tile_size:
		_fail("The second level must load its own terrain layout and camera limits.")
		return
	var rats: Node2D = gameplay.get_node("Rats")
	if gameplay.lives != 1 or key.visible or exit_door.visible or rats.get_child_count() != second_level.rat_cells.size() or rats.get_child_count() == 0:
		_fail("Level two must preserve the last life, hide its objectives and load the configured rats.")
		return
	var rat: CaveRat = rats.get_child(0)
	if rat.visible or rat.tactic != CaveRat.Tactic.DIRECT or rat.state == CaveRat.State.CHASE:
		_fail("The first rat must be a direct pursuer and leave Joe safe at spawn.")
		return
	if not exit_sound.playing:
		_fail("The opening sound must continue across the level transition.")
		return
	var escape_start := Vector2i(25, 13)
	var escape_end := Vector2i(25, 18)
	var escape_wall := Vector2i(25, 16)
	var detour := terrain.open_path(escape_start, escape_end)
	if not terrain.is_dirt(escape_wall) or not detour.has(Vector2i(28, 16)):
		_fail("Level two must offer an open escape around the pillar.")
		return
	terrain.advance_drilling(escape_wall, terrain.settings.drill_duration_seconds)
	var shortcut := terrain.open_path(escape_start, escape_end)
	if not shortcut.has(escape_wall) or shortcut.size() >= detour.size():
		_fail("One drilled tile must open the shorter escape in level two.")
		return
	joe.position = key.position
	await physics_frame
	await physics_frame
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	await process_frame
	var saved_progress: CaveProgress = CaveProgress.new()
	if paused or gameplay.level_index != 2 or gameplay.lives != 1 or gameplay.has_key or exit_door.unlocked:
		_fail("The second exit must carry the last life into a fresh third mine.")
		return
	if not saved_progress.load_progress() or saved_progress.completed_indices != [0, 1] or saved_progress.unlocked_index != 2:
		_fail("The third mine must be unlocked but not completed.")
		return
	size = Vector2i(third_level.layout[0].length(), third_level.layout.size())
	if terrain.navigation_grid.region.size != size or Vector2i(gameplay.camera.limit_right, gameplay.camera.limit_bottom) != size * terrain.settings.tile_size:
		_fail("The camera must cover the third mine.")
		return
	if rats.get_child_count() < 2 or rats.get_child_count() != third_level.rat_cells.size():
		_fail("The Wrong Turn must load its rat pair.")
		return
	var direct: CaveRat = rats.get_child(0)
	var flanker: CaveRat = rats.get_child(1)
	if direct.tactic != CaveRat.Tactic.DIRECT or flanker.tactic != CaveRat.Tactic.FLANK or flanker.partner != direct:
		_fail("The flanker must cooperate with the direct pursuer.")
		return
	var entrance: Vector2i = Vector2i(18, 10)
	var shaft: Vector2i = Vector2i(24, 10)
	var den: Vector2i = Vector2i(19, 10)
	var crossing: Vector2i = Vector2i(24, 14)
	if not terrain.is_dirt(entrance) or not terrain.is_dirt(shaft) or not terrain.open_path(den, crossing).is_empty():
		_fail("The den must start sealed on both sides.")
		return
	terrain.advance_drilling(entrance, terrain.settings.drill_duration_seconds)
	if not terrain.open_path(den, crossing).is_empty():
		_fail("Opening only the entrance must leave the return passage isolated.")
		return
	terrain.advance_drilling(shaft, terrain.settings.drill_duration_seconds)
	if terrain.open_path(den, crossing).is_empty():
		_fail("Opening the second wall must connect the den to the return passage.")
		return
	joe.position = key.position
	await physics_frame
	await physics_frame
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	await process_frame
	if paused or gameplay.level_index != 3 or gameplay.lives != 1 or gameplay.has_key or exit_door.unlocked:
		_fail("The third exit must carry the last life into Trapped Below.")
		return
	if not saved_progress.load_progress() or saved_progress.completed_indices != [0, 1, 2] or saved_progress.unlocked_index != 3:
		_fail("The fourth mine must be unlocked but not completed.")
		return
	size = Vector2i(fourth_level.layout[0].length(), fourth_level.layout.size())
	if terrain.navigation_grid.region.size != size or Vector2i(gameplay.camera.limit_right, gameplay.camera.limit_bottom) != size * terrain.settings.tile_size:
		_fail("The camera must cover Trapped Below.")
		return
	if rats.get_child_count() < 4 or rats.get_child_count() != fourth_level.rat_cells.size():
		_fail("Trapped Below must load both rat pairs.")
		return
	for index in [0, 2]:
		direct = rats.get_child(index)
		flanker = rats.get_child(index + 1)
		if direct.tactic != CaveRat.Tactic.DIRECT or flanker.tactic != CaveRat.Tactic.FLANK or flanker.partner != direct:
			_fail("Each flanker must follow the direct pursuer in its own encounter.")
			return
	var first_turn := Vector2i(40, 11)
	var lower_turn := Vector2i(40, 17)
	var first_wall := Vector2i(40, 14)
	var bypass := terrain.open_path(first_turn, lower_turn)
	if not terrain.is_dirt(first_wall) or not bypass.has(Vector2i(36, 14)):
		_fail("The first chase needs an open bypass and a drillable escape.")
		return
	terrain.advance_drilling(first_wall, terrain.settings.drill_duration_seconds)
	if not terrain.open_path(first_turn, lower_turn).has(first_wall):
		_fail("Drilling must open the direct escape.")
		return
	joe.position = terrain.map_to_local(Vector2i(19, 34))
	joe.facing = Vector2.DOWN
	await physics_frame
	await physics_frame
	if not key.visible or gameplay.has_key or rats.get_child(2).visible or rats.get_child(3).visible:
		_fail("The lamp must reveal the key from the junction while rock hides its guards.")
		return
	await process_frame
	var key_screen_position: Vector2 = key.get_global_transform_with_canvas().origin
	if not root.get_visible_rect().grow(-32.0).has_point(key_screen_position):
		_fail("The key must fit on screen before Joe enters the shaft.")
		return
	joe.position = key.position
	for frame in range(5):
		await physics_frame
		if gameplay.has_key:
			break
	if not gameplay.has_key or gameplay.camera.position != Vector2.ZERO:
		_fail("Taking the key must restore the normal camera for the escape.")
		return
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	await process_frame
	if not paused or gameplay.pause_menu == null or gameplay.pause_menu.get_node("Center/Content/Continue").visible or gameplay.pause_menu.get_node("Center/Content/Restart").visible:
		_fail("Clearing the fourth level must show the prototype completion menu.")
		return
	if not exit_sound.playing or exit_sound.process_mode != Node.PROCESS_MODE_ALWAYS:
		_fail("The final exit sound must continue over the completion menu.")
		return
	if not saved_progress.load_progress() or saved_progress.completed_indices != [0, 1, 2, 3]:
		_fail("Completing all four levels must save all four completion records.")
		return
	gameplay.get_node("PickupSound").stop()
	gameplay.get_node("ExitSound").stop()
	gameplay.get_node("ExitSound").stream = null
	gameplay.get_node("PickupSound").stream = null
	for frame in range(25):
		await physics_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: camera bounds, locked exit, hidden key, shortcuts, rat pairs, transitions and four-level completion")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
