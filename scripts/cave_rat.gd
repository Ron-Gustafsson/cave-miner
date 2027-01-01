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
var memory_left: float = 0.0
var search_left: float = 0.0
var search_goal: Vector2i
var search_route: Array[Vector2i] = []
var seen_direction: Vector2i
var sees_joe: bool = false
var yield_seconds: float = 0.0
var plan_delay: float = 0.0
var blocked_seconds: float = 0.0
var stalled_seconds: float = 0.0
var last_seen_cell: Vector2i
var visual_previous_position: Vector2 = Vector2.ZERO
var visual_phase: float = 0.0
var visual_time: float = 0.0
var visual_motion: float = 0.0
var visual_look: float = 1.0
var visual_pitch: float = 0.0
var fade_left: float = 0.0
var step_distance: float = 0.0
var sound_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var steps: Array[AudioStream] = []
var last_step: int = 0
var stride_factor: float = 1.0
@onready var hiss: AudioStreamPlayer2D = $Hiss
var in_beam: bool = false
var hissed: bool = false
var off_chase_seconds: float = 0.0


func _ready() -> void:
	$Eyes.draw.connect(_draw_glints)
	$Steps.max_distance = settings.tile_size * settings.rat_sound_range_tiles
	hiss.max_distance = $Steps.max_distance
	steps = [$Steps.stream, load("res://assets/audio/rat_step2.wav"), load("res://assets/audio/rat_step3.wav"), load("res://assets/audio/rat_step4.wav")]
	stride_factor = sound_rng.randf_range(0.8, 1.2)


func needs_sight() -> bool:
	return fade_left > 0.0 or (state == State.CHASE and global_position.distance_to(player.global_position) < settings.tile_size * settings.rat_eye_range_tiles)


func update_visibility(light: float, clear_view: bool) -> void:
	if not clear_view:
		fade_left = 0.0
		hide()
		return
	var distance: float = global_position.distance_to(player.global_position) / settings.tile_size
	if light >= 0.25:
		fade_left = settings.rat_fade_seconds
	var memory: float = fade_left / maxf(settings.rat_fade_seconds, 0.01)
	var silhouette: float = smoothstep(0.15, 1.0, memory)
	var danger: float = 0.0
	if state == State.CHASE:
		danger = 1.0 - smoothstep(1.0, settings.rat_eye_range_tiles, distance)
	var glint: float = maxf(danger, smoothstep(0.0, 0.2, memory) * 0.55) * (1.0 - light)
	# Only the body fades. The eye reflections have their own unlit material.
	var gain: float = 1.0 + 1.65 * silhouette * (1.0 - light)
	self_modulate = Color(gain, gain, gain, maxf(light, silhouette * 0.87))
	$Eyes.visible = glint > 0.01
	$Eyes.modulate.a = glint
	visible = self_modulate.a > 0.0 or $Eyes.visible


func _draw_glints() -> void:
	var eyes: Node2D = $Eyes
	for side: int in [-1, 1]:
		var center: Vector2 = Vector2(side * 4.4, 0)
		eyes.draw_circle(center, 8.0, Color(1,0.015,0.01,0.09))
		eyes.draw_circle(center, 4.8, Color(1,0.04,0.01,0.22))
		eyes.draw_line(center + Vector2(-side * 2,1), center + Vector2(side * 2,-1), Color("#ff3020"), 3.2, true)
		eyes.draw_circle(center, 1.05, Color("#ffdda1"))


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
	visual_previous_position = global_position
	visual_phase = float(index) * 2.4
	terrain.tile_removed.connect(_on_tile_removed)
	state = State.PATROL


func _process(delta: float) -> void:
	if state == State.DEAD:
		return
	# Actual displacement keeps feet still when a rat waits for a blocked route.
	var displacement: Vector2 = global_position - visual_previous_position
	visual_previous_position = global_position
	visual_time += delta
	var distance: float = displacement.length()
	var moving: bool = distance > 0.01 and distance < 20.0
	var chasing: bool = state == State.CHASE
	var audible: bool = global_position.distance_to(player.global_position) < $Steps.max_distance
	if moving:
		step_distance += distance
		var interval: float = (14.0 if chasing else 24.0) * stride_factor
		if step_distance >= interval:
			step_distance = fmod(step_distance, interval)
			stride_factor = sound_rng.randf_range(0.86, 1.14)
			if audible:
				last_step = (last_step + sound_rng.randi_range(1, steps.size() - 1)) % steps.size()
				var foot: AudioStreamPlayer2D = $Steps if not $Steps.playing else $OtherFoot
				foot.max_distance = $Steps.max_distance
				foot.stream = steps[last_step]
				foot.volume_db = (-12.0 if chasing else -19.0) + sound_rng.randf_range(-1.5, 1.5)
				foot.pitch_scale = (1.08 if chasing else 0.94) * sound_rng.randf_range(0.91, 1.09)
				foot.play()
				squad.rat_sound.emit(chasing)
	$Eyes.position = Vector2(9.0 * visual_look, -5.0 + sin(visual_phase * 2.0) * visual_motion)
	$Eyes.scale = Vector2.ONE * (1.0 + 0.055 * sin(visual_time * 7.0 + agent_index))
	visual_motion = move_toward(visual_motion, 1.0 if moving else 0.0, delta * 12.0)
	if moving:
		visual_phase = fposmod(visual_phase + distance * 0.22, TAU)
		if absf(displacement.x) > 0.01:
			visual_look = signf(displacement.x)
		visual_pitch = lerpf(visual_pitch, displacement.normalized().y * visual_look * 0.32, minf(delta * 14.0, 1.0))
	else:
		visual_pitch = lerpf(visual_pitch, 0.0, minf(delta * 8.0, 1.0))
	queue_redraw()


