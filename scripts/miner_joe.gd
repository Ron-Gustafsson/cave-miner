extends CharacterBody2D

@export var settings: GameSettings

var facing: Vector2 = Vector2.RIGHT
var drilling: bool = false
var drilling_fraction: float = 0.0
var damage_flash_seconds: float = 0.0
var is_dead: bool = false
@onready var drill_ray: RayCast2D = $DrillRay
@onready var terrain: CaveTerrain = get_parent().get_node("Terrain")
@onready var ambient_light: PointLight2D = $AmbientLight
@onready var headlamp: PointLight2D = $Headlamp
@onready var drill_sound: AudioStreamPlayer = $DrillSound
@onready var joystick: MinerJoystick = get_parent().get_node("HUD/Root/VirtualJoystick")


func _ready() -> void:
	ambient_light.texture = _make_light_texture(false)
	ambient_light.texture_scale = settings.tile_size * settings.ambient_light_range_tiles / 64.0
	headlamp.texture = _make_light_texture(true)
	headlamp.texture_scale = settings.tile_size * settings.headlamp_range_tiles / 128.0
	var drill_stream: AudioStreamWAV = load("res://assets/audio/drill_loop.wav")
	drill_stream.loop_end = roundi(drill_stream.get_length() * drill_stream.mix_rate)
	drill_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	drill_sound.stream = drill_stream


func _physics_process(delta: float) -> void:
	if damage_flash_seconds > 0.0:
		damage_flash_seconds = maxf(0.0, damage_flash_seconds - delta)
		modulate = Color(1.0, 0.45, 0.45) if int(damage_flash_seconds * 12.0) % 2 == 0 else Color.WHITE
	elif modulate != Color.WHITE:
		modulate = Color.WHITE
	if is_dead:
		velocity = Vector2.ZERO
		return
	var keyboard_direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction: Vector2 = (keyboard_direction + joystick.direction).limit_length(1.0)
	if direction != Vector2.ZERO and direction != facing:
		facing = direction
		headlamp.rotation = facing.angle()
		queue_redraw()

	if direction != Vector2.ZERO:
		drill_ray.target_position = direction * settings.tile_size * 0.8
		drill_ray.force_raycast_update()
		if drill_ray.is_colliding():
			var collision_point: Vector2 = drill_ray.get_collision_point()
			var cell: Vector2i = terrain.local_to_map(terrain.to_local(collision_point + direction * 2.0))
			if terrain.is_dirt(cell):
				var finished: bool = terrain.advance_drilling(cell, delta)
				drilling = not finished
				drilling_fraction = clampf(terrain.drill_progress.get(cell, 0.0) / settings.drill_duration_seconds, 0.0, 1.0) if drilling else 0.0
				if drilling and not drill_sound.playing:
					drill_sound.play()
				elif not drilling:
					drill_sound.stop()
				queue_redraw()
				velocity = Vector2.ZERO
				return

	if drilling:
		drilling = false
		drilling_fraction = 0.0
		drill_sound.stop()
		queue_redraw()
	velocity = direction * settings.player_speed_pixels_per_second()
	move_and_slide()


func show_damage(seconds: float) -> void:
	damage_flash_seconds = seconds
	if drilling:
		drilling = false
		drilling_fraction = 0.0
		drill_sound.stop()
		queue_redraw()


func reset_health_state() -> void:
	is_dead = false
	damage_flash_seconds = 0.0
	modulate = Color.WHITE
	drilling = false
	drilling_fraction = 0.0
	drill_sound.stop()
	queue_redraw()


func _draw() -> void:
	# Temporary shapes keep the helmet and large drill readable before final art.
	draw_circle(Vector2(0, 7), 24, Color("#3479a1"))
	draw_rect(Rect2(-20, -27, 40, 23), Color("#f5bf33"))
	draw_circle(Vector2(0, -6), 13, Color("#f6c898"))
	draw_circle(Vector2(5, -9), 2.5, Color("#332018"))
	draw_line(facing * 12.0, facing * 46.0, Color("#c9d2db"), 14.0)
	draw_circle(facing * 28.0, 10.0, Color("#d88135"))
	draw_circle(facing * 49.0, 5.0, Color("#e9ebed"))
	if drilling:
		var bar: Rect2 = Rect2(facing * 48.0 + Vector2(-23, -38), Vector2(46, 8))
		draw_rect(bar.grow(2.0), Color("#271e19"))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * drilling_fraction, bar.size.y)), Color("#ffc94a"))


func _make_light_texture(is_cone: bool) -> ImageTexture:
	var image_size: int = 256 if is_cone else 128
	var radius: float = image_size * 0.5
	var image: Image = Image.create(image_size, image_size, false, Image.FORMAT_RGBA8)
	for y in range(image_size):
		for x in range(image_size):
			var from_center: Vector2 = Vector2(x - radius, y - radius)
			var intensity: float = maxf(0.0, 1.0 - from_center.length() / radius)
			if is_cone:
				var angle: float = absf(from_center.angle())
				intensity *= maxf(0.0, 1.0 - angle / 0.65) if from_center.x > 0 else 0.0
			image.set_pixel(x, y, Color(intensity, intensity * 0.85, intensity * 0.63, 1.0))
	return ImageTexture.create_from_image(image)
