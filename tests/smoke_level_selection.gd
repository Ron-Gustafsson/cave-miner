extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var test_path: String = "res://.godot/selection_test_%d.json" % OS.get_process_id()
	ProjectSettings.set_setting("cave_miner/save_path", test_path)
	var menu: CaveMenu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu.get_node("Center/Content/Levels").pressed.emit()
	await process_frame
	await process_frame
	var selection: CaveLevelSelection = current_scene
	var first_button: Button = selection.get_node("Center/Content/Levels/Level1")
	var second_button: Button = selection.get_node("Center/Content/Levels/Level2")
	var third_button: Button = selection.get_node("Center/Content/Levels/Level3")
	var fourth_button: Button = selection.get_node("Center/Content/Levels/Level4")
	if not first_button.text.contains("The First Dig") or not second_button.text.contains("Something in the Dark") or not third_button.text.contains("The Wrong Turn") or not fourth_button.text.contains("Trapped Below"):
		_fail("The level selection must show all four mine names.")
		return
	if first_button.disabled or not second_button.disabled or not third_button.disabled or not fourth_button.disabled:
		_fail("A new player may only choose level one.")
		return
	second_button.pressed.emit()
	await process_frame
	if current_scene != selection:
		_fail("A locked level must not start even if its signal is triggered.")
		return
	selection.get_node("Center/Content/Back").pressed.emit()
	await process_frame
	await process_frame
	menu = current_scene
	menu.get_node("Center/Content/Play").pressed.emit()
	await process_frame
	await process_frame
	var gameplay: CaveGameplay = current_scene
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	gameplay._on_key_body_entered(joe)
	gameplay._on_exit_body_entered(joe)
	await process_frame
	await process_frame
	if gameplay.level_index != 1 or not FileAccess.file_exists(test_path):
		_fail("Finishing level one must save and enter level two.")
		return
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var dirt_cell: Vector2i = Vector2i(6, 3)
	terrain.advance_drilling(dirt_cell, 0.1)
	if not terrain.drill_progress.has(dirt_cell):
		_fail("There must be drilling progress before leaving level two.")
		return
	gameplay.get_node("HUD/Root/Back").pressed.emit()
	await process_frame
	var pause_menu: CaveMenu = gameplay.pause_menu
	if not paused or not pause_menu.get_node("Center/Content/Levels").visible:
		_fail("The pause menu in level two must show Level Selection.")
		return
	pause_menu.get_node("Center/Content/Levels").pressed.emit()
	await process_frame
	await process_frame
	selection = current_scene
	if paused or not selection is CaveLevelSelection or selection.get_node("Center/Content/Levels/Level2").disabled:
		_fail("Leaving the paused level must open unlocked level selection and resume the scene tree.")
		return
	selection.get_node("Center/Content/Back").pressed.emit()
	await process_frame
	await process_frame
	menu = current_scene
	menu.get_node("Center/Content/Levels").pressed.emit()
	await process_frame
	await process_frame
	selection = current_scene
	first_button = selection.get_node("Center/Content/Levels/Level1")
	second_button = selection.get_node("Center/Content/Levels/Level2")
	if second_button.disabled or not first_button.text.contains("Completed") or not selection.get_node("Center/Content/Levels/Level3").disabled:
		_fail("Completing level one must unlock level two and leave level three locked.")
		return
	second_button.pressed.emit()
	await process_frame
	await process_frame
	gameplay = current_scene
	if gameplay.level_index != 1 or gameplay.lives != 3 or gameplay.dynamite_count != 5 or gameplay.has_key or gameplay.get_node("Terrain").drill_progress.has(dirt_cell):
		_fail("Selecting level two must start a fresh run with three lives and five charges.")
		return
	var file: FileAccess = FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string('{"version":1,"unlocked_level":2,"completed_levels":[1,2]}')
	file.close()
	change_scene_to_file("res://scenes/level_selection.tscn")
	await process_frame
	await process_frame
	selection = current_scene
	third_button = selection.get_node("Center/Content/Levels/Level3")
	if third_button.disabled or third_button.text.contains("Completed") or not selection.get_node("Center/Content/Levels/Level2").text.contains("Completed"):
		_fail("A legacy save must open The Wrong Turn without marking it complete.")
		return
	third_button.pressed.emit()
	await process_frame
	await process_frame
	gameplay = current_scene
	if gameplay.level_index != 2 or gameplay.lives != 3 or gameplay.dynamite_count != 5:
		_fail("Selecting The Wrong Turn must start a fresh run.")
		return
	file = FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string('{"version":1,"unlocked_level":3,"completed_levels":[1,2,3]}')
	file.close()
	change_scene_to_file("res://scenes/level_selection.tscn")
	await process_frame
	await process_frame
	selection = current_scene
	fourth_button = selection.get_node("Center/Content/Levels/Level4")
	if fourth_button.disabled or fourth_button.text.contains("Completed") or not selection.get_node("Center/Content/Levels/Level3").text.contains("Completed"):
		_fail("A completed three-level save must unlock Trapped Below.")
		return
	fourth_button.pressed.emit()
	await process_frame
	await process_frame
	gameplay = current_scene
	if gameplay.level_index != 3 or gameplay.lives != 3 or gameplay.dynamite_count != 5:
		_fail("Selecting Trapped Below must start a fresh run.")
		return
	file = FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	change_scene_to_file("res://scenes/main_menu.tscn")
	await process_frame
	await process_frame
	menu = current_scene
	menu.get_node("Center/Content/Levels").pressed.emit()
	await process_frame
	await process_frame
	selection = current_scene
	if not selection.get_node("Center/Content/Levels/Level2").disabled:
		_fail("Corrupt progress must lock level two again in the menu.")
		return
	selection.get_node("Center/Content/Back").pressed.emit()
	await process_frame
	await process_frame
	menu = current_scene
	menu.get_node("Center/Content/Play").pressed.emit()
	await process_frame
	await process_frame
	gameplay = current_scene
	if gameplay.level_index != 0:
		_fail("Play must start level one when saved progress is corrupt.")
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: locked selection, saved unlocks, legacy saves and fresh starts through level four")
	quit()


func _fail(message: String) -> void:
	paused = false
	push_error(message)
	quit(1)
