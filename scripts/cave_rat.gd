class_name CaveRat
extends CharacterBody2D

enum State { IDLE, PATROL, CHASE, YIELD, HURT, DEAD }
enum Tactic { DIRECT, FLANK }

@export var settings: GameSettings
@onready var squad: RatSquad = get_parent() as RatSquad

var state: State = State.IDLE
var terrain: CaveTerrain
var player: CharacterBody2D
var tactic: Tactic = Tactic.DIRECT
var partner: CaveRat
var agent_index: int = 0
var home_cell: Vector2i
var patrol_cell: Vector2i
var going_home: bool = false
var path: Array[Vector2i] = []
var waypoint_cell: Vector2i
var departure_cell: Vector2i
var has_waypoint: bool = false
var chase_goal: Vector2i
var has_chase_goal: bool = false
var idle_seconds: float = 0.0
var search_seconds: float = 0.0
var yield_seconds: float = 0.0
var plan_delay: float = 0.0
var blocked_seconds: float = 0.0
var stalled_seconds: float = 0.0
var last_seen_cell: Vector2i


func configure(level_terrain: CaveTerrain, target_player: CharacterBody2D, spawn_cell: Vector2i, chase_tactic: Tactic = Tactic.DIRECT, index: int = 0) -> void:
	terrain = level_terrain
	player = target_player
	tactic = chase_tactic
	agent_index = index
	# Spread initial planning across frames when a level has many rats.
	plan_delay = 0.03 * float(index % 6)
	home_cell = spawn_cell
	patrol_cell = spawn_cell + Vector2i(2, 0)
	if terrain.open_path(spawn_cell, patrol_cell).size() != 3:
		patrol_cell = spawn_cell + Vector2i.RIGHT
	position = terrain.map_to_local(spawn_cell)
	terrain.tile_removed.connect(_on_tile_removed)
	state = State.PATROL


func _physics_process(delta: float) -> void:
	if terrain == null or state == State.HURT or state == State.DEAD:
		return
	if state == State.YIELD:
		if not has_waypoint:
			yield_seconds -= delta
			if yield_seconds > 0.0:
				velocity = Vector2.ZERO
				return
			state = State.PATROL
	else:
		var alerted: bool = tactic == Tactic.FLANK and partner != null and partner.state == State.CHASE and global_position.distance_to(player.global_position) <= settings.tile_size * 7.0
		if _can_see_player() or alerted:
			state = State.CHASE
			last_seen_cell = _world_to_cell(player.global_position)
			search_seconds = 1.0
		elif state == State.CHASE:
			search_seconds -= delta
			if search_seconds <= 0.0:
				state = State.PATROL
				has_chase_goal = false
	if state == State.IDLE:
		idle_seconds -= delta
		if idle_seconds > 0.0:
			velocity = Vector2.ZERO
			return
		state = State.PATROL
	if not has_waypoint:
		plan_delay -= delta
		if plan_delay <= 0.0:
			_choose_waypoint()
			plan_delay = 0.2
	if not has_waypoint:
		velocity = Vector2.ZERO
		if state == State.IDLE:
			return
		if not (state == State.CHASE and has_chase_goal and chase_goal == _world_to_cell(global_position)):
			blocked_seconds += delta
			if blocked_seconds >= 0.6:
				_yield_to_others()
		else:
			blocked_seconds = 0.0
		return
	blocked_seconds = 0.0
	var next_position: Vector2 = terrain.to_global(terrain.map_to_local(waypoint_cell))
	var distance: float = global_position.distance_to(next_position)
	var speed: float = settings.tile_size * settings.enemy_speed_tiles_per_second
	velocity = (next_position - global_position).normalized() * minf(speed, distance / delta)
	var previous_position: Vector2 = global_position
	move_and_slide()
	if global_position.distance_to(previous_position) < 0.1 and distance > 1.0:
		stalled_seconds += delta
		if stalled_seconds >= 0.35:
			waypoint_cell = departure_cell
			state = State.YIELD
			has_chase_goal = false
			stalled_seconds = 0.0
	else:
		stalled_seconds = 0.0
	if global_position.distance_to(next_position) < 1.0:
		has_waypoint = false
		if state == State.YIELD:
			state = State.IDLE
			idle_seconds = 0.4
		elif state == State.PATROL and waypoint_cell == (home_cell if going_home else patrol_cell):
			going_home = not going_home
			state = State.IDLE
			idle_seconds = 0.4


func _choose_waypoint() -> void:
	var current_cell: Vector2i = _world_to_cell(global_position)
	var center: Vector2 = terrain.to_global(terrain.map_to_local(current_cell))
	if global_position.distance_to(center) > 1.0:
		_reserve_waypoint(current_cell, current_cell)
		return
	var occupied: Array[Vector2i] = squad.occupied_cells(self)
	if state == State.CHASE:
		path = _chase_path(current_cell, occupied)
	else:
		path = terrain.open_path_avoiding(current_cell, home_cell if going_home else patrol_cell, occupied)
	if path.size() > 1:
		if not occupied.has(path[1]):
			_reserve_waypoint(current_cell, path[1])
	elif state == State.PATROL and current_cell == (home_cell if going_home else patrol_cell):
		going_home = not going_home
		state = State.IDLE
		idle_seconds = 0.4


