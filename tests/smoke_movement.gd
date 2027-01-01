extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame

	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var starting_position: Vector2 = joe.position
	Input.action_press("ui_right")
	for frame in range(12):
		await physics_frame
	Input.action_release("ui_right")

	if joe.position.x <= starting_position.x or absf(joe.position.y - starting_position.y) > 0.1:
		push_error("Joe must move right without gravity.")
		quit(1)
		return

	Input.action_press("ui_right")
	Input.action_press("ui_up")
	await physics_frame
	var diagonal_speed: float = joe.velocity.length()
	Input.action_release("ui_up")
	Input.action_release("ui_right")
	if absf(diagonal_speed - 192.0) > 0.5:
		push_error("Diagonal movement must have the configured speed.")
		quit(1)
		return

	Input.action_press("ui_left")
	for frame in range(60):
		await physics_frame
	Input.action_release("ui_left")
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var wall: Vector2i = Vector2i(1, 3)
	var boundary: float = terrain.map_to_local(wall).x + terrain.settings.tile_size * 0.5
	var radius: float = joe.get_node("CollisionShape2D").shape.radius
	if not terrain.is_rock(wall) or absf(joe.position.x - boundary - radius) > 0.5:
		push_error("Joe must stop against the starting chamber's rock wall.")
		quit(1)
		return

	gameplay.queue_free()
	for frame in range(25):
		await physics_frame
	print("PASS: four-direction movement, no gravity, normalized diagonal speed, rock boundary")
	quit()
