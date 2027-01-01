extends Node2D

# Bake material and edge variations once. Light and shadows still apply in world space.
const VARIANTS: int = 12
const TILE: int = 64
const PADDING: int = 4
const STRIDE: int = TILE + PADDING * 2
const EDGE: Rect2 = Rect2(-36, -56, STRIDE, 40)
const ATLAS_SCALE: float = 1.5
const WET_CEILING_ROW: int = 4
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	var cache: SubViewport = get_viewport()
	cache.size = Vector2i(Vector2(STRIDE * VARIANTS, STRIDE * 2 + EDGE.size.y * (WET_CEILING_ROW + 1)) * ATLAS_SCALE)
	scale = Vector2.ONE * ATLAS_SCALE


func _draw() -> void:
	rng.seed = 4198
	for variant in range(VARIANTS):
		var x: float = variant * STRIDE + STRIDE * 0.5
		draw_set_transform(Vector2(x, STRIDE * 0.5))
		draw_rect(Rect2(-33, -33, 66, 66), Color("#b96134"))
		_draw_clay()
		draw_set_transform(Vector2(x, STRIDE * 1.5))
		draw_rect(Rect2(-33, -33, 66, 66), Color("#686c72"))
		_draw_slate()
		for row in range(4):
			draw_set_transform(Vector2(x, STRIDE * 2 + row * EDGE.size.y - EDGE.position.y))
			_draw_lip(row >= 2, row % 2 == 1)
	# Bake the extra row last so the original variants keep their random sequence.
	for variant in range(VARIANTS):
		var x: float = variant * STRIDE + STRIDE * 0.5
		draw_set_transform(Vector2(x, STRIDE * 2 + WET_CEILING_ROW * EDGE.size.y - EDGE.position.y))
		_draw_lip(true, true, true)
	draw_set_transform(Vector2.ZERO)


func draw_surfaces(terrain: CaveTerrain, canvas: Node2D) -> void:
	var texture: Texture2D = get_viewport().get_texture()
	var tile_size: Vector2 = Vector2.ONE * terrain.settings.tile_size
	var cells: Array[Vector2i] = terrain.get_used_cells()
	for cell in cells:
		var x: int = (hash(cell) % VARIANTS) * STRIDE
		var y: int = STRIDE if terrain.is_rock(cell) else 0
		var dest: Rect2 = Rect2(terrain.map_to_local(cell) - tile_size * 0.5, tile_size)
		var source: Vector2 = Vector2(x + PADDING, y + PADDING) * ATLAS_SCALE
		canvas.draw_texture_rect_region(texture, dest, Rect2(source, Vector2.ONE * TILE * ATLAS_SCALE))
	# Draw the edges last so the rim can overlap an adjacent tile.
	for cell in cells:
		for normal: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			if terrain.get_cell_source_id(cell + normal) != -1:
				continue
			var x: int = (hash(cell + normal) % VARIANTS) * STRIDE
			var hanging_details: bool = normal == Vector2i.DOWN and cell not in terrain.supported_ceilings
			var row: int = (2 if terrain.is_rock(cell) else 0) + int(hanging_details)
			if terrain.wet_cave and hanging_details and terrain.is_rock(cell):
				row = WET_CEILING_ROW
			var source: Vector2 = Vector2(x, STRIDE * 2 + row * EDGE.size.y) * ATLAS_SCALE
			canvas.draw_set_transform(terrain.map_to_local(cell), Vector2(normal).angle() + PI / 2.0, tile_size / TILE)
			canvas.draw_texture_rect_region(texture, EDGE, Rect2(source, EDGE.size * ATLAS_SCALE))
	canvas.draw_set_transform(Vector2.ZERO)


