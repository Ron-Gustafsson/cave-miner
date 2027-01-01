class_name CaveTerrain
extends TileMapLayer

signal tile_removed(cell: Vector2i)

@export var settings: GameSettings

var drill_progress: Dictionary[Vector2i, float] = {}
var navigation_grid: AStarGrid2D = AStarGrid2D.new()
var supported_ceilings: Array[Vector2i] = []
var wet_cave: bool = false


func _ready() -> void:
	_build_tileset()
	$Depth.texture = $DepthCache.get_texture()
	$Surfaces.draw.connect($SurfaceCache/Atlas.draw_surfaces.bind(self, $Surfaces))
	$Cracks.draw.connect(_draw_cracks)


func load_level(level: CaveLevel) -> void:
	var layout: PackedStringArray = level.layout
	wet_cave = level.wet_cave
	clear()
	drill_progress.clear()
	supported_ceilings.clear()
	for anchor in level.timber_cells:
		supported_ceilings.append(anchor + Vector2i.UP)
		supported_ceilings.append(anchor + Vector2i.UP + Vector2i.RIGHT)
	navigation_grid.region = Rect2i(Vector2i.ZERO, Vector2i(layout[0].length(), layout.size()))
	navigation_grid.cell_size = Vector2(settings.tile_size, settings.tile_size)
	navigation_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	navigation_grid.update()
	for y in range(layout.size()):
		for x in range(layout[y].length()):
			var cell: Vector2i = Vector2i(x, y)
			match layout[y][x]:
				"D":
					set_cell(cell, 0, Vector2i.ZERO)
					navigation_grid.set_point_solid(cell)
				"#":
					set_cell(cell, 0, Vector2i(1, 0))
					navigation_grid.set_point_solid(cell)
	update_internals()
	$DepthCache.size = navigation_grid.region.size * settings.tile_size
	$DepthCache/Backdrop.level = level
	$DepthCache/Backdrop.queue_redraw()
	$DepthCache.render_target_update_mode = SubViewport.UPDATE_ONCE
	$Surfaces.queue_redraw()
	$Cracks.queue_redraw()


func open_path(from_cell: Vector2i, to_cell: Vector2i) -> Array[Vector2i]:
	if not navigation_grid.is_in_boundsv(from_cell) or not navigation_grid.is_in_boundsv(to_cell):
		return []
	return navigation_grid.get_id_path(from_cell, to_cell)


func open_path_avoiding(from_cell: Vector2i, to_cell: Vector2i, avoided_cells: Array[Vector2i]) -> Array[Vector2i]:
	if not navigation_grid.is_in_boundsv(from_cell) or not navigation_grid.is_in_boundsv(to_cell):
		return []
	var temporarily_blocked: Array[Vector2i] = []
	for cell in avoided_cells:
		if cell != from_cell and cell != to_cell and navigation_grid.is_in_boundsv(cell) and not navigation_grid.is_point_solid(cell):
			navigation_grid.set_point_solid(cell)
			temporarily_blocked.append(cell)
	var result: Array[Vector2i] = navigation_grid.get_id_path(from_cell, to_cell)
	for cell in temporarily_blocked:
		navigation_grid.set_point_solid(cell, false)
	return result


func is_dirt(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) == 0 and get_cell_atlas_coords(cell) == Vector2i.ZERO


func is_rock(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) == 0 and get_cell_atlas_coords(cell) == Vector2i(1, 0)


func advance_drilling(cell: Vector2i, delta: float) -> bool:
	if not is_dirt(cell):
		return false

	# Progress belongs to the terrain cell and persists when Joe stops moving.
	drill_progress[cell] = drill_progress.get(cell, 0.0) + delta
	$Cracks.queue_redraw()
	if drill_progress[cell] < settings.drill_duration_seconds:
		return false

	remove_dirt(cell)
	return true


func remove_dirt(cell: Vector2i) -> bool:
	if not is_dirt(cell):
		return false
	drill_progress.erase(cell)
	erase_cell(cell)
	$Surfaces.queue_redraw()
	$Cracks.queue_redraw()
	navigation_grid.set_point_solid(cell, false)
	update_internals()
	tile_removed.emit(cell)
	return true


func _draw_cracks() -> void:
	for cell: Vector2i in drill_progress:
		var fraction: float = drill_progress[cell] / settings.drill_duration_seconds
		var center: Vector2 = map_to_local(cell)
		for i in range(6):
			var ray: Vector2 = Vector2.from_angle(i * TAU / 6.0 + cell.x) * (0.12 + fraction) * settings.tile_size * 0.39
			var bend: Vector2 = center + ray * 0.57 + ray.orthogonal() * 0.14
			$Cracks.draw_polyline(PackedVector2Array([center,bend,center+ray]), Color("#321c1b"), 1.5 + fraction * 2.0, true)
			if fraction > 0.45:
				$Cracks.draw_line(bend, bend + ray.rotated(0.7) * 0.45, Color("#48231c"), 1.5, true)


func _build_tileset() -> void:
	var tile_pixels: int = settings.tile_size
	var image: Image = Image.create(tile_pixels * 2, tile_pixels, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(0, 0, tile_pixels, tile_pixels), Color("#b96134"))
	image.fill_rect(Rect2i(tile_pixels, 0, tile_pixels, tile_pixels), Color("#686c72"))

	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = ImageTexture.create_from_image(image)
	atlas.texture_region_size = Vector2i(tile_pixels, tile_pixels)

	var set_resource: TileSet = TileSet.new()
	set_resource.tile_size = Vector2i(tile_pixels, tile_pixels)
	set_resource.add_physics_layer()
	set_resource.set_physics_layer_collision_layer(0, 1)
	set_resource.set_physics_layer_collision_mask(0, 0)
	set_resource.add_occlusion_layer()
	set_resource.add_source(atlas, 0)

	for atlas_coordinates in [Vector2i.ZERO, Vector2i(1, 0)]:
		atlas.create_tile(atlas_coordinates)
		var tile_data: TileData = atlas.get_tile_data(atlas_coordinates, 0)
		tile_data.add_collision_polygon(0)
		var half_size: float = tile_pixels * 0.5
		var square: PackedVector2Array = PackedVector2Array([
			Vector2(-half_size, -half_size),
			Vector2(half_size, -half_size),
			Vector2(half_size, half_size),
			Vector2(-half_size, half_size),
		])
		tile_data.set_collision_polygon_points(0, 0, square)
		var occluder: OccluderPolygon2D = OccluderPolygon2D.new()
		occluder.polygon = square
		tile_data.set_occluder(0, occluder)

	tile_set = set_resource
