extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var configured_main_scene: String = ProjectSettings.get_setting("application/run/main_scene", "")
	if configured_main_scene != "res://scenes/main_menu.tscn":
		_fail("Running the project must open the main menu, not gameplay.")
		return
	var menu: Control = load(configured_main_scene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	if menu.get_node("Center/Content/Continue").visible:
		_fail("Continue must be hidden before a game starts.")
		return
	if menu.get_node("Center/Content/Restart").visible:
		_fail("Restart Level must be hidden on the main menu.")
		return
	if not menu.get_node("Center/Content/Levels").visible:
		_fail("Level Selection must be visible when the project starts.")
		return
	menu.get_node("Center/Content/Play").pressed.emit()
	await process_frame
	await process_frame
	if current_scene == null or current_scene.name != "Gameplay":
		_fail("Play must open the test cave.")
		return
	var gameplay: Node2D = current_scene
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var joystick: MinerJoystick = gameplay.get_node("HUD/Root/VirtualJoystick")
	var dirt_cell: Vector2i = Vector2i(7, 3)
	terrain.advance_drilling(dirt_cell, 0.1)
	joystick.active_touch_index = 2
	joystick.direction = Vector2.RIGHT
	gameplay.get_node("HUD/Root/Back").pressed.emit()
	await process_frame
	var pause_menu: CaveMenu = gameplay.get_node("HUD/MainMenu")
	if not paused or current_scene != gameplay or not pause_menu.get_node("Center/Content/Continue").visible:
		_fail("Menu must pause the cave and show Continue.")
		return
	if not pause_menu.get_node("Center/Content/Restart").visible:
		_fail("The pause menu must offer Restart Level.")
		return
	if not pause_menu.get_node("Center/Content/Levels").visible:
		_fail("The pause menu must offer Level Selection.")
		return
	if joystick.active_touch_index != -1 or joystick.direction != Vector2.ZERO:
		_fail("Pausing must release the joystick touch.")
		return
	var paused_position: Vector2 = joe.position
	Input.action_press("ui_right")
	for frame in range(5):
		await physics_frame
	Input.action_release("ui_right")
	if joe.position != paused_position or not is_equal_approx(terrain.drill_progress[dirt_cell], 0.1):
		_fail("Pause must preserve Joe and the cave without movement.")
		return
	pause_menu.get_node("Center/Content/Continue").pressed.emit()
	await process_frame
	if paused or current_scene != gameplay or not is_equal_approx(terrain.drill_progress[dirt_cell], 0.1):
		_fail("Continue must resume the same cave.")
		return
	gameplay.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await process_frame
	if not paused:
		_fail("Sending the app to the background must pause the cave.")
		return
	pause_menu = gameplay.get_node("HUD/MainMenu")
	pause_menu.get_node("Center/Content/Play").pressed.emit()
	await process_frame
	await process_frame
	if paused or current_scene == gameplay or current_scene.name != "Gameplay":
		_fail("New Game must replace the paused cave.")
		return
	terrain = current_scene.get_node("Terrain")
	if terrain.drill_progress.has(dirt_cell):
		_fail("New Game must reset drilling progress.")
		return
	var active_gameplay: Node2D = current_scene
	active_gameplay._load_level(1)
	var mine: CaveLevel = CaveLevelCatalog.level(1)
	dirt_cell = Vector2i(6, 3)
	terrain.advance_drilling(dirt_cell, 0.1)
	if not terrain.drill_progress.has(dirt_cell):
		_fail("Restart must be tested with a partially drilled tile.")
		return
	active_gameplay.lives = 2
	active_gameplay.place_dynamite()
	active_gameplay._on_key_body_entered(active_gameplay.get_node("MinerJoe"))
	active_gameplay.get_node("HUD/Root/Back").pressed.emit()
	pause_menu = active_gameplay.get_node("HUD/MainMenu")
	pause_menu.get_node("Center/Content/Restart").pressed.emit()
	if paused or current_scene != active_gameplay or active_gameplay.level_index != 1 or active_gameplay.lives != 3 or active_gameplay.dynamite_count != 5 or active_gameplay.has_key or terrain.drill_progress.has(dirt_cell):
		_fail("Restart Level must reset the current level, lives, inventory, key and drilling.")
		return
	if active_gameplay.get_node("DynamitePickups").get_child_count() != mine.dynamite_cells.size() or active_gameplay.get_node("Rats").get_child_count() != mine.rat_cells.size() or active_gameplay.pause_menu != null:
		_fail("Restart Level must restore its items and rats and close the pause menu.")
		return
	active_gameplay.get_node("PickupSound").stop()
	active_gameplay.get_node("PickupSound").stream = null
	for frame in range(25):
		await physics_frame
	print("PASS: configured main menu, Play, pause, Continue, Level Selection, New Game and same-level Restart")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
