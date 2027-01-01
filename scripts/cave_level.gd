class_name CaveLevel
extends Resource

@export var layout: PackedStringArray
@export var spawn_cell: Vector2i
@export var key_cell: Vector2i
@export var exit_cell: Vector2i
@export var rat_cells: Array[Vector2i] = []
@export var heart_cells: Array[Vector2i] = []
@export var dynamite_cells: Array[Vector2i] = []
# First open cell under the left end of a two-tile roof beam.
@export var timber_cells: Array[Vector2i] = []
@export var root_cells: Array[Vector2i] = []
@export var wet_cave: bool = false
# Optional lookout where the camera frames the key shaft. Zero disables it.
@export var key_view_cell: Vector2i = Vector2i.ZERO


func is_valid() -> bool:
	if layout.size() < 3 or layout[0].length() < 3:
		return false
	var width: int = layout[0].length()
	for y in range(layout.size()):
		if layout[y].length() != width:
			return false
		for x in range(width):
			var tile: String = layout[y][x]
			if tile != "." and tile != "D" and tile != "#":
				return false
			if (x == 0 or y == 0 or x == width - 1 or y == layout.size() - 1) and tile != "#":
				return false
	if spawn_cell == key_cell or spawn_cell == exit_cell or key_cell == exit_cell:
		return false
	for cell in [spawn_cell, key_cell, exit_cell]:
		if not _is_open(cell):
			return false
	for cell in root_cells:
		if not _is_open(cell):
			return false
	for anchor in timber_cells:
		for cell: Vector2i in [anchor, anchor + Vector2i.RIGHT]:
			if not _is_open(cell) or layout[cell.y - 1][cell.x] != "#" or post_height(cell) < 2:
				return false
	var occupied_rat_cells: Dictionary[Vector2i, bool] = {}
	for rat_cell in rat_cells:
		if not _is_open(rat_cell) or rat_cell == spawn_cell or rat_cell == key_cell or rat_cell == exit_cell or occupied_rat_cells.has(rat_cell):
			return false
		occupied_rat_cells[rat_cell] = true
	var occupied_heart_cells: Dictionary[Vector2i, bool] = {}
	for heart_cell in heart_cells:
		if not _is_open(heart_cell) or heart_cell == spawn_cell or heart_cell == key_cell or heart_cell == exit_cell or occupied_rat_cells.has(heart_cell) or occupied_heart_cells.has(heart_cell):
			return false
		occupied_heart_cells[heart_cell] = true
	var occupied_dynamite_cells: Dictionary[Vector2i, bool] = {}
	for dynamite_cell in dynamite_cells:
		if not _is_open(dynamite_cell) or dynamite_cell == spawn_cell or dynamite_cell == key_cell or dynamite_cell == exit_cell or occupied_rat_cells.has(dynamite_cell) or occupied_heart_cells.has(dynamite_cell) or occupied_dynamite_cells.has(dynamite_cell):
			return false
		occupied_dynamite_cells[dynamite_cell] = true

	var pending: Array[Vector2i] = [spawn_cell]
	var visited: Dictionary[Vector2i, bool] = {spawn_cell: true}
	var directions: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	while not pending.is_empty():
		var current: Vector2i = pending.pop_front()
		for direction in directions:
			var next_cell: Vector2i = current + direction
			if not visited.has(next_cell) and _is_passable(next_cell):
				visited[next_cell] = true
				pending.append(next_cell)
	for dynamite_cell in dynamite_cells:
		if not visited.has(dynamite_cell):
			return false
	return visited.has(key_cell) and visited.has(exit_cell)


func post_height(cell: Vector2i) -> int:
	# A buried post still needs a footing after the clay is removed.
	for y in range(cell.y, layout.size()):
		if layout[y][cell.x] == "#":
			return y - cell.y
	return 0


func _is_open(cell: Vector2i) -> bool:
	return _inside(cell) and layout[cell.y][cell.x] == "."


func _is_passable(cell: Vector2i) -> bool:
	return _inside(cell) and layout[cell.y][cell.x] != "#"


func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.y < layout.size() and cell.x < layout[0].length()
