class_name CaveDynamite
extends Node2D

static var cached_light_texture: ImageTexture
static var cached_explosion_sound: AudioStreamWAV
const BLAST_DURATION: float = 1.15
const BLAST_SEGMENTS: int = 48

@export var settings: GameSettings

var flight_velocity: Vector2 = Vector2.ZERO
var flight_seconds: float = 0.0
var fuse_seconds: float = 0.0
var blast_seconds: float = 0.0
var exploded: bool = false
var blast_limits: PackedFloat32Array = PackedFloat32Array()

@onready var explosion_light: PointLight2D = $ExplosionLight
@onready var explosion_sound: AudioStreamPlayer2D = $ExplosionSound
@onready var fuse_glow: PointLight2D = $FuseGlow


func configure(direction: Vector2, thrown: bool) -> void:
	fuse_seconds = settings.dynamite_fuse_seconds
	if thrown:
		flight_velocity = direction.normalized() * settings.dynamite_throw_speed
		flight_seconds = settings.dynamite_throw_seconds


func _ready() -> void:
	fuse_glow.texture = CaveDynamitePickup.get_glow_texture()
	if cached_light_texture == null:
		var image: Image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in range(64):
			for x in range(64):
				var strength: float = maxf(0.0, 1.0 - Vector2(x - 32, y - 32).length() / 32.0)
				image.set_pixel(x, y, Color(1.0, 0.68, 0.32, strength))
		cached_light_texture = ImageTexture.create_from_image(image)
	explosion_light.texture = cached_light_texture
	explosion_light.texture_scale = settings.tile_size * settings.dynamite_radius_tiles * 2.0 / 64.0
	explosion_light.energy = 2.0
	explosion_light.shadow_enabled = true
	explosion_light.enabled = false
	if cached_explosion_sound == null:
		cached_explosion_sound = _make_explosion_sound()
	explosion_sound.stream = cached_explosion_sound
	queue_redraw()


func _physics_process(delta: float) -> void:
	if exploded:
		if get_tree().paused and get_parent().get_parent().lives > 0:
			return
		blast_seconds -= delta
		explosion_light.energy = 2.6 * pow(maxf(blast_seconds / BLAST_DURATION, 0.0), 3.0)
		if blast_seconds <= 0.0:
			queue_free()
		else:
			queue_redraw()
		return
	if flight_seconds > 0.0:
		var movement: Vector2 = flight_velocity * minf(delta, flight_seconds)
		var ray: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, global_position + movement, 1)
		var collision: Dictionary = get_world_2d().direct_space_state.intersect_ray(ray)
		if collision.is_empty():
			global_position += movement
			flight_seconds -= delta
		else:
			global_position = collision["position"] - flight_velocity.normalized() * 8.0
			flight_seconds = 0.0
	fuse_seconds -= delta
	if fuse_seconds <= 0.0:
		exploded = true
		blast_seconds = BLAST_DURATION
		fuse_glow.enabled = false
		explosion_light.enabled = true
		explosion_sound.play()
		get_parent().get_parent().detonate_dynamite(global_position)
		_cache_blast_limits()
		# Only the already-triggered effect may finish during Game Over.
		process_mode = Node.PROCESS_MODE_ALWAYS
		explosion_sound.process_mode = Node.PROCESS_MODE_ALWAYS if get_parent().get_parent().lives <= 0 else Node.PROCESS_MODE_PAUSABLE
	queue_redraw()


