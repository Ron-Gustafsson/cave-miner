extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var test_path: String = "res://.godot/levels_test_%d.json" % OS.get_process_id()
	ProjectSettings.set_setting("cave_miner/save_path", test_path)
	var first_level: CaveLevel = load("res://resources/level_01.tres")
	var second_level: CaveLevel = load("res://resources/level_02.tres")
	if not first_level.is_valid() or not second_level.is_valid():
		_fail("Both levels must have enclosed terrain and reachable key and exit cells.")
		return
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	current_scene = gameplay
	await physics_frame
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var key: Area2D = gameplay.get_node("Key")
	var exit_door: Area2D = gameplay.get_node("Exit")
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	if gameplay.level_index != 0 or gameplay.has_key:
		_fail("A locked exit must not advance the level.")
		return
	joe.position = key.position
	await physics_frame
	await physics_frame
	if not gameplay.has_key or key.visible or not exit_door.unlocked:
		_fail("Touching the key must collect it and unlock the exit.")
		return
	if not gameplay.get_node("PickupSound").playing:
		_fail("Collecting the key must play the success chime.")
		return
	terrain.advance_drilling(Vector2i(3, 2), 0.1)
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	await process_frame
	if gameplay.level_index != 1 or gameplay.has_key or terrain.drill_progress.has(Vector2i(3, 2)):
		_fail("The exit must load a fresh second level and reset the key and drilling.")
		return
	if not terrain.is_rock(Vector2i(7, 3)):
		_fail("The second level must load its own terrain layout.")
		return
	joe.position = key.position
	await physics_frame
	await physics_frame
	joe.position = exit_door.position
	await physics_frame
	await physics_frame
	await process_frame
	if not paused or gameplay.pause_menu == null or gameplay.pause_menu.get_node("Center/Content/Continue").visible or gameplay.pause_menu.get_node("Center/Content/Restart").visible:
		_fail("Clearing the second test level must show the prototype completion menu.")
		return
	var saved_progress: CaveProgress = CaveProgress.new()
	if not saved_progress.load_progress() or saved_progress.completed_indices != [0, 1]:
		_fail("Completing both levels must save both completion records.")
		return
	gameplay.get_node("PickupSound").stop()
	gameplay.get_node("PickupSound").stream = null
	for frame in range(25):
		await physics_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: locked exit, key pickup, level transition, reset, two-level completion")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
