extends CharacterBody2D

@export var settings: GameSettings

var facing: Vector2 = Vector2.RIGHT
var drilling: bool = false
var drilling_fraction: float = 0.0
var damage_flash_seconds: float = 0.0
var is_dead: bool = false
var animation_time: float = 0.0
var hit_seconds: float = 0.0
var hit_direction: Vector2 = Vector2.LEFT
var drill_impact_position: Vector2 = Vector2.ZERO
var drill_burst_position: Vector2 = Vector2.ZERO
var drill_burst_direction: Vector2 = Vector2.RIGHT
var drill_burst_seconds: float = 0.0
const DRILL_BURST_DURATION: float = 0.36
const BEAM_HALF_ANGLE: float = 0.62
const HEARTBEAT_RANGE_TILES: float = 4.0
var pulse_intensity: float = 0.0
var pulse_phase: float = 0.0
@onready var heartbeat: AudioStreamPlayer = $Heartbeat
@onready var drill_ray: RayCast2D = $DrillRay
@onready var terrain: CaveTerrain = get_parent().get_node("Terrain")
@onready var ambient_light: PointLight2D = $AmbientLight
@onready var headlamp: PointLight2D = $Headlamp
@onready var drill_sound: AudioStreamPlayer = $DrillSound
@onready var joystick: MinerJoystick = get_parent().get_node("HUD/Root/VirtualJoystick")


func _ready() -> void:
	$Listener.make_current()
	ambient_light.texture = _make_light_texture(false)
	ambient_light.energy = 0.92
	headlamp.energy = 1.24
	headlamp.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	ambient_light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	ambient_light.texture_scale = settings.tile_size * settings.ambient_light_range_tiles / 64.0
	headlamp.texture = _make_light_texture(true)
	headlamp.texture_scale = settings.tile_size * settings.headlamp_range_tiles / 128.0
	var drill_stream: AudioStreamWAV = load("res://assets/audio/drill_loop.wav")
	drill_stream.loop_end = roundi(drill_stream.get_length() * drill_stream.mix_rate)
	drill_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	drill_sound.stream = drill_stream


func _physics_process(delta: float) -> void:
	animation_time += delta
	headlamp.energy = 1.24 + 0.025 * sin(animation_time * 4.2) + 0.018 * sin(animation_time * 11.7)
	hit_seconds = maxf(0.0, hit_seconds - delta)
	drill_burst_seconds = maxf(0.0, drill_burst_seconds - delta)
	queue_redraw()
	if damage_flash_seconds > 0.0:
		damage_flash_seconds = maxf(0.0, damage_flash_seconds - delta)
		modulate = Color(1.0, 0.45, 0.45) if int(damage_flash_seconds * 12.0) % 2 == 0 else Color.WHITE
		if hit_seconds > 0.19:
			modulate = Color(1.7, 1.4, 1.2)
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
				drill_impact_position = collision_point
				var finished: bool = terrain.advance_drilling(cell, delta)
				drilling = not finished
				drilling_fraction = clampf(terrain.drill_progress.get(cell, 0.0) / settings.drill_duration_seconds, 0.0, 1.0) if drilling else 0.0
				if finished:
					drill_burst_position = terrain.to_global(terrain.map_to_local(cell))
					drill_burst_direction = direction.normalized()
					drill_burst_seconds = DRILL_BURST_DURATION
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


func show_damage(seconds: float, source: Vector2 = Vector2.INF) -> void:
	damage_flash_seconds = seconds
	hit_seconds = 0.25
	hit_direction = (global_position - source).normalized() if source.is_finite() and source.distance_to(global_position) > 0.1 else -facing.normalized()
	queue_redraw()
	if drilling:
		drilling = false
		drilling_fraction = 0.0
		drill_sound.stop()
		queue_redraw()


func reset_health_state() -> void:
	stop_heartbeat()
	facing = Vector2.RIGHT
	headlamp.rotation = 0.0
	is_dead = false
	damage_flash_seconds = 0.0
	hit_seconds = 0.0
	modulate = Color.WHITE
	drilling = false
	drilling_fraction = 0.0
	drill_sound.stop()
	animation_time = 0.0
	drill_burst_seconds = 0.0
	queue_redraw()