func _reserve_waypoint(from_cell: Vector2i, to_cell: Vector2i) -> void:
	departure_cell = from_cell
	waypoint_cell = to_cell
	has_waypoint = true
	stalled_seconds = 0.0


func _chase_path(current_cell: Vector2i, occupied: Array[Vector2i]) -> Array[Vector2i]:
	has_chase_goal = false
	var player_cell: Vector2i = last_seen_cell
	var directions: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
	var candidates: Array[Vector2i] = []
	if tactic == Tactic.DIRECT:
		candidates.append(player_cell)
	else:
		var partner_cell: Vector2i = _world_to_cell(partner.global_position) if partner != null else current_cell
		var relative: Vector2i = partner_cell - player_cell
		var away: Vector2i = Vector2i(-signi(relative.x), 0) if absi(relative.x) >= absi(relative.y) else Vector2i(0, -signi(relative.y))
		if away == Vector2i.ZERO:
			away = Vector2i.LEFT
		var side: Vector2i = Vector2i(-away.y, away.x)
		candidates.append_array([player_cell + away, player_cell + side, player_cell - side, player_cell + away * 2])
	for radius in [1, 2]:
		for offset in range(4):
			var direction: Vector2i = directions[(agent_index + offset) % 4]
			var candidate: Vector2i = player_cell + direction * radius
			if not candidates.has(candidate):
				candidates.append(candidate)
	if tactic == Tactic.FLANK:
		candidates.append(player_cell)
	for candidate in candidates:
		if not terrain.navigation_grid.is_in_boundsv(candidate) or terrain.navigation_grid.is_point_solid(candidate) or occupied.has(candidate) or squad.goal_taken(self, candidate):
			continue
		var avoided: Array[Vector2i] = occupied.duplicate()
		if tactic == Tactic.FLANK and candidate != player_cell and current_cell != player_cell:
			avoided.append(player_cell)
		var candidate_path: Array[Vector2i] = terrain.open_path_avoiding(current_cell, candidate, avoided)
		if not candidate_path.is_empty():
			if candidate == current_cell and current_cell.distance_to(player_cell) > 2.0:
				continue
			chase_goal = candidate
			has_chase_goal = true
			return candidate_path
	return []


func _yield_to_others() -> void:
	blocked_seconds = 0.0
	plan_delay = 0.0
	has_chase_goal = false
	var was_chasing: bool = state == State.CHASE
	state = State.YIELD
	yield_seconds = 0.5
	# A blocked patrol waits for its route to clear instead of leaving its beat.
	if not was_chasing:
		return
	var current_cell: Vector2i = _world_to_cell(global_position)
	var occupied: Array[Vector2i] = squad.occupied_cells(self)
	var best_cell: Vector2i = current_cell
	var best_score: float = -INF
	var directions: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for offset in range(4):
		var direction: Vector2i = directions[(agent_index + offset) % 4]
		var candidate: Vector2i = current_cell + direction
		if not terrain.navigation_grid.is_in_boundsv(candidate) or terrain.navigation_grid.is_point_solid(candidate) or occupied.has(candidate):
			continue
		var clearance: float = 10000.0
		for child in squad.get_children():
			var peer: CaveRat = child
			if peer != self:
				clearance = minf(clearance, terrain.map_to_local(candidate).distance_to(peer.position))
		# Keep some space from peers while favoring a useful route to Joe.
		var score: float = -Vector2(candidate).distance_to(Vector2(last_seen_cell)) * settings.tile_size + minf(clearance, settings.tile_size * 3.0) * 0.5
		if score > best_score:
			best_score = score
			best_cell = candidate
	if best_cell != current_cell:
		_reserve_waypoint(current_cell, best_cell)


func _can_see_player() -> bool:
	if global_position.distance_to(player.global_position) > settings.tile_size * 5.0:
		return false
	var sight: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	return get_world_2d().direct_space_state.intersect_ray(sight).is_empty()


func world_to_cell(world_position: Vector2) -> Vector2i:
	return terrain.local_to_map(terrain.to_local(world_position))


func _world_to_cell(world_position: Vector2) -> Vector2i:
	return world_to_cell(world_position)


func _on_tile_removed(_cell: Vector2i) -> void:
	if not has_waypoint:
		plan_delay = 0.0


func die() -> void:
	if state == State.DEAD:
		return
	state = State.DEAD
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	$ContactArea.monitoring = false
	queue_free()


func _draw() -> void:
	# Temporary rat silhouette; final art and animation come later.
	var fur: Color = Color("#9b6b59") if tactic == Tactic.DIRECT else Color("#9294aa")
	var ears: Color = Color("#ad7b68") if tactic == Tactic.DIRECT else Color("#a7a9bf")
	draw_circle(Vector2(0, 5), 18, fur)
	draw_circle(Vector2(-11, -9), 8, ears)
	draw_circle(Vector2(11, -9), 8, ears)
	draw_circle(Vector2(-6, 1), 2, Color("#f5e5bb"))
	draw_circle(Vector2(6, 1), 2, Color("#f5e5bb"))
	draw_line(Vector2(13, 14), Vector2(28, 17), Color("#bc8b78"), 4.0)