func _draw() -> void:
	if exploded:
		_draw_explosion()
		return
	CaveDynamitePickup.draw_stick(self)
	draw_circle(Vector2(0, 30), 11.0, Color(0.08, 0.06, 0.05, 0.85))
	draw_string(ThemeDB.fallback_font, Vector2(-5, 36), str(ceili(fuse_seconds)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)


func _make_explosion_sound() -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var sample_count: int = 24255
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(sample_count * 2)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 3184
	var bass_phase: float = 0.0
	var filtered_noise: float = 0.0
	for sample_index in range(sample_count):
		var seconds: float = float(sample_index) / 22050.0
		var noise: float = random.randf_range(-1.0, 1.0)
		filtered_noise = lerpf(filtered_noise, noise, 0.1)
		bass_phase += TAU * (42.0 + 100.0 * exp(-seconds * 15.0)) / 22050.0
		var crack: float = noise * exp(-seconds * 32.0) * 0.42
		var body: float = sin(bass_phase) * exp(-seconds * 5.5) * 0.44
		var rubble: float = filtered_noise * exp(-seconds * 3.8) * (0.9 + 0.25 * sin(seconds * 97.0))
		var tail: float = sin(TAU * 67.0 * seconds) * exp(-seconds * 4.5) * 0.12
		var envelope: float = minf(seconds * 1100.0, 1.0) * minf((1.1 - seconds) * 25.0, 1.0)
		var sample: int = roundi(clampf((crack + body + rubble + tail) * envelope, -0.95, 0.95) * 26000.0)
		samples.encode_s16(sample_index * 2, sample)
	stream.data = samples
	return stream


func _cache_blast_limits() -> void:
	var radius: float = settings.tile_size * settings.dynamite_radius_tiles
	for index in range(BLAST_SEGMENTS):
		var direction: Vector2 = Vector2.from_angle(float(index) * TAU / BLAST_SEGMENTS)
		var ray: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, global_position + direction * radius, 1)
		var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(ray)
		blast_limits.append(maxf(0.0, global_position.distance_to(hit["position"]) - 2.0) if not hit.is_empty() else radius)


func _blast_outline(radius: float, ripple: float = 0.0) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index in range(BLAST_SEGMENTS):
		var angle: float = float(index) * TAU / BLAST_SEGMENTS
		var extent: float = radius * (1.0 + sin(angle * 7.0 + blast_seconds * 12.0) * ripple)
		points.append(Vector2.from_angle(angle) * minf(extent, blast_limits[index]))
	return points


func _draw_explosion() -> void:
	if blast_limits.size() != BLAST_SEGMENTS:
		return
	var age: float = maxf(0.001, BLAST_DURATION - blast_seconds)
	var progress: float = age / BLAST_DURATION
	var radius: float = settings.tile_size * settings.dynamite_radius_tiles
	var fire: float = maxf(0.0, 1.0 - age / 0.48)
	var expansion: float = 1.0 - exp(-age * 17.0)
	# Cached wall distances keep the shock wave and flame inside open space.
	if age < 0.35:
		var wave: PackedVector2Array = _blast_outline(radius * minf(age / 0.27, 1.0))
		wave.append(wave[0])
		draw_polyline(wave, Color(1.0, 0.84, 0.48, (1.0 - age / 0.35) * 0.8), 4.0, true)
	if fire > 0.0:
		draw_colored_polygon(_blast_outline(radius * 0.66 * expansion, 0.17), Color(0.95, 0.25, 0.08, fire * 0.85))
		draw_colored_polygon(_blast_outline(radius * 0.49 * expansion, 0.12), Color(1.0, 0.62, 0.13, fire * 0.95))
		draw_colored_polygon(_blast_outline(radius * 0.27 * expansion, 0.08), Color(1.0, 0.94, 0.62, fire))
	for index in range(24):
		var direction: Vector2 = Vector2.from_angle(float(index) * TAU / 24.0)
		var limit: float = blast_limits[index * 2]
		var distance: float = minf(radius * (0.35 + float(index % 5) * 0.12) * (1.0 - exp(-age * 6.0)), limit)
		var particle: Vector2 = direction * distance
		var spark_color: Color = Color(1.0, 0.71, 0.24, pow(1.0 - progress, 2.0))
		draw_line(particle - direction * minf(8.0 * (1.0 - progress), distance), particle, spark_color, 2.0, true)
		if index % 3 == 0 and age > 0.12:
			var puff_radius: float = minf(5.0 + progress * 13.0, maxf(0.0, limit - distance) * 0.4)
			if puff_radius > 0.5:
				draw_circle(particle * 0.75, puff_radius, Color(0.34, 0.27, 0.24, sin(progress * PI) * 0.3))
