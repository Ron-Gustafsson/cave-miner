extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game: CaveGameplay = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(game)
	game._setup_level(1, preload("res://tests/fixtures/mechanics.tres"))
	var rat: CaveRat = game.get_node("Rats").get_child(0)
	rat.set_physics_process(false)
	var joe: CharacterBody2D = game.get_node("MinerJoe")
	var terrain: CaveTerrain = game.get_node("Terrain")
	joe.position = terrain.map_to_local(Vector2i(4, 6))
	joe.facing = Vector2.UP
	rat.position = terrain.map_to_local(Vector2i(4, 4))
	for frame in range(3):
		await physics_frame
	if rat.visible:
		push_error("A dirt wall must conceal a rat inside the beam.")
		quit(1)
		return
	# Rebuilding a whole physics quadrant can briefly remove unrelated walls.
	terrain.remove_dirt(Vector2i(3, 2))
	game._update_visibility()
	if rat.visible or rat._can_see_player():
		push_error("Drilling elsewhere must preserve cover in the same physics frame.")
		quit(1)
		return
	terrain.remove_dirt(Vector2i(4, 5))
	for frame in range(3):
		await physics_frame
	if not rat.visible or rat.modulate.a < 0.9:
		push_error("Opening the tunnel must reveal the rat.")
		quit(1)
		return
	joe.facing = Vector2.DOWN
	await physics_frame
	await physics_frame
	if not rat.visible or rat.self_modulate.a <= 0.0:
		push_error("A recently illuminated rat must fade gradually behind Joe.")
		quit(1)
		return
	rat.position = joe.position + Vector2.UP * 50.0
	await physics_frame
	await physics_frame
	if not rat.visible:
		push_error("A nearby rat must be visible before contact.")
		quit(1)
		return
	print("PASS: dirt cover, opened tunnel, lamp direction and close contact")
	quit()
