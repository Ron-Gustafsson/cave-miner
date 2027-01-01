extends Node2D

var level: CaveLevel


func _draw() -> void:
	if level == null:
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4198
	var near_surface: bool = not level.root_cells.is_empty()
	var extent: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, extent), Color("#101323"))
	# Overlapping shelves recede into blue-black fissures.
	for row in range(-1, ceili(extent.y / 86.0) + 1):
		for column in range(-1, ceili(extent.x / 118.0) + 1):
			var p: Vector2 = Vector2(column * 118 + (row % 2) * 55, row * 86)
			var notch: float = rng.randf_range(24,92)
			var shade: Color = Color("#192034").lerp(Color("#354057"), rng.randf())
			if near_surface:
				shade = shade.lerp(Color("#393035"), 0.4)
			draw_set_transform(p)
			var ledge: PackedVector2Array = PackedVector2Array([Vector2(0,24),Vector2(notch,2),Vector2(106,12),Vector2(127,48),Vector2(100,91),Vector2(24,101),Vector2(-9,69)])
			draw_colored_polygon(ledge,shade)
			draw_colored_polygon(PackedVector2Array([ledge[0],ledge[1],ledge[2], Vector2(notch,29)]),shade.lightened(0.06))
			draw_colored_polygon(PackedVector2Array([ledge[2],ledge[3],ledge[4],Vector2(74,77)]),shade.darkened(0.35))
			draw_polyline(PackedVector2Array([ledge[1], Vector2(notch+9,22), Vector2(notch-4,38),Vector2(notch+4,56)]), Color("#111627"), 2.0,true)
			if not near_surface and rng.randf() < 0.26:
				for i in range(4):
					var base: Vector2 = Vector2(34+i*6,80)
					var tip: Vector2 = base + Vector2((i-2)*6,-rng.randf_range(9,29))
					draw_colored_polygon(PackedVector2Array([base-Vector2(5,0),tip,base+Vector2(5,0)]),Color("#265263"))
					draw_line(base,tip,Color("#4a8693"),1.5,true)
	var tile_size: float = extent.x / level.layout[0].length()
	var tile_scale: Vector2 = Vector2.ONE * tile_size / 64.0
	for cell in level.root_cells:
		rng.seed = hash(cell)
		draw_set_transform((Vector2(cell) + Vector2(0.5, 0.5)) * tile_size, 0.0, tile_scale)
		_draw_roots(rng)
	for cell in level.timber_cells:
		draw_set_transform(Vector2(cell + Vector2i.RIGHT) * tile_size, 0.0, tile_scale)
		_draw_timber_frame(cell)
	draw_set_transform(Vector2.ZERO)


func _draw_roots(rng: RandomNumberGenerator) -> void:
	var base: Vector2 = Vector2(rng.randf_range(-10, 10), -36)
	for strand in range(rng.randi_range(3, 5)):
		var point: Vector2 = base + Vector2(rng.randf_range(-16, 16), 0)
		var drift: float = rng.randf_range(-10, 10)
		var length: float = rng.randf_range(5, 12)
		for i in range(6):
			var tip: Vector2 = point + Vector2(drift + rng.randf_range(-8, 8), length)
			var width: float = (6 - i) * (1.45 if strand == 0 else 0.85)
			draw_line(point, tip, Color("#241921"), width + 1.8, true)
			draw_line(point, tip, Color("#985136"), width, true)
			draw_line(point, tip, Color("#db9456"), width * 0.28, true)
			if i == 2 or i == 4:
				var branch: Vector2 = tip + Vector2(rng.randf_range(-15, 15), 9)
				draw_line(tip, branch, Color("#ba7042"), width * 0.55, true)
				draw_line(branch, branch + Vector2(0, length), Color("#c4834c"), 1.0, true)
			point = tip
			drift *= 0.72


func _draw_timber_frame(anchor: Vector2i) -> void:
	# Origin is the underside of the rock ceiling. The floor can step between posts.
	for column in range(2):
		var side: float = -1.0 if column == 0 else 1.0
		var floor_y: float = 64.0 * level.post_height(anchor + Vector2i(column, 0))
		var head: Vector2 = Vector2(side * 44, 13)
		var foot: Vector2 = Vector2(side * 49, floor_y)
		_draw_beam(Vector2(side * 45, 54), Vector2(side * 9, 14), 12.0)
		_draw_beam(head, foot, 19.0)
		_draw_beam(foot + Vector2(-15, -4), foot + Vector2(15, -4), 15.0)
		_draw_strap(foot + Vector2(0, -19))
		_draw_strap(head + Vector2(0, 14))
	# Let the rough rock lip overlap the cap and the foot blocks.
	_draw_beam(Vector2(-64, 7), Vector2(64, 7), 24.0)
	for side in [-1, 1]:
		var joint: Vector2 = Vector2(side * 44, 10)
		draw_rect(Rect2(joint - Vector2(7, 11), Vector2(14, 21)), Color("#302531"))
		draw_rect(Rect2(joint - Vector2(5, 10), Vector2(10, 19)), Color("#66666b"))
		draw_circle(joint + Vector2(0, 2), 3.4, Color("#231e26"))
		draw_circle(joint + Vector2(0, 1), 2.0, Color("#e0ad6c"))


func _draw_strap(center: Vector2) -> void:
	draw_rect(Rect2(center - Vector2(12, 5), Vector2(24, 11)), Color("#1c1821"))
	draw_rect(Rect2(center - Vector2(11, 4), Vector2(22, 7)), Color("#50505b"))
	draw_line(center + Vector2(-10, -3), center + Vector2(10, -3), Color("#989291"), 1.5)
	for side in [-1, 1]:
		draw_circle(center + Vector2(side * 6, 0), 1.6, Color("#bd9059"))


func _draw_beam(start: Vector2, end: Vector2, width: float) -> void:
	var edge: Vector2 = (end - start).normalized().orthogonal()
	draw_line(start, end, Color("#19131a"), width + 5.0, true)
	draw_line(start, end, Color("#934e2d"), width, true)
	var rim: Vector2 = edge * (width * 0.5 - 2.0)
	draw_line(start + rim, end + rim, Color("#e8a361"), 3.0, true)
	draw_line(start - rim, end - rim, Color("#572f25"), 4.0, true)
	draw_polyline(PackedVector2Array([start, start.lerp(end, 0.4) + edge * 2.5, start.lerp(end, 0.74)]), Color("#653320"), 1.7, true)
	draw_line(start.lerp(end, 0.65) - edge, end, Color("#cd7e42"), 1.4, true)
