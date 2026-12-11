class_name CaveDynamite
extends Node2D

static var cached_light_texture: ImageTexture
static var cached_explosion_sound: AudioStreamWAV

@export var settings: GameSettings

var flight_velocity: Vector2 = Vector2.ZERO
var flight_seconds: float = 0.0
var fuse_seconds: float = 0.0
var blast_seconds: float = 0.0
var exploded: bool = false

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
	explosion_light.enabled = false
	if cached_explosion_sound == null:
		cached_explosion_sound = _make_explosion_sound()
	explosion_sound.stream = cached_explosion_sound
	queue_redraw()


func _physics_process(delta: float) -> void:
	if exploded:
		blast_seconds -= delta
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
		blast_seconds = 0.4
		fuse_glow.enabled = false
		explosion_light.enabled = true
		explosion_sound.play()
		get_parent().get_parent().detonate_dynamite(global_position)
	queue_redraw()


func _draw() -> void:
	if exploded:
		var radius: float = settings.tile_size * settings.dynamite_radius_tiles * (1.0 - blast_seconds / 0.4)
		draw_arc(Vector2.ZERO, maxf(radius, 1.0), 0.0, TAU, 48, Color(1.0, 0.72, 0.3, blast_seconds / 0.4), 9.0)
		return
	CaveDynamitePickup.draw_stick(self)
	draw_circle(Vector2(0, 30), 11.0, Color(0.08, 0.06, 0.05, 0.85))
	draw_string(ThemeDB.fallback_font, Vector2(-5, 36), str(ceili(fuse_seconds)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)


func _make_explosion_sound() -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var sample_count: int = 7718
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(sample_count * 2)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 3184
	for sample_index in range(sample_count):
		var fade: float = pow(1.0 - float(sample_index) / float(sample_count), 2.0)
		var rumble: float = sin(float(sample_index) * TAU * 82.0 / 22050.0) * 0.45
		var sample: int = roundi(clampf((rumble + random.randf_range(-0.55, 0.55)) * fade, -1.0, 1.0) * 22000.0)
		samples.encode_s16(sample_index * 2, sample)
	stream.data = samples
	return stream
