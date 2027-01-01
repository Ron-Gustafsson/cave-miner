extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var pickups: Node2D = gameplay.get_node("DynamitePickups")
	if pickups.get_child_count() != 0:
		_fail("Level one must not spawn extra dynamite.")
		return
	var level: CaveLevel = preload("res://tests/fixtures/mechanics.tres")
	gameplay._setup_level(1, level)
	gameplay.invulnerable_seconds = 1000.0
	if not level.is_valid() or level.dynamite_cells.size() != 3 or pickups.get_child_count() != 3 or gameplay.dynamite_count != 5:
		_fail("The test arena must contain three distinct pickups and start with five charges.")
		return
	var animated_items: Array[Area2D] = [gameplay.get_node("Key"), gameplay.get_node("Hearts").get_child(0), pickups.get_child(0)]
	for item in animated_items:
		var original_position: Vector2 = item.position
		item.global_position = terrain.to_global(terrain.map_to_local(Vector2i(2, 6)))
		joe.global_position = terrain.to_global(terrain.map_to_local(Vector2i(3, 6)))
		for frame in range(14):
			await physics_frame
		if item.animation.proximity < 0.4 or item.scale != Vector2.ONE or item.position != terrain.map_to_local(Vector2i(2, 6)):
			_fail("Nearby collectibles must animate without moving or scaling their collection area.")
			return
		item.global_position = terrain.to_global(terrain.map_to_local(Vector2i(4, 4)))
		joe.global_position = terrain.to_global(terrain.map_to_local(Vector2i(4, 6)))
		for frame in range(14):
			await physics_frame
		if item.animation.proximity > 0.01:
			_fail("Dirt between Joe and an item must suppress the approach animation.")
			return
		item.position = original_position
	for index in range(3):
		var target_cell: Vector2i = level.dynamite_cells[index]
		var collectible: CaveDynamitePickup = pickups.get_child(0)
		var light: PointLight2D = collectible.get_node("Glow")
		if light.texture == null or gameplay.get_node("PickupSound").stream == null or gameplay.get_node("PickupSound").stream.get_length() < 0.3:
			_fail("A pickup must have a warm light and a shared success chime.")
			return
		var glow_color: Color = light.texture.get_image().get_pixel(48, 48)
		if glow_color.g < 0.7 or glow_color.b > 0.5:
			_fail("The pickup glow must be yellow rather than red.")
			return
		joe.position = terrain.map_to_local(target_cell)
		for frame in range(3):
			await physics_frame
		var expected_count: int = 6 + index
		if gameplay.dynamite_count != expected_count or pickups.get_child_count() != 2 - index or gameplay.get_node("HUD/Root/DynamiteStatus").text != "Dynamite: %d" % expected_count:
			_fail("Each pickup must add exactly one charge, update the HUD and disappear.")
			return
		if not gameplay.get_node("PickupSound").playing:
			_fail("The collection sound must keep playing after the pickup disappears.")
			return
		await physics_frame
		if gameplay.dynamite_count != expected_count:
			_fail("A collected pickup must not be counted twice.")
			return
	gameplay._load_level(1)
	var mine: CaveLevel = CaveLevelCatalog.level(1)
	if mine.dynamite_cells.is_empty() or pickups.get_child_count() != mine.dynamite_cells.size():
		_fail("Level two must spawn its extra dynamite.")
		return
	joe.position = terrain.map_to_local(mine.dynamite_cells[0])
	for frame in range(3):
		await physics_frame
	if gameplay.dynamite_count != 6 or pickups.get_child_count() != mine.dynamite_cells.size() - 1:
		_fail("The first extra charge in level two must increase the inventory to six.")
		return
	for hit in range(3):
		gameplay.invulnerable_seconds = 0.0
		gameplay.take_damage()
	if gameplay.pause_menu == null:
		_fail("Game Over must open before retrying the pickups.")
		return
	gameplay.pause_menu.get_node("Center/Content/Play").pressed.emit()
	if paused or gameplay.level_index != 1 or gameplay.dynamite_count != 5 or pickups.get_child_count() != mine.dynamite_cells.size():
		_fail("Retrying the level must restore its pickups and initial inventory.")
		return
	gameplay.get_node("PickupSound").stop()
	gameplay.get_node("PickupSound").stream = null
	for frame in range(25):
		await physics_frame
	print("PASS: three reachable pickups, +1 each, no duplicate collection, HUD and level reset")
	quit()


func _fail(message: String) -> void:
	paused = false
	push_error(message)
	quit(1)
