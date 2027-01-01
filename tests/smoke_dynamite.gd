extends SceneTree

const ARENA: CaveLevel = preload("res://tests/fixtures/mechanics.tres")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var dynamites: Node2D = gameplay.get_node("Dynamites")
	if gameplay.dynamite_count != 5 or gameplay.get_node("HUD/Root/DynamiteStatus").text != "Dynamite: 5":
		_fail("A level must start with five visible dynamite charges.")
		return
	gameplay.get_node("HUD/Root/Throw").pressed.emit()
	gameplay.get_node("HUD/Root/Place").pressed.emit()
	var key_press: InputEventKey = InputEventKey.new()
	key_press.pressed = true
	key_press.physical_keycode = KEY_T
	gameplay._unhandled_input(key_press)
	key_press.physical_keycode = KEY_P
	gameplay._unhandled_input(key_press)
	gameplay.throw_dynamite()
	if gameplay.dynamite_count != 0 or dynamites.get_child_count() != 5:
		_fail("Throw must stop when the inventory reaches zero.")
		return
	gameplay.place_dynamite()
	if dynamites.get_child_count() != 5:
		_fail("Place must not create free dynamite.")
		return
	gameplay._setup_level(1, ARENA)
	if gameplay.dynamite_count != 5 or dynamites.get_child_count() != 0:
		_fail("A new level must restore five charges and remove old ones.")
		return
	joe.position = terrain.map_to_local(Vector2i(8, 4))
	joe.facing = Vector2.UP
	gameplay.throw_dynamite()
	var thrown: CaveDynamite = dynamites.get_child(0)
	for frame in range(30):
		await physics_frame
	if thrown.position.y < terrain.map_to_local(Vector2i(8, 4)).y - 32.0 or thrown.flight_seconds > 0.0:
		_fail("A thrown charge must stop at Rock instead of crossing it.")
		return
	gameplay._setup_level(1, ARENA)
	var rat: CaveRat = gameplay.get_node("Rats").get_child(0)
	gameplay.detonate_dynamite(rat.global_position)
	if rat.state != CaveRat.State.DEAD:
		_fail("A blast must kill a rat within range.")
		return
	gameplay._setup_level(1, ARENA)
	rat = gameplay.get_node("Rats").get_child(0)
	rat.position = terrain.map_to_local(Vector2i(8, 2))
	var blocked_center: Vector2 = terrain.map_to_local(Vector2i(8, 4)) + Vector2(0, -25)
	if blocked_center.distance_to(rat.position) > joe.settings.tile_size * joe.settings.dynamite_radius_tiles:
		_fail("The Rock cover test must be inside the blast radius.")
		return
	gameplay.detonate_dynamite(blocked_center)
	if rat.state == CaveRat.State.DEAD or not terrain.is_rock(Vector2i(8, 3)):
		_fail("Rock must block blast damage and remain intact.")
		return
	gameplay._setup_level(1, ARENA)
	# Keep rat contact from granting immunity before the self-damage check.
	for enemy: CaveRat in gameplay.get_node("Rats").get_children():
		enemy.set_physics_process(false)
	joe.position = terrain.map_to_local(Vector2i(11, 4))
	if not terrain.is_dirt(Vector2i(11, 5)):
		_fail("The target Dirt tile must exist before the test.")
		return
	gameplay.place_dynamite()
	var placed: CaveDynamite = dynamites.get_child(0)
	var pickup: CaveDynamitePickup = gameplay.get_node("DynamitePickups").get_child(0)
	if placed.flight_velocity != Vector2.ZERO or placed.get_node("ExplosionSound").stream == null or placed.fuse_seconds <= 0.0 or placed.get_node("FuseGlow").texture != pickup.get_node("Glow").texture:
		_fail("Place must leave a stationary charge with a timer and sound.")
		return
	for frame in range(10):
		await physics_frame
	gameplay.get_node("HUD/Root/Back").pressed.emit()
	var paused_fuse: float = placed.fuse_seconds
	for frame in range(10):
		await physics_frame
	if absf(placed.fuse_seconds - paused_fuse) > 0.001:
		_fail("Pausing must stop the dynamite timer.")
		return
	gameplay.pause_menu.get_node("Center/Content/Continue").pressed.emit()
	if gameplay.lives != 3 or gameplay.invulnerable_seconds > 0.0:
		_fail("Joe must be vulnerable before the blast.")
		return
	for frame in range(100):
		await physics_frame
	if not placed.exploded or not placed.get_node("ExplosionLight").enabled or terrain.is_dirt(Vector2i(11, 5)) or terrain.navigation_grid.is_point_solid(Vector2i(11, 5)) or gameplay.lives != 2 or not gameplay.get_node("DamageSound").playing:
		_fail("Explosion must show light, remove Dirt, update navigation and damage Joe once.")
		return
	if placed.get_node("ExplosionSound").stream.get_length() < 1.0 or placed.blast_limits.size() != placed.BLAST_SEGMENTS or not placed.explosion_light.shadow_enabled:
		_fail("The new blast must have its full sound tail and wall-aware visuals and light.")
		return
	gameplay.get_node("HUD/Root/Back").pressed.emit()
	var paused_blast: float = placed.blast_seconds
	for frame in range(10):
		await physics_frame
	if not is_equal_approx(placed.blast_seconds, paused_blast):
		_fail("The blast animation must freeze in the ordinary pause menu.")
		return
	gameplay.pause_menu.get_node("Center/Content/Continue").pressed.emit()
	for frame in range(80):
		await physics_frame
	if dynamites.get_child_count() != 0 or gameplay.lives != 2:
		_fail("An explosion must finish and must not deal repeated damage.")
		return
	gameplay._load_level(0)
	gameplay.lives = 1
	gameplay.place_dynamite()
	var fatal_charge: CaveDynamite = dynamites.get_child(0)
	fatal_charge.fuse_seconds = 0.01
	for frame in range(3):
		await physics_frame
	if not paused or not fatal_charge.exploded or fatal_charge.explosion_sound.process_mode != Node.PROCESS_MODE_ALWAYS or not fatal_charge.explosion_sound.playing:
		_fail("A fatal blast must keep its explosion sound running during Game Over.")
		return
	for frame in range(80):
		await physics_frame
	if dynamites.get_child_count() != 0:
		_fail("The fatal blast must clean up even while Game Over is paused.")
		return
	paused = false
	gameplay.queue_free()
	for frame in range(25):
		await physics_frame
	print("PASS: five charges, throw collision, place timer, blast cover, rat damage, Dirt, light, self-damage")
	quit()


func _fail(message: String) -> void:
	paused = false
	push_error(message)
	quit(1)