func update_heartbeat(distance_tiles: float, delta: float) -> void:
	# Only the interval between pairs changes, keeping the two soft thuds low.
	var target: float = 0.0
	if distance_tiles < HEARTBEAT_RANGE_TILES:
		target = 0.18 + 0.82 * (1.0 - smoothstep(0.8, HEARTBEAT_RANGE_TILES, distance_tiles))
	var rate: float = 3.0 if target > pulse_intensity else 0.44
	if pulse_intensity == 0.0 and target > 0.0:
		pulse_phase = 1.0
	pulse_intensity = move_toward(pulse_intensity, target, rate * delta)
	if pulse_intensity == 0.0:
		return
	var beats_per_minute: float = lerpf(62.0, 144.0, pulse_intensity)
	pulse_phase += delta * beats_per_minute / 60.0
	if pulse_phase >= 1.0:
		pulse_phase = fmod(pulse_phase, 1.0)
		heartbeat.volume_db = lerpf(-33.0, -23.0, pulse_intensity)
		heartbeat.play()


func stop_heartbeat() -> void:
	heartbeat.stop()
	pulse_intensity = 0.0
	pulse_phase = 0.0


func _draw() -> void:
	_draw_dust()
	# Joe stays within the old gameplay silhouette; the drill is deliberately oversized.
	var moving: bool = velocity.length_squared() > 25.0 and not drilling
	var stride: float = sin(animation_time * 15.0) * 3.0 if moving else 0.0
	var bob: float = absf(sin(animation_time * 15.0)) * 1.5 if moving else sin(animation_time * 2.5) * 0.6
	var look: float = -1.0 if facing.x < -0.25 else 1.0
	_draw_boot(Vector2(-10.0, 21.0 + stride), bob)
	_draw_boot(Vector2(10.0, 21.0 - stride), bob)
	_draw_body(bob, look)
	_draw_drill(bob)
	if drill_burst_seconds > 0.0:
		_draw_drill_burst()
	if drilling:
		_draw_drilling_debris()
		var bar: Rect2 = Rect2(Vector2(-23, -48), Vector2(46, 7))
		draw_rect(bar.grow(2.0), Color("#271e19"))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * drilling_fraction, bar.size.y)), Color("#ffc94a"))


func _draw_boot(at: Vector2, bob: float) -> void:
	at += _hit_offset()
	var sole: Rect2 = Rect2(at.x - 9.0, at.y - bob, 20.0, 8.0)
	draw_rect(sole.grow(1.0), Color("#222a31"))
	draw_rect(sole, Color("#554638"))
	draw_line(sole.position + Vector2(2.0, 3.0), sole.position + Vector2(17.0, 3.0), Color("#9b7952"), 2.0)


