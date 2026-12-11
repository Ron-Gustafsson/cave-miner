extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gameplay: Node2D = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(gameplay)
	await physics_frame

	var joystick: MinerJoystick = gameplay.get_node("HUD/Root/VirtualJoystick")
	var joe: CharacterBody2D = gameplay.get_node("MinerJoe")
	var terrain: CaveTerrain = gameplay.get_node("Terrain")
	var center: Vector2 = joystick.global_position + joystick.size * 0.5
	var first_touch: InputEventScreenTouch = InputEventScreenTouch.new()
	first_touch.index = 3
	first_touch.pressed = true
	first_touch.position = center + Vector2(70, 0)
	joystick._input(first_touch)
	if joystick.active_touch_index != 3 or joystick.direction.x < 0.9:
		_fail("The first touch must control the joystick.")
		return

	var second_touch: InputEventScreenTouch = InputEventScreenTouch.new()
	second_touch.index = 4
	second_touch.pressed = true
	second_touch.position = center + Vector2(-60, 0)
	joystick._input(second_touch)
	if joystick.direction.x < 0.9:
		_fail("A second touch must not steal the joystick.")
		return
	second_touch.pressed = false
	joystick._input(second_touch)
	if joystick.active_touch_index != 3:
		_fail("Releasing another touch must keep joystick control.")
		return
	var drag: InputEventScreenDrag = InputEventScreenDrag.new()
	drag.index = 3
	drag.position = center + Vector2(0, -70)
	joystick._input(drag)
	if joystick.direction.y > -0.9:
		_fail("Dragging the active touch must change direction.")
		return
	drag.position = center + Vector2(70, 0)
	joystick._input(drag)

	var starting_x: float = joe.position.x
	for frame in range(10):
		await physics_frame
	if joe.position.x <= starting_x:
		_fail("Joystick input must move Joe.")
		return

	first_touch.pressed = false
	joystick._input(first_touch)
	if joystick.direction != Vector2.ZERO or joystick.active_touch_index != -1:
		_fail("Releasing the active touch must stop joystick input.")
		return
	if terrain.tile_set.get_occlusion_layers_count() != 1 or joe.get_node("Headlamp").texture == null:
		_fail("Terrain occlusion and headlamp must be configured.")
		return

	print("PASS: joystick moves Joe, separate touches stay independent, light and occlusion configured")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
