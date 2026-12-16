extends Node2D

# Static geometry is cached by CanvasItem until the layout changes.
@onready var terrain: CaveTerrain = get_parent()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _draw() -> void:
	var size_px: float = terrain.settings.tile_size
	for cell in terrain.get_used_cells():
		rng.seed = hash(cell)
		draw_set_transform(terrain.map_to_local(cell), 0.0, Vector2.ONE * size_px / 64.0)
		var rock: bool = terrain.is_rock(cell)
		if rock:
			_draw_slate()
		else:
			_draw_clay()
		for normal: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			if terrain.get_cell_source_id(cell + normal) == -1:
				draw_set_transform(terrain.map_to_local(cell), Vector2(normal).angle() + PI / 2.0, Vector2.ONE * size_px / 64.0)
				_draw_lip(rock, normal == Vector2i.DOWN)
	draw_set_transform(Vector2.ZERO)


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


func _draw_lip(rock: bool, ceiling: bool) -> void:
	var rim: Color = Color("#abbac9") if rock else Color("#e69c56")
	var edge: PackedVector2Array = PackedVector2Array()
	for i in range(9):
		edge.append(Vector2(i * 8 - 32, -32 if i == 0 or i == 8 else rng.randf_range(-35,-29)))
	draw_polyline(edge, Color("#100e19b0"), 9.0, true)
	draw_polyline(edge, rim.darkened(0.45), 5.5, true)
	draw_polyline(edge, rim, 2.0, true)
	if not ceiling:
		return
	for i in range(rng.randi_range(1,3)):
		var p: Vector2 = Vector2(rng.randf_range(-23,23),-32)
		var tip: Vector2 = p + Vector2(rng.randf_range(-4,4), -rng.randf_range(6,17))
		if rock:
			draw_colored_polygon(PackedVector2Array([p-Vector2(5,0),tip,p+Vector2(6,0)]), Color("#45516b"))
			draw_line(p-Vector2(4,0), tip, rim, 1.4, true)
			draw_circle(tip, 1.4, Color("#9fe4f2"))
		else:
			var root: Vector2 = p.lerp(tip,0.55) + Vector2(3,0)
			draw_polyline(PackedVector2Array([p,root,tip]), Color("#a96538"), 1.8, true)
			draw_line(root, tip + Vector2(6,2), Color("#ce8a4c"), 1.0, true)
