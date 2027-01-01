class_name CaveMenu
extends Control

signal continue_requested
signal restart_requested
signal retry_requested

const SETTINGS_SCENE: PackedScene = preload("res://scenes/settings_menu.tscn")

var in_game: bool = false
var game_over: bool = false
var settings_menu: CaveSettingsMenu


func _ready() -> void:
	$Center/Content/Continue.visible = in_game
	$Center/Content/Restart.visible = in_game and not game_over
	$Center/Content/Settings.visible = not game_over
	$Center/Content/Levels.show()
	if in_game:
		$Center/Content/Status.text = "Paused"
		$Center/Content/Play.text = "New Game"
	if game_over:
		$Center/Content/Status.text = "Game Over"
		$Center/Content/Play.text = "Retry"
		$Center/Content/Continue.hide()
	$Center/Content/Continue.pressed.connect(_on_continue_pressed)
	$Center/Content/Restart.pressed.connect(_on_restart_pressed)
	$Center/Content/Play.pressed.connect(_on_retry_pressed if game_over else _on_play_pressed)
	$Center/Content/Levels.pressed.connect(_on_levels_pressed)
	$Center/Content/Settings.pressed.connect(_on_settings_pressed)
	$Center/Content/Quit.pressed.connect(_on_quit_pressed)


func _on_continue_pressed() -> void:
	continue_requested.emit()


func _on_restart_pressed() -> void:
	restart_requested.emit()


func _on_play_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")


func _on_levels_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/level_selection.tscn")


func _on_retry_pressed() -> void:
	retry_requested.emit()


func _on_settings_pressed() -> void:
	if settings_menu != null:
		return
	$Center.hide()
	settings_menu = SETTINGS_SCENE.instantiate()
	settings_menu.back_requested.connect(_on_settings_back)
	add_child(settings_menu)


func _on_settings_back() -> void:
	settings_menu.hide()
	settings_menu.queue_free()
	settings_menu = null
	$Center.show()
	$Center/Content/Settings.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()
