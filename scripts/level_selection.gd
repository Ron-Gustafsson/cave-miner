class_name CaveLevelSelection
extends Control

const GAMEPLAY_SCENE: PackedScene = preload("res://scenes/gameplay.tscn")

var progress: CaveProgress = CaveProgress.new()


func _ready() -> void:
	progress.load_progress()
	$Center/Content/Back.pressed.connect(_on_back_pressed)
	for index in range(CaveLevelCatalog.count()):
		var button: Button = Button.new()
		button.name = "Level%d" % (index + 1)
		button.text = "Level %d" % (index + 1)
		var title: String = CaveLevelCatalog.level(index).resource_name
		if not title.is_empty():
			button.text += " · " + title
		if index > progress.unlocked_index:
			button.text += " - Locked"
			button.disabled = true
		elif progress.completed_indices.has(index):
			button.text += " - Completed"
		button.pressed.connect(_on_level_pressed.bind(index))
		$Center/Content/Levels.add_child(button)


func _on_level_pressed(index: int) -> void:
	var latest_progress: CaveProgress = CaveProgress.new()
	latest_progress.load_progress()
	if index < 0 or index >= CaveLevelCatalog.count() or index > latest_progress.unlocked_index:
		return
	var gameplay: CaveGameplay = GAMEPLAY_SCENE.instantiate()
	gameplay.starting_level_index = index
	call_deferred("_switch_to_gameplay", gameplay)


func _switch_to_gameplay(gameplay: CaveGameplay) -> void:
	var previous_scene: Node = get_tree().current_scene
	get_tree().root.add_child(gameplay)
	get_tree().current_scene = gameplay
	if previous_scene != null:
		previous_scene.queue_free()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
