extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var hearts: Node2D = gameplay.get_node("Hearts")
	var hud_lives: Label = gameplay.get_node("HUD/Root/LivesStatus")
	if gameplay.lives != 3 or hud_lives.text.count("♥") != 3 or hearts.get_child_count() != 0:
		_fail("A new game must start with three visible lives and no heart on level one.")
		return
	gameplay._load_level(1)
	if gameplay.lives != 3 or hearts.get_child_count() != 1:
		_fail("Level two must preserve lives and spawn one heart.")
		return
	var rat: CaveRat = gameplay.get_node("Rats").get_child(0)
	joe.position = rat.position
	for frame in range(3):
		await physics_frame
	if gameplay.lives != 2 or gameplay.invulnerable_seconds <= 0.0:
		_fail("Rat contact must cause one hit and start temporary immunity.")
		return
	var damage_sound: AudioStreamPlayer = gameplay.get_node("DamageSound")
	var game_over_sound: AudioStreamPlayer = gameplay.get_node("GameOverSound")
	if game_over_sound.playing or game_over_sound.stream == damage_sound.stream:
		_fail("Ordinary damage must use a separate sound from Game Over.")
		return
	var feedback: Control = gameplay.get_node("HUD/DamageFeedback")
	if feedback.remaining <= 0.0 or joe.hit_seconds <= 0.0:
		_fail("A rat hit must trigger the impact animation and Joe's visual recoil.")
		return
	if not damage_sound.playing or damage_sound.stream == gameplay.get_node("PickupSound").stream or damage_sound.stream.get_length() < 0.2:
		_fail("Losing a life to a rat must play a distinct impact sound.")
		return
	for frame in range(12):
		await physics_frame
	if gameplay.lives != 2:
		_fail("Continuous rat contact must not drain lives during immunity.")
		return
	gameplay._load_level(0)
	gameplay._load_level(1)
	if gameplay.lives != 2:
		_fail("Remaining lives must carry over to another level.")
		return
	joe.position = hearts.get_child(0).position
	for frame in range(3):
		await physics_frame
	if gameplay.lives != 3 or hearts.get_child_count() != 0 or hud_lives.text.count("♥") != 3:
		_fail("A heart must restore exactly one life and disappear.")
		return
	if not gameplay.get_node("PickupSound").playing:
		_fail("Collecting a heart must play the same success chime.")
		return
	gameplay._load_level(1)
	gameplay.lives = 5
	gameplay._update_lives()
	joe.position = hearts.get_child(0).position
	for frame in range(3):
		await physics_frame
	if gameplay.lives != 5 or hearts.get_child_count() != 1:
		_fail("A heart must wait if lives are at the maximum of five.")
		return
	joe.position = gameplay.get_node("Terrain").map_to_local(Vector2i(2, 2))
	gameplay.place_dynamite()
	if gameplay.dynamite_count != 4:
		_fail("A charge must be spent before retry.")
		return
	gameplay.lives = 3
	gameplay._update_lives()
	for hit in range(3):
		gameplay.invulnerable_seconds = 0.0
		gameplay.take_damage()
	if gameplay.lives != 0 or not joe.is_dead or gameplay.pause_menu == null or not paused:
		_fail("The third hit must stop Joe and open Game Over.")
		return
	var retry: Button = gameplay.pause_menu.get_node("Center/Content/Play")
	var continue_button: Button = gameplay.pause_menu.get_node("Center/Content/Continue")
	if retry.text != "Retry" or continue_button.visible:
		_fail("Game Over must offer Retry but not Continue.")
		return
	if gameplay.pause_menu.get_node("Center/Content/Restart").visible or not game_over_sound.playing or damage_sound.playing:
		_fail("Game Over must hide Restart Level and keep the final hit audible.")
		return
	for frame in range(5):
		await physics_frame
	if not game_over_sound.playing:
		_fail("The final hit sound must continue while Game Over is paused.")
		return
	for frame in range(40):
		await physics_frame
	if feedback.remaining > 0.0:
		_fail("The final hit overlay must finish during Game Over instead of freezing.")
		return
	retry.pressed.emit()
	if feedback.remaining > 0.0 or joe.hit_seconds > 0.0:
		_fail("Retry must clear the old damage feedback.")
		return
	if paused or gameplay.level_index != 1 or gameplay.lives != 3 or gameplay.dynamite_count != 5 or joe.is_dead or hearts.get_child_count() != 1 or gameplay.get_node("Dynamites").get_child_count() != 0 or gameplay.pause_menu != null:
		_fail("Retry must reset the same level with three lives and its pickup.")
		return
	gameplay.get_node("PickupSound").stop()
	gameplay.get_node("PickupSound").stream = null
	damage_sound.stop()
	damage_sound.stream = null
	for frame in range(25):
		await physics_frame
	print("PASS: rat contact, immunity, visible lives, heart cap, game over, same-level retry")
	quit()


func _fail(message: String) -> void:
	paused = false
	push_error(message)
	quit(1)