func _physics_process(delta: float) -> void:
	fade_left = maxf(0.0, fade_left - delta)
	sees_joe = false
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
		_update_pursuit(delta)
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
	var speed: float = settings.tile_size * (settings.rat_chase_speed_tiles_per_second if state == State.CHASE else settings.enemy_speed_tiles_per_second)
	velocity = (next_position - global_position).normalized() * minf(speed, distance / delta)
	var previous_position: Vector2 = global_position
	move_and_slide()
	if global_position.distance_to(previous_position) < 0.1 and distance > 1.0:
		stalled_seconds += delta
		if stalled_seconds >= 0.35:
			if state == State.CHASE:
				_start_local_patrol()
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


func _update_pursuit(delta: float) -> void:
	sees_joe = _can_see_player()
	var report: bool = tactic == Tactic.FLANK and is_instance_valid(partner) and partner.state == State.CHASE and partner.sees_joe and global_position.distance_to(partner.global_position) <= settings.tile_size * 7.0
	if sees_joe or report:
		if not search_route.is_empty():
			search_route.clear()
		if state != State.CHASE:
			plan_delay = 0.0
		state = State.CHASE
		memory_left = settings.rat_memory_seconds
		search_left = 0.0
		if sees_joe:
			last_seen_cell = _world_to_cell(player.global_position)
			var motion: Vector2 = player.velocity
			seen_direction = Vector2i(signf(motion.x), 0) if absf(motion.x) > absf(motion.y) else Vector2i(0, signf(motion.y))
		else:
			last_seen_cell = partner.last_seen_cell
			seen_direction = partner.seen_direction
		return
	if state != State.CHASE:
		return
	if memory_left > 0.0:
		memory_left = maxf(0.0, memory_left - delta)
		if memory_left > 0.0 and (has_waypoint or _world_to_cell(global_position) != last_seen_cell):
			return
		memory_left = 0.0
		search_left = settings.rat_search_seconds
		search_route = [last_seen_cell]
		search_goal = _search_destination()
		plan_delay = 0.0
	else:
		search_left -= delta
		if search_left > 0.0 and not has_waypoint and _world_to_cell(global_position) == search_goal:
			search_goal = _search_destination()
			plan_delay = 0.0
	if search_left <= 0.0:
		_start_local_patrol()
		state = State.PATROL
		has_chase_goal = false
		plan_delay = 0.0


func _open_cell(cell: Vector2i) -> bool:
	return terrain.navigation_grid.is_in_boundsv(cell) and not terrain.navigation_grid.is_point_solid(cell)