func _draw_slate() -> void:
	# Staggered split planes, with thin icy highlights on broken edges.
	var hub: Vector2 = Vector2(rng.randf_range(-13, 13), rng.randf_range(-10, 10))
	var rim: PackedVector2Array = PackedVector2Array([
		Vector2(-32,-32), Vector2(rng.randf_range(-22, 18),-32), Vector2(32,-32),
		Vector2(32, rng.randf_range(-16, 20)), Vector2(32,32),
		Vector2(rng.randf_range(-18, 19),32), Vector2(-32,32), Vector2(-32,rng.randf_range(-20, 15))])
	for i in range(8):
		var a: Vector2 = rim[i]
		var b: Vector2 = rim[(i + 1) % 8]
		var tint: Color = Color("#57617a").lerp(Color("#b5c5ce"), rng.randf_range(0.0, 0.8))
		var bevel: Vector2 = hub.lerp(a, 0.28)
		draw_colored_polygon(PackedVector2Array([hub,a,b]), tint)
		draw_colored_polygon(PackedVector2Array([bevel,a,a.lerp(b,0.22)]), tint.lightened(0.18))
		if i % 3 == 1:
			draw_line(hub, a, Color("#34384c"), 2.3, true)
			draw_line(bevel, a.lerp(b,0.09), Color("#b2ccdc"), 1.1, true)
	for i in range(5):
		var p: Vector2 = Vector2(rng.randf_range(-25,22),rng.randf_range(-22,25))
		draw_line(p, p + Vector2(5,-3), Color("#42485c"), 1.5, true)


func _draw_clay() -> void:
	for band in range(4):
		var y: float = -26 + band * 15
		var seam: PackedVector2Array = PackedVector2Array()
		for i in range(9):
			seam.append(Vector2(-32 + i * 8, y + sin(i * 0.8 + band) * 3 + rng.randf_range(-1,1)))
		draw_polyline(seam, Color("#874529"), 5.0, true)
		draw_polyline(seam, Color("#d27e43"), 1.4, true)
	for i in range(19):
		var p: Vector2 = Vector2(rng.randf_range(-26,26),rng.randf_range(-27,27))
		var r: float = rng.randf_range(0.8,4.0)
		draw_circle(p + Vector2(0,1.5), r, Color("#643321"))
		draw_circle(p, r, Color("#df9655") if i % 3 else Color("#79432c"))
		draw_line(p + Vector2(-r * 0.6,-r * 0.5), p + Vector2(0,-r * 0.7), Color("#ffc37a"), 1.0, true)


func _draw_lip(rock: bool, ceiling: bool, wet: bool = false) -> void:
	var rim: Color = Color("#abbac9") if rock else Color("#e69c56")
	if wet:
		rim = Color("#91cada")
	var edge: PackedVector2Array = PackedVector2Array()
	for i in range(9):
		edge.append(Vector2(i * 8 - 32, -32 if i == 0 or i == 8 else rng.randf_range(-35,-29)))
	draw_polyline(edge, Color("#100e19b0"), 9.0, true)
	draw_polyline(edge, rim.darkened(0.45), 5.5, true)
	draw_polyline(edge, rim, 2.0, true)
	if not ceiling:
		return
	var count: int = rng.randi_range(3, 5) if wet else rng.randi_range(1, 3)
	for i in range(count):
		var p: Vector2 = Vector2(rng.randf_range(-23,23),-32)
		if wet:
			p.x = -26.0 + (i + 0.5) * 52.0 / count + rng.randf_range(-3, 3)
		var tip: Vector2 = p + Vector2(rng.randf_range(-4,4), -rng.randf_range(6,17))
		if rock:
			draw_colored_polygon(PackedVector2Array([p-Vector2(5,0),tip,p+Vector2(6,0)]), Color("#45516b"))
			draw_line(p-Vector2(4,0), tip, rim, 1.4, true)
			draw_circle(tip, 1.4, Color("#9fe4f2"))
		else:
			var root: Vector2 = p.lerp(tip,0.55) + Vector2(3,0)
			draw_polyline(PackedVector2Array([p,root,tip]), Color("#a96538"), 1.8, true)
			draw_line(root, tip + Vector2(6,2), Color("#ce8a4c"), 1.0, true)
