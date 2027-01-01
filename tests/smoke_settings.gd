extends SceneTree

var settings_path: String = "res://.godot/settings_test_%d.json" % OS.get_process_id()
var progress_path: String = "res://.godot/settings_progress_test_%d.json" % OS.get_process_id()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("cave_miner/settings_path", settings_path)
	ProjectSettings.set_setting("cave_miner/save_path", progress_path)
	var prefs: CavePreferences = root.get_node("Preferences")
	var master_bus: int = AudioServer.get_bus_index("Master")
	var effects_bus: int = AudioServer.get_bus_index("Sound Effects")
	var ambient_bus: int = AudioServer.get_bus_index("Ambient Sounds")
	if prefs.load_preferences() or effects_bus < 0 or ambient_bus < 0 or not prefs.vibration_enabled or not prefs.camera_shake_enabled:
		_fail("Missing settings must restore defaults and both audio buses must exist.")
		return
	for bus in [master_bus, effects_bus, ambient_bus]:
		if AudioServer.is_bus_mute(bus) or not is_zero_approx(AudioServer.get_bus_volume_db(bus)):
			_fail("Default bus gains must preserve the original mix.")
			return
	if AudioServer.get_bus_send(effects_bus) != &"Master" or AudioServer.get_bus_send(ambient_bus) != &"Master":
		_fail("Both sound categories must route through Master.")
		return
	var progress: CaveProgress = CaveProgress.new()
	progress.complete_level(0)
	if not progress.save_progress():
		_fail("Could not create independent progress fixture.")
		return
	var saved_progress: String = FileAccess.get_file_as_string(progress_path)
	var menu: CaveMenu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu.get_node("Center/Content/Settings").pressed.emit()
	var panel: CaveSettingsMenu = menu.settings_menu
	if panel == null or menu.get_node("Center").visible or paused or panel.master.value != 100.0:
		_fail("Settings must open from the main menu without pausing or changing scenes.")
		return
	panel.master.value = 50
	panel.effects.value = 0
	panel.ambient.value = 25
	await process_frame
	await process_frame
	_click_row(panel.vibration, 0.1)
	if prefs.vibration_enabled or not prefs.camera_shake_enabled:
		_fail("Clicking the vibration label must toggle only vibration.")
		return
	_click_row(panel.camera_shake, 0.95)
	if prefs.camera_shake_enabled or prefs.vibration_enabled:
		_fail("Clicking the camera switch must toggle only camera shake.")
		return
	if not is_equal_approx(AudioServer.get_bus_volume_db(master_bus), linear_to_db(0.5)) or not AudioServer.is_bus_mute(effects_bus) or not is_equal_approx(AudioServer.get_bus_volume_db(ambient_bus), linear_to_db(0.25)):
		_fail("Sliders must update their own bus immediately, including mute at zero.")
		return
	if not prefs.load_preferences() or prefs.master_volume != 0.5 or prefs.effects_volume != 0.0 or prefs.ambient_volume != 0.25 or prefs.vibration_enabled or prefs.camera_shake_enabled:
		_fail("All five preferences must survive a fresh load.")
		return
	panel.get_node("%Back").pressed.emit()
	await process_frame
	if menu.settings_menu != null or not menu.get_node("Center").visible:
		_fail("Back must restore the main menu.")
		return
	menu.get_node("Center/Content/Play").pressed.emit()
	await process_frame
	await process_frame
	var gameplay: CaveGameplay = current_scene as CaveGameplay
	if gameplay == null:
		_fail("Play must still open gameplay after Settings.")
		return
	gameplay._load_level(1)
	var joe: Node2D = gameplay.get_node("MinerJoe")
	var camera: Camera2D = joe.get_node("Camera2D")
	if joe.get_node("CaveAmbience").bus != &"Ambient Sounds" or joe.get_node("DrillSound").bus != &"Sound Effects" or joe.get_node("Heartbeat").bus != &"Sound Effects":
		_fail("Drilling and heartbeat must be separate from cave ambience.")
		return
	for sound in ["PickupSound", "DamageSound", "GameOverSound", "ExitSound"]:
		if gameplay.get_node(sound).bus != &"Sound Effects":
			_fail("Gameplay sound has incorrect bus: %s" % sound)
			return
	for rat in gameplay.get_node("Rats").get_children():
		for sound in ["Steps", "OtherFoot", "Hiss"]:
			if rat.get_node(sound).bus != &"Sound Effects":
				_fail("Rat sound has incorrect bus: %s" % sound)
				return
	gameplay.place_dynamite()
	if gameplay.get_node("Dynamites").get_child(0).get_node("ExplosionSound").bus != &"Sound Effects":
		_fail("Explosion must use the effects bus.")
		return
	gameplay.take_damage()
	if gameplay.lives != 2 or camera.offset != Vector2.ZERO or gameplay.shake_remaining != 0.0:
		_fail("Disabling camera shake must not disable damage.")
		return
	gameplay.get_node("HUD/Root/Back").pressed.emit()
	var pause_menu: CaveMenu = gameplay.pause_menu
	pause_menu.get_node("Center/Content/Settings").pressed.emit()
	panel = pause_menu.settings_menu
	if panel == null or not paused or panel.master.value != 50 or panel.camera_shake.button_pressed:
		_fail("Pause Settings must restore saved values and keep gameplay paused.")
		return
	var frozen_position: Vector2 = joe.position
	var frozen_lives: int = gameplay.lives
	panel.camera_shake.grab_focus()
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_SPACE
		event.pressed = pressed
		root.push_input(event, true)
	if not paused or not prefs.camera_shake_enabled or prefs.vibration_enabled:
		_fail("Space must toggle the focused switch while gameplay remains paused.")
		return
	panel.camera_shake.button_pressed = false
	panel.get_node("%Reset").pressed.emit()
	if panel.master.value != 100 or panel.effects.value != 100 or panel.ambient.value != 100 or not panel.vibration.button_pressed or not panel.camera_shake.button_pressed:
		_fail("Reset must restore all five defaults in the controls.")
		return
	if FileAccess.get_file_as_string(progress_path) != saved_progress or not prefs.load_preferences() or not prefs.camera_shake_enabled or AudioServer.is_bus_mute(effects_bus):
		_fail("Reset must persist default settings without altering progress.")
		return
	panel.get_node("%Back").pressed.emit()
	await process_frame
	if not paused or joe.position != frozen_position or gameplay.lives != frozen_lives:
		_fail("Back must return to the same paused game.")
		return
	pause_menu.get_node("Center/Content/Continue").pressed.emit()
	await process_frame
	gameplay.invulnerable_seconds = 0.0
	gameplay.take_damage()
	if paused or gameplay.lives != 1 or camera.offset == Vector2.ZERO:
		_fail("Enabled camera shake must visibly offset the camera after damage.")
		return
	for frame in range(25):
		await physics_frame
	if camera.offset != Vector2.ZERO or gameplay.shake_remaining != 0.0:
		_fail("Camera shake must finish at the original camera offset.")
		return
	ProjectSettings.set_setting("cave_miner/settings_path", settings_path + "/missing.json")
	if prefs.save_preferences():
		_fail("Settings save must report write failures.")
		return
	ProjectSettings.set_setting("cave_miner/settings_path", settings_path)
	if not prefs.load_preferences():
		_fail("A failed save must leave the previous preferences intact.")
		return
	var file: FileAccess = FileAccess.open(settings_path, FileAccess.WRITE)
	file.store_string('{"version":1,"master_volume":9,"effects_volume":0,"ambient_volume":0,"vibration_enabled":false,"camera_shake_enabled":false}')
	file.close()
	if prefs.load_preferences() or prefs.master_volume != 1.0 or prefs.effects_volume != 1.0 or not prefs.vibration_enabled or not prefs.camera_shake_enabled:
		_fail("Invalid settings must restore safe defaults.")
		return
	gameplay.queue_free()
	for frame in range(25):
		await physics_frame
	_cleanup()
	print("PASS: Settings navigation, live bus routing, persistence, reset, damage shake, pause and progress isolation")
	quit()


func _click_row(button: Button, fraction: float) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = button.global_position + button.size * Vector2(fraction, 0.5)
		event.pressed = pressed
		root.push_input(event, true)


func _cleanup() -> void:
	for path in [settings_path, progress_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fail(message: String) -> void:
	_cleanup()
	push_error(message)
	quit(1)