func _draw_body(bob: float, look: float) -> void:
	draw_set_transform(Vector2(0.0, -bob) + _hit_offset(), 0.0, Vector2(look, 1.0))
	var outline: Color = Color("#26303a")
	# Broad shoulders, overalls, tool belt, and an asymmetric chest pocket.
	draw_circle(Vector2(-17, 7), 9.0, outline)
	draw_circle(Vector2(-17, 7), 6.5, Color("#df9641"))
	draw_circle(Vector2(0, 8), 23.0, outline)
	draw_circle(Vector2(0, 8), 20.0, Color("#326d89"))
	draw_rect(Rect2(-13, 0, 26, 19), Color("#256180"))
	draw_rect(Rect2(-16, 15, 32, 5), Color("#453b36"))
	draw_rect(Rect2(4, 14, 6, 8), Color("#f3c35b"))
	draw_line(Vector2(-9, -5), Vector2(-7, 11), Color("#eaa34b"), 4.0)
	draw_line(Vector2(9, -5), Vector2(7, 11), Color("#eaa34b"), 4.0)
	draw_rect(Rect2(-5, 6, 11, 8), Color("#1a4d6b"))
	draw_line(Vector2(-3, 8), Vector2(4, 8), Color("#6bafbd"), 1.5)
	# A visible face and expression survive the dark cave at gameplay zoom.
	draw_circle(Vector2(0, -13), 15.0, outline)
	draw_circle(Vector2(0, -13), 12.5, Color("#f6b982"))
	draw_arc(Vector2(1, -8), 5.0, 0.05, PI - 0.1, 10, Color("#89543a"), 2.0)
	draw_circle(Vector2(5, -15), 2.1, outline)
	draw_circle(Vector2(5.5, -15.5), 0.6, Color.WHITE)
	draw_line(Vector2(2, -21), Vector2(8, -20), Color("#6a422e"), 2.0)
	# Hard hat with a brim, raised crown, reflected rim, and front lamp.
	draw_rect(Rect2(-18, -29, 36, 12), outline)
	draw_rect(Rect2(-15, -29, 30, 12), Color("#f5b932"))
	draw_rect(Rect2(-10, -33, 22, 7), outline)
	draw_rect(Rect2(-8, -33, 18, 8), Color("#ffd354"))
	draw_line(Vector2(-9, -30), Vector2(5, -30), Color("#fff0a5"), 2.0)
	draw_rect(Rect2(-19, -20, 40, 5), outline)
	draw_rect(Rect2(-16, -20, 35, 3), Color("#e49c29"))
	draw_circle(Vector2(17, -25), 6.0, outline)
	draw_circle(Vector2(17, -25), 4.0, Color("#fff2a1"))
	draw_circle(Vector2(18, -26), 1.5, Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func _draw_drill(bob: float) -> void:
	var direction: Vector2 = facing.normalized()
	var rotation_offset: float = sin(animation_time * 27.0) * 0.035 if drilling else 0.0
	draw_set_transform(Vector2(8.0, 5.0 - bob) + _hit_offset(), direction.angle() + rotation_offset)
	var outline: Color = Color("#26303a")
	# The drill, grip, and hand are drawn over Joe's body in every direction.
	draw_circle(Vector2(0, 1), 8.0, outline)
	draw_circle(Vector2(0, 1), 5.0, Color("#dc9554"))
	draw_rect(Rect2(5, -9, 25, 19), outline)
	draw_rect(Rect2(8, -7, 20, 15), Color("#eaa344"))
	draw_rect(Rect2(10, -5, 10, 4), Color("#ffe187"))
	draw_rect(Rect2(15, 8, 8, 8), outline)
	draw_rect(Rect2(17, 8, 4, 6), Color("#a35b36"))
	draw_circle(Vector2(27, 0), 9.0, outline)
	draw_circle(Vector2(27, 0), 6.5, Color("#b9c9cf"))
	draw_circle(Vector2(27, 0), 3.0, Color("#7895a2"))
	draw_colored_polygon(PackedVector2Array([Vector2(32, -6), Vector2(44, -3), Vector2(49, 0), Vector2(44, 3), Vector2(32, 6)]), outline)
	draw_colored_polygon(PackedVector2Array([Vector2(34, -3), Vector2(43, -1), Vector2(46, 0), Vector2(43, 1), Vector2(34, 3)]), Color("#d9e8e9"))
	draw_line(Vector2(36, -4), Vector2(39, 3), Color("#7895a2"), 2.0)
	draw_line(Vector2(41, -2), Vector2(43, 1), Color("#7895a2"), 1.5)
	draw_set_transform(Vector2.ZERO)


func _draw_drilling_debris() -> void:
	var direction: Vector2 = facing.normalized()
	var sideways: Vector2 = Vector2(-direction.y, direction.x)
	var impact: Vector2 = to_local(drill_impact_position)
	var pulse: float = fposmod(animation_time * 11.0, 1.0)
	draw_arc(impact, 5.0 + pulse * 10.0, direction.angle() - PI * 0.5, direction.angle() + PI * 0.5, 12, Color(1.0, 0.75, 0.38, (1.0 - pulse) * 0.48), 2.0)
	for index in range(10):
		var travel: float = fposmod(animation_time * 5.0 + float(index) * 0.37, 1.0)
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var chip_position: Vector2 = impact - direction * (travel * 18.0) + sideways * side * (3.0 + travel * (12.0 + float(index % 3) * 2.0))
		var chip_color: Color = Color("#edc175") if index % 4 == 0 else Color("#aa7047")
		chip_color.a = (1.0 - travel) * 0.9
		draw_circle(chip_position, (2.6 - travel) if index % 4 == 0 else (2.0 - travel), chip_color)
	for index in range(4):
		var age: float = fposmod(animation_time * 3.2 + float(index) * 0.29, 1.0)
		var offset: float = -1.0 if index % 2 == 0 else 1.0
		var dust_position: Vector2 = impact - direction * (age * 21.0 + 5.0) + sideways * offset * (5.0 + age * 10.0)
		draw_circle(dust_position, 2.0 + age * 5.0, Color(0.75, 0.58, 0.4, (1.0 - age) * 0.3))


func _hit_offset() -> Vector2:
	return hit_direction * sin((1.0 - hit_seconds / 0.25) * PI) * (hit_seconds / 0.25) * 7.0


func _draw_drill_burst() -> void:
	var age: float = 1.0 - drill_burst_seconds / DRILL_BURST_DURATION
	var center: Vector2 = to_local(drill_burst_position)
	var sideways: Vector2 = Vector2(-drill_burst_direction.y, drill_burst_direction.x)
	draw_arc(center, 8.0 + age * 24.0, 0.0, TAU, 24, Color(0.93, 0.68, 0.36, (1.0 - age) * 0.55), 3.0 * (1.0 - age) + 0.5)
	for index in range(12):
		var side: float = (float(index % 5) - 2.0) / 2.0
		var spread: Vector2 = -drill_burst_direction * (12.0 + float(index % 4) * 7.0) + sideways * side * (14.0 + float(index % 3) * 5.0)
		var piece_position: Vector2 = center + spread * age + Vector2(0.0, 10.0 * age * age)
		var color: Color = Color("#edbe75") if index % 3 == 0 else Color("#9b6641")
		color.a = 1.0 - age
		draw_circle(piece_position, (3.5 if index % 3 == 0 else 2.5) * (1.0 - age * 0.45), color)


func lamp_visibility(offset: Vector2, beam_only: bool = false) -> float:
	var distance: float = offset.length() / settings.tile_size
	var near: float = 0.0 if beam_only else 1.0 - smoothstep(0.9, settings.ambient_light_range_tiles, distance)
	var beam: float = 1.0 - smoothstep(0.32, BEAM_HALF_ANGLE, absf(facing.angle_to(offset)))
	return maxf(near, beam * (1.0 - smoothstep(3.0, settings.headlamp_range_tiles, distance)))


func _draw_dust() -> void:
	# World-anchored motes drift independently of the lamp direction.
	var span: float = settings.headlamp_range_tiles * settings.tile_size
	for i in range(72):
		var offset: Vector2 = Vector2(i * 143.7 + 7.0 * sin(animation_time + i), i * 87.6 - animation_time * (3 + i % 6)) - global_position
		offset = (offset + Vector2.ONE * span).posmod(span * 2.0) - Vector2.ONE * span
		var alpha: float = lamp_visibility(offset)
		if alpha > 0.0:
			draw_circle(offset, 0.65 + (i % 3) * 0.28, Color(1.0,0.88,0.65,alpha * 0.48), true, -1.0, true)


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
				intensity = (1.0 - smoothstep(0.12, 1.0, from_center.length() / radius)) * (1.0 - smoothstep(0.09, BEAM_HALF_ANGLE, angle))
			var tint: Color = Color(1.0,0.86,0.65) if is_cone else Color(0.86,0.91,1.0)
			image.set_pixel(x, y, Color(tint.r * intensity, tint.g * intensity, tint.b * intensity, 1.0))
	return ImageTexture.create_from_image(image)
