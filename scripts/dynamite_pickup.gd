class_name CaveDynamitePickup
extends Area2D

static var cached_glow_texture: ImageTexture

@onready var glow: PointLight2D = $Glow


func _ready() -> void:
	glow.texture = get_glow_texture()


static func get_glow_texture() -> ImageTexture:
	if cached_glow_texture == null:
		var image: Image = Image.create(96, 96, false, Image.FORMAT_RGBA8)
		for y in range(96):
			for x in range(96):
				var offset: Vector2 = Vector2(x - 48, y - 48)
				var along_stick: float = (offset.x - offset.y) / sqrt(2.0)
				var across_stick: float = (offset.x + offset.y) / sqrt(2.0)
				var distance: float = Vector2(along_stick / 43.0, across_stick / 27.0).length()
				var strength: float = pow(maxf(0.0, 1.0 - distance), 2.0) * 0.72
				image.set_pixel(x, y, Color(1.0, 0.82, 0.32, strength))
		cached_glow_texture = ImageTexture.create_from_image(image)
	return cached_glow_texture


func _draw() -> void:
	draw_stick(self)


static func draw_stick(canvas: CanvasItem, size: float = 0.82) -> void:
	# A small diagonal TNT stick with a dark opening and curved striped fuse.
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(size, size))
	canvas.draw_circle(Vector2.ZERO, 26.0, Color(1.0, 0.75, 0.28, 0.09))
	canvas.draw_set_transform(Vector2.ZERO, -PI / 4.0, Vector2(size, size))
	var outline: Color = Color("#211b1b")
	canvas.draw_rect(Rect2(-26, -11, 51, 22), outline)
	canvas.draw_circle(Vector2(-26, 0), 11.0, outline)
	canvas.draw_circle(Vector2(25, 0), 11.0, outline)
	canvas.draw_rect(Rect2(-26, -8, 51, 16), Color("#ee3542"))
	canvas.draw_circle(Vector2(-26, 0), 8.0, Color("#d92938"))
	canvas.draw_circle(Vector2(25, 0), 8.0, Color("#fa3947"))
	canvas.draw_line(Vector2(-27, -5), Vector2(15, -5), Color("#ff7176"), 3.0)
	canvas.draw_line(Vector2(-25, 7), Vector2(19, 7), Color("#b92332"), 2.0)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(-19, 5), "TNT", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	canvas.draw_circle(Vector2(25, 0), 8.5, outline)
	canvas.draw_circle(Vector2(25, 0), 6.0, Color("#432125"))
	var fuse: PackedVector2Array = PackedVector2Array([
		Vector2(25, -1), Vector2(31, -5), Vector2(38, -7), Vector2(45, -5),
		Vector2(50, 0), Vector2(52, 7), Vector2(50, 14),
	])
	canvas.draw_polyline(fuse, Color("#9e592a"), 6.0, true)
	canvas.draw_polyline(fuse, Color("#e1aa56"), 4.0, true)
	for mark in [Vector2(34, -6), Vector2(42, -6), Vector2(49, -1), Vector2(52, 7)]:
		canvas.draw_line(mark + Vector2(-1, -2), mark + Vector2(1, 2), Color("#ae7136"), 2.0)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
