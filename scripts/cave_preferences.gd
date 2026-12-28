class_name CavePreferences
extends Node

signal changed

const SAVE_VERSION: int = 1
const DEFAULT_SAVE_PATH: String = "user://settings.json"

var master_volume: float = 1.0
var effects_volume: float = 1.0
var ambient_volume: float = 1.0
var vibration_enabled: bool = true
var camera_shake_enabled: bool = true


func _ready() -> void:
	load_preferences()


func load_preferences() -> bool:
	_set_defaults()
	var restored: bool = false
	var file: FileAccess = FileAccess.open(_save_path(), FileAccess.READ)
	if file != null:
		var parser: JSON = JSON.new()
		if parser.parse(file.get_as_text()) == OK and parser.data is Dictionary:
			restored = _restore(parser.data)
		file.close()
	_apply()
	return restored


func _restore(data: Dictionary) -> bool:
	var version: Variant = data.get("version")
	if not _valid_number(version, 1.0, 1.0):
		return false
	for key in ["master_volume", "effects_volume", "ambient_volume"]:
		if not _valid_number(data.get(key), 0.0, 1.0):
			return false
	if typeof(data.get("vibration_enabled")) != TYPE_BOOL or typeof(data.get("camera_shake_enabled")) != TYPE_BOOL:
		return false
	master_volume = float(data["master_volume"])
	effects_volume = float(data["effects_volume"])
	ambient_volume = float(data["ambient_volume"])
	vibration_enabled = data["vibration_enabled"]
	camera_shake_enabled = data["camera_shake_enabled"]
	return true


func _valid_number(value: Variant, minimum: float, maximum: float) -> bool:
	return (typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT) and is_finite(float(value)) and float(value) >= minimum and float(value) <= maximum


func reset_settings() -> bool:
	_set_defaults()
	return apply_and_save()


func _set_defaults() -> void:
	master_volume = 1.0
	effects_volume = 1.0
	ambient_volume = 1.0
	vibration_enabled = true
	camera_shake_enabled = true


func apply_and_save() -> bool:
	_apply()
	return save_preferences()


func _apply() -> void:
	_set_bus_volume(&"Master", master_volume)
	_set_bus_volume(&"Sound Effects", effects_volume)
	_set_bus_volume(&"Ambient Sounds", ambient_volume)
	changed.emit()


func _set_bus_volume(bus_name: StringName, level: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0:
		push_error("Missing audio bus: %s" % bus_name)
		return
	AudioServer.set_bus_mute(index, level <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level, 0.0001)))


func save_preferences() -> bool:
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"master_volume": master_volume,
		"effects_volume": effects_volume,
		"ambient_volume": ambient_volume,
		"vibration_enabled": vibration_enabled,
		"camera_shake_enabled": camera_shake_enabled,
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
	if write_error != OK or DirAccess.rename_absolute(absolute_temp, ProjectSettings.globalize_path(save_path)) != OK:
		DirAccess.remove_absolute(absolute_temp)
		return false
	return true


func _save_path() -> String:
	return str(ProjectSettings.get_setting("cave_miner/settings_path", DEFAULT_SAVE_PATH))


func vibrate_damage() -> void:
	if vibration_enabled and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(120)
