class_name CaveProgress
extends RefCounted

const SAVE_VERSION: int = 1
const DEFAULT_SAVE_PATH: String = "user://progress.json"

var unlocked_index: int = 0
var completed_indices: Array[int] = []


func load_progress() -> bool:
	unlocked_index = 0
	completed_indices.clear()
	var save_path: String = _save_path()
	if not FileAccess.file_exists(save_path):
		return false
	var file: FileAccess = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return false
	var contents: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	if parser.parse(contents) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parser.data
	if not _is_whole_number(data.get("version")) or int(data["version"]) != SAVE_VERSION:
		return false
	var completed: Variant = data.get("completed_levels")
	var unlocked: Variant = data.get("unlocked_level")
	if typeof(completed) != TYPE_ARRAY or not _is_whole_number(unlocked):
		return false
	var restored: Array[int] = []
	if completed.size() > CaveLevelCatalog.count():
		return false
	for value in completed:
		if not _is_whole_number(value) or int(value) != restored.size() + 1:
			return false
		restored.append(int(value) - 1)
	# Earlier builds capped the unlocked level at the last available mine.
	var next_level: int = mini(restored.size() + 1, CaveLevelCatalog.count())
	var previous_cap: bool = restored.size() >= 2 and int(unlocked) == restored.size()
	if int(unlocked) != next_level and not previous_cap:
		return false
	completed_indices = restored
	unlocked_index = next_level - 1
	return true


func complete_level(index: int) -> bool:
	if index < 0 or index >= CaveLevelCatalog.count() or index > unlocked_index:
		return false
	if not completed_indices.has(index):
		if index != completed_indices.size():
			return false
		completed_indices.append(index)
	unlocked_index = mini(completed_indices.size(), CaveLevelCatalog.count() - 1)
	return true


func save_progress() -> bool:
	var completed_levels: Array[int] = []
	for index in completed_indices:
		completed_levels.append(index + 1)
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"unlocked_level": unlocked_index + 1,
		"completed_levels": completed_levels,
	}
	var save_path: String = _save_path()
	var temporary_path: String = save_path + ".tmp"
	var file: FileAccess = FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	var absolute_temp: String = ProjectSettings.globalize_path(temporary_path)
	if write_error != OK:
		DirAccess.remove_absolute(absolute_temp)
		return false
	var move_error: Error = DirAccess.rename_absolute(absolute_temp, ProjectSettings.globalize_path(save_path))
	if move_error != OK:
		DirAccess.remove_absolute(absolute_temp)
		return false
	return true


func _save_path() -> String:
	return str(ProjectSettings.get_setting("cave_miner/save_path", DEFAULT_SAVE_PATH))


func _is_whole_number(value: Variant) -> bool:
	return (typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT) and is_finite(float(value)) and float(value) == floorf(float(value))
