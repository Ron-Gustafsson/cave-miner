extends Node2D

@onready var terrain: CaveTerrain = get_parent()


func _draw() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4198
	var extent: Vector2 = Vector2(terrain.navigation_grid.region.size) * terrain.settings.tile_size
	draw_rect(Rect2(Vector2.ZERO, extent), Color("#101323"))
	# Overlapping shelves recede into blue-black fissures.
	for row in range(-1, ceili(extent.y / 86.0) + 1):
		for column in range(-1, ceili(extent.x / 118.0) + 1):
			var p: Vector2 = Vector2(column * 118 + (row % 2) * 55, row * 86)
			var notch: float = rng.randf_range(24,92)
			var shade: Color = Color("#192034").lerp(Color("#354057"), rng.randf())
			draw_set_transform(p)
			var ledge: PackedVector2Array = PackedVector2Array([Vector2(0,24),Vector2(notch,2),Vector2(106,12),Vector2(127,48),Vector2(100,91),Vector2(24,101),Vector2(-9,69)])
			draw_colored_polygon(ledge,shade)
			draw_colored_polygon(PackedVector2Array([ledge[0],ledge[1],ledge[2], Vector2(notch,29)]),shade.lightened(0.06))
			draw_colored_polygon(PackedVector2Array([ledge[2],ledge[3],ledge[4],Vector2(74,77)]),shade.darkened(0.35))
			draw_polyline(PackedVector2Array([ledge[1], Vector2(notch+9,22), Vector2(notch-4,38),Vector2(notch+4,56)]), Color("#111627"), 2.0,true)
			if rng.randf() < 0.26:
				for i in range(4):
					var base: Vector2 = Vector2(34+i*6,80)
					var tip: Vector2 = base + Vector2((i-2)*6,-rng.randf_range(9,29))
					draw_colored_polygon(PackedVector2Array([base-Vector2(5,0),tip,base+Vector2(5,0)]),Color("#265263"))
					draw_line(base,tip,Color("#4a8693"),1.5,true)
	draw_set_transform(Vector2.ZERO)
