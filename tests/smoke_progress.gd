extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var test_path: String = "res://.godot/progress_test_%d.json" % OS.get_process_id()
	ProjectSettings.set_setting("cave_miner/save_path", test_path)
	var progress: CaveProgress = CaveProgress.new()
	if progress.load_progress() or progress.unlocked_index != 0 or progress.complete_level(1):
		_fail("A missing save must start at level one and keep level two locked.")
		return
	if not progress.complete_level(0) or not progress.save_progress():
		_fail("Completing level one must save and unlock level two.")
		return
	var saved_text: String = FileAccess.get_file_as_string(test_path)
	if not saved_text.contains('"version":1') or saved_text.contains("drill_progress") or saved_text.contains("dirt"):
		_fail("The versioned save must include progress but no in-progress terrain.")
		return
	var reloaded: CaveProgress = CaveProgress.new()
	if not reloaded.load_progress() or reloaded.unlocked_index != 1 or reloaded.completed_indices != [0]:
		_fail("A new game session must restore level two as unlocked.")
		return
	if not reloaded.complete_level(1) or not reloaded.save_progress():
		_fail("A second save must replace the first without failing.")
		return
	var fully_completed: CaveProgress = CaveProgress.new()
	if not fully_completed.load_progress() or fully_completed.completed_indices != [0, 1]:
		_fail("Both completed levels must survive a second save.")
		return
	ProjectSettings.set_setting("cave_miner/save_path", "res://.godot/missing_progress_dir_%d/save.json" % OS.get_process_id())
	if fully_completed.save_progress():
		_fail("Saving to a missing directory must report failure.")
		return
	ProjectSettings.set_setting("cave_miner/save_path", test_path)
	if not fully_completed.load_progress() or fully_completed.completed_indices != [0, 1]:
		_fail("A failed write must leave the previous save intact.")
		return
	_write(test_path, "{broken")
	var corrupted: CaveProgress = CaveProgress.new()
	if corrupted.load_progress() or corrupted.unlocked_index != 0:
		_fail("Malformed JSON must fall back to a safe new game.")
		return
	_write(test_path, '{"version":2,"unlocked_level":2,"completed_levels":[1]}')
	if corrupted.load_progress() or corrupted.unlocked_index != 0:
		_fail("An unsupported save version must fall back safely.")
		return
	_write(test_path, '{"version":1,"unlocked_level":2,"completed_levels":[2]}')
	if corrupted.load_progress() or corrupted.unlocked_index != 0:
		_fail("An inconsistent save must not unlock levels.")
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: versioned save, overwrite, reload, missing and corrupt fallback, no terrain persistence")
	quit()


func _write(path: String, contents: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(contents)
	file.close()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