func _search_destination() -> Vector2i:
	# Follow the observed heading, then try another branch at a visited junction.
	var origin: Vector2i = search_route.back()
	var heading: Vector2i = seen_direction
	if search_route.size() > 1:
		heading = origin - search_route[-2]
		if heading.length_squared() != 1:
			heading = Vector2i.ZERO
	for index in range(search_route.size() - 1, -1, -1):
		var junction: Vector2i = search_route[index]
		for direction: Vector2i in [heading, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var cell: Vector2i = junction + direction
			if not _open_cell(cell) or search_route.has(cell) or cell == departure_cell:
				continue
			if squad.goal_taken(self, cell):
				continue
			search_route.append(cell)
			return cell
	return last_seen_cell


func _start_local_patrol() -> void:
	# A sealed-off partner may have reported an unreachable sighting.
	var here: Vector2i = _world_to_cell(global_position)
	home_cell = here
	patrol_cell = here
	going_home = false
	for cell in search_route:
		var route: Array[Vector2i] = terrain.open_path(here, cell)
		if route.size() > 1 and route.size() <= 8:
			patrol_cell = cell
			return
	for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _open_cell(here + direction):
			patrol_cell = here + direction
			return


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
	var target: Vector2i = search_goal if search_left > 0.0 else last_seen_cell
	var best: Array[Vector2i] = []
	if tactic == Tactic.FLANK and is_instance_valid(partner) and partner.state == State.CHASE and (sees_joe or partner.sees_joe):
		best = _intercept_path(current_cell, occupied)
	if best.is_empty():
		best = _target_path(current_cell, target, occupied)
	# If another rat owns the target, approach the nearest free adjacent cell.
	if best.is_empty():
		for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var option: Array[Vector2i] = _target_path(current_cell, target + direction, occupied)
			if not option.is_empty() and (best.is_empty() or option.size() < best.size()):
				best = option
	if not best.is_empty():
		chase_goal = best.back()
		has_chase_goal = true
	return best


func _target_path(origin: Vector2i, target: Vector2i, occupied: Array[Vector2i]) -> Array[Vector2i]:
	if not _open_cell(target) or occupied.has(target) or squad.goal_taken(self, target):
		return []
	return terrain.open_path_avoiding(origin, target, occupied)


func _intercept_path(origin: Vector2i, occupied: Array[Vector2i]) -> Array[Vector2i]:
	var avoided: Array[Vector2i] = occupied.duplicate()
	avoided.append(last_seen_cell)
	if seen_direction == Vector2i.ZERO:
		# A stationary miner can be surrounded, but avoid long detours.
		var offset: Vector2i = last_seen_cell - _world_to_cell(partner.global_position)
		var away: Vector2i = Vector2i(signi(offset.x), 0) if absi(offset.x) >= absi(offset.y) else Vector2i(0, signi(offset.y))
		if away == Vector2i.ZERO:
			away = Vector2i.LEFT
		var far_side: Array[Vector2i] = _target_path(origin, last_seen_cell + away, avoided)
		if far_side.size() <= 5:
			return far_side
		return []
	var best: Array[Vector2i] = []
	var best_time: float = INF
	var side: Vector2i = Vector2i(-seen_direction.y, seen_direction.x)
	for steps in range(1, 6):
		var cell: Vector2i = last_seen_cell + seen_direction * steps
		if not _open_cell(cell):
			break
		var option: Array[Vector2i] = _target_path(origin, cell, avoided)
		if not option.is_empty():
			var arrival: float = (option.size() - 1) / settings.rat_chase_speed_tiles_per_second
			if arrival <= steps / settings.player_speed_tiles_per_second and arrival < best_time:
				best_time = arrival
				best = option
		if _open_cell(cell + side) or _open_cell(cell - side):
			break
	return best


func _yield_to_others() -> void:
	blocked_seconds = 0.0
	plan_delay = 0.0
	has_chase_goal = false
	var was_chasing: bool = state == State.CHASE
	if was_chasing:
		_start_local_patrol()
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
	var outline: Color = Color("#201e2b")
	var fur: Color = Color("#855541") if tactic == Tactic.DIRECT else Color("#65627f")
	var highlight: Color = Color("#bb8960") if tactic == Tactic.DIRECT else Color("#aaa0bc")
	var aggressive: bool = state == State.CHASE
	var bob: float = sin(visual_phase * 2.0) * visual_motion * 1.2
	var breath: float = sin(visual_time * 3.2 + float(agent_index)) * 0.5
	draw_set_transform(Vector2(0, bob), visual_pitch, Vector2(visual_look, 1.0))
	_draw_tail(outline)
	_draw_leg(Vector2(-10, 7), visual_phase + PI, true)
	_draw_leg(Vector2(10, 6), visual_phase, true)
	# Angular back and raised hackles give the small silhouette a feral outline.
	var body: PackedVector2Array = PackedVector2Array([
		Vector2(-17, 7), Vector2(-19, -1), Vector2(-15, -12),
		Vector2(-13, -19 - breath), Vector2(-9, -15), Vector2(-5, -21 - breath),
		Vector2(0, -16), Vector2(5, -20 - breath), Vector2(9, -13),
		Vector2(16, -8), Vector2(17, 7), Vector2(8, 14), Vector2(-8, 14)])
	_draw_shape(body, fur, outline)
	_draw_shape(PackedVector2Array([Vector2(-15, -5), Vector2(-10, -13), Vector2(-7, -11), Vector2(-3, -16), Vector2(1, -11), Vector2(5, -14), Vector2(9, -7), Vector2(1, -5), Vector2(-7, 3)]), highlight, Color.TRANSPARENT)
	draw_arc(Vector2(-6, 5), 10.0, 0.2, 2.6, 12, outline.lightened(0.13), 3.0, true)
	_draw_leg(Vector2(-9, 8), visual_phase, false)
	_draw_leg(Vector2(10, 8), visual_phase + PI, false)
	_draw_head(fur, highlight, outline, aggressive)
	draw_set_transform(Vector2.ZERO)


func _draw_tail(outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for index in range(10):
		var along: float = float(index) / 9.0
		var sway: float = sin(visual_time * 4.0 - along * 4.0 + visual_phase * 0.4) * along * (2.0 + visual_motion * 2.0)
		points.append(Vector2(-14.0 - along * 19.0, 8.0 + sin(along * PI) * 7.0 + sway))
	for index in range(points.size() - 1):
		var width: float = lerpf(4.0, 1.0, float(index) / 8.0)
		draw_line(points[index], points[index + 1], outline, width + 2.0, true)
		draw_line(points[index], points[index + 1], Color("#b47a7b"), width, true)


func _draw_leg(origin: Vector2, phase: float, far_side: bool) -> void:
	var step: float = sin(phase) * visual_motion
	var knee: Vector2 = origin + Vector2(-3.0 - step * 2.0, 3.0)
	var foot: Vector2 = origin + Vector2(step * 4.0, 8.0 - maxf(step, 0.0) * 4.0)
	var skin: Color = Color("#76565e") if far_side else Color("#b7837d")
	draw_polyline(PackedVector2Array([origin, knee, foot]), Color("#201e2b"), 6.0, true)
	draw_polyline(PackedVector2Array([origin, knee, foot]), skin, 3.0, true)
	for claw in range(3):
		var start: Vector2 = foot + Vector2(float(claw) * 2.0 - 1.0, 0)
		draw_line(start, start + Vector2(2, 2), Color("#e9d8b7") if not far_side else skin, 1.2, true)


func _draw_head(fur: Color, highlight: Color, outline: Color, aggressive: bool) -> void:
	var twitch: float = sin(visual_time * 5.0 + float(agent_index)) * 0.6
	# Notched ears, heavy brow, narrow muzzle, and oversized incisors.
	_draw_shape(PackedVector2Array([Vector2(0, -10), Vector2(-2, -22 + twitch), Vector2(3, -25 + twitch), Vector2(6, -21), Vector2(8, -23), Vector2(10, -15)]), fur, outline)
	_draw_shape(PackedVector2Array([Vector2(2, -13), Vector2(1, -21 + twitch), Vector2(5, -19), Vector2(7, -15)]), Color("#bf7b7f"), Color.TRANSPARENT)
	_draw_shape(PackedVector2Array([Vector2(5, -10), Vector2(14, -14), Vector2(18, -8), Vector2(24, -2), Vector2(23, 5), Vector2(14, 11), Vector2(5, 6), Vector2(2, -2)]), fur, outline)
	_draw_shape(PackedVector2Array([Vector2(14, -4), Vector2(22, -1), Vector2(22, 4), Vector2(13, 6), Vector2(10, 2)]), highlight, Color.TRANSPARENT)
	var jaw: float = 3.0 if aggressive else 0.0
	_draw_shape(PackedVector2Array([Vector2(12, 4), Vector2(23, 2), Vector2(21, 8 + jaw), Vector2(13, 9 + jaw), Vector2(9, 6)]), Color("#301c2c"), outline)
	_draw_shape(PackedVector2Array([Vector2(17, 4), Vector2(20, 3), Vector2(18, 11 + jaw)]), Color("#fff0c8"), Color.TRANSPARENT)
	_draw_shape(PackedVector2Array([Vector2(21, 3), Vector2(23, 2), Vector2(22, 9 + jaw)]), Color("#e9d8b7"), Color.TRANSPARENT)
	draw_circle(Vector2(23, -1), 2.8, outline)
	draw_line(Vector2(22, -2), Vector2(24, -2), Color("#c4888d"), 1.0, true)
	# Eyes use the cave lighting, so walls still conceal the entire rat.
	var eye: Vector2 = Vector2(13, -6)
	draw_circle(eye, 4.0, Color(0.95, 0.16, 0.08, 0.22 if aggressive else 0.1))
	draw_circle(eye, 2.6, outline)
	draw_circle(eye, 1.8, Color("#ff673c") if aggressive else Color("#f2c161"))
	draw_line(eye + Vector2(0, -1.2), eye + Vector2(0, 1.2), outline, 0.9, true)
	draw_circle(eye + Vector2(0.7, -0.7), 0.6, Color("#fff5cf"))
	draw_line(Vector2(9, -10), Vector2(16, -7), outline, 2.5, true)
	for index in range(2):
		draw_line(Vector2(19, 2), Vector2(26, -4.0 + float(index) * 8.0), Color("#c3aea3"), 0.8, true)


func _draw_shape(points: PackedVector2Array, fill: Color, border: Color) -> void:
	draw_colored_polygon(points, fill)
	if border.a > 0.0:
		var closed: PackedVector2Array = points.duplicate()
		closed.append(points[0])
		draw_polyline(closed, border, 2.0, true)
