extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game: CaveGameplay = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(game)
	game._setup_level(1, preload("res://tests/fixtures/mechanics.tres"))
	var joe: CharacterBody2D = game.get_node("MinerJoe")
	var pulse: AudioStreamPlayer = joe.get_node("Heartbeat")
	var squad: RatSquad = game.get_node("Rats")
	var far: CaveRat = squad.get_child(0)
	var near: CaveRat = squad.get_child(1)
	var terrain: CaveTerrain = game.get_node("Terrain")
	for rat: CaveRat in [near, far]:
		rat.set_physics_process(false)
		rat.state = CaveRat.State.CHASE
	joe.position = terrain.map_to_local(Vector2i(4, 6))
	joe.facing = Vector2.UP
	far.position = terrain.map_to_local(Vector2i(4, 4))
	near.position = joe.position + Vector2.DOWN * 70.0
	for frame in range(4):
		await physics_frame
	if far.hiss.playing or near.hiss.playing or not pulse.playing:
		_fail("A wall and ambient light must suppress hisses, not Joe's heartbeat.")
		return

	# Reveal two pursuers in one frame. Only the closer one should sound.
	joe.facing = Vector2.RIGHT
	far.position = joe.position + Vector2.RIGHT * 190.0
	near.position = joe.position + Vector2.RIGHT * 90.0
	await physics_frame
	await physics_frame
	if not near.hiss.playing or far.hiss.playing:
		_fail("Only the nearest newly illuminated chaser may hiss.")
		return
	near.hiss.stop()
	joe.facing = Vector2.LEFT
	await physics_frame
	squad.hiss_delay = 0.0
	joe.facing = Vector2.RIGHT
	await physics_frame
	await physics_frame
	if near.hiss.playing or far.hiss.playing:
		_fail("Turning the lamp back must not repeat a hiss in the same chase.")
		return

	# Advance the pulse clock without depending on the audio driver's timing.
	joe.stop_heartbeat()
	joe.update_heartbeat(4.5, 0.1)
	if pulse.playing:
		_fail("Beyond four tiles only footsteps should warn of a hidden pursuer.")
		return
	var distant_beats: int = _count_beats(joe, 3.5)
	var distant_volume: float = pulse.volume_db
	var close_beats: int = _count_beats(joe, 1.0)
	if close_beats <= distant_beats or pulse.volume_db <= distant_volume:
		_fail("Approach must accelerate and strengthen a single heartbeat.")
		return
	joe.update_heartbeat(INF, 0.4)
	if joe.pulse_intensity <= 0.0 or joe.pulse_intensity >= 1.0:
		_fail("The pulse must ease off gradually.")
		return
	for frame in range(160):
		joe.update_heartbeat(INF, 1.0 / 60.0)
	if joe.pulse_intensity > 0.0:
		_fail("The pulse must settle to silence.")
		return
	joe.update_heartbeat(1.0, 0.1)
	game._load_level(0)
	if pulse.playing or joe.pulse_intensity > 0.0:
		_fail("Loading a level must reset the heartbeat.")
		return
	game.queue_free()
	await create_timer(0.35).timeout
	print("PASS: beam-only hiss, pack suppression, heartbeat range, tempo, recovery and reset")
	quit()


func _count_beats(joe: CharacterBody2D, distance: float) -> int:
	joe.stop_heartbeat()
	var beats: int = 0
	for frame in range(240):
		var phase: float = joe.pulse_phase
		joe.update_heartbeat(distance, 1.0 / 60.0)
		if joe.pulse_phase < phase:
			beats += 1
	return beats


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
