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
	if first_button.disabled or not second_button.disabled:
		_fail("A new player may choose level one but level two must be locked.")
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
	terrain.advance_drilling(Vector2i(3, 2), 0.1)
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
	if second_button.disabled or not first_button.text.contains("Completed"):
		_fail("A fresh menu must show saved completion and unlock level two.")
		return
	second_button.pressed.emit()
	await process_frame
	await process_frame
	gameplay = current_scene
	if gameplay.level_index != 1 or gameplay.lives != 3 or gameplay.dynamite_count != 5 or gameplay.has_key or gameplay.get_node("Terrain").drill_progress.has(Vector2i(3, 2)):
		_fail("Selecting level two must start a fresh run with three lives and five charges.")
		return
	var file: FileAccess = FileAccess.open(test_path, FileAccess.WRITE)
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
	print("PASS: locked selection, completion save, fresh menu unlock and fresh level two")
	quit()


func _fail(message: String) -> void:
	paused = false
	push_error(message)
	quit(1)
