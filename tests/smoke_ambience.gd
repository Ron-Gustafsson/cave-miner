extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game: CaveGameplay = load("res://scenes/gameplay.tscn").instantiate()
	root.add_child(game)
	var joe: CharacterBody2D = game.get_node("MinerJoe")
	var ambience: AudioStreamPlayer2D = joe.get_node("CaveAmbience")
	ambience.rng.seed = 166
	for trial in range(32):
		ambience.reset()
		var first_drop: float = ambience.due[ambience.Sound.DROP]
		if first_drop < 1.5 or first_drop > 3.5:
			_fail("The first drop should arrive within 1.5 to 3.5 seconds.")
			return
		if ambience.due[ambience.Sound.STONE] > 13.0 or ambience.due[ambience.Sound.AIR] > 15.0 or ambience.due[ambience.Sound.RUMBLE] > 36.0:
			_fail("Short levels must schedule all four sounds early.")
			return
	# Force each cue due without waiting for the rarest one in real time.
	for kind in range(4):
		ambience.reset()
		ambience.due[kind] = 0.0
		ambience.update_mix(0.01, false, false)
		if not ambience.playing or not ambience.CLIPS[kind].has(ambience.stream):
			_fail("Each cave cue must start its own stream when due.")
			return
		if kind == ambience.Sound.AIR:
			var duration: float = ambience.stream.get_length() / ambience.pitch_scale
			if duration < 5.0 or duration > 12.0:
				_fail("Air must swell for five to twelve seconds.")
				return
	ambience.stop()
	ambience.silence_due = 0.0
	ambience.finished.emit()
	ambience.due[0] = 0.0
	var silence: float = ambience.quiet_left
	if silence < 4.0 or silence > 10.0:
		_fail("A scheduled silence must last 4 to 10 seconds.")
		return
	ambience.update_mix(silence - 0.01, false, false)
	if ambience.playing:
		_fail("A due drop must wait for the full quiet interval.")
		return
	ambience.update_mix(0.02, false, false)
	if not ambience.playing:
		_fail("A due drop must play once the quiet interval ends.")
		return

	game._load_level(1)
	var squad: RatSquad = game.get_node("Rats")
	var rat: CaveRat = squad.get_child(0)
	for child in squad.get_children():
		child.set_physics_process(false)
		child.set_process(false)
	rat.position = joe.position + Vector2.DOWN * 275.0
	rat.state = CaveRat.State.CHASE
	joe.facing = Vector2.UP
	ambience.due[ambience.Sound.AIR] = 0.0
	for frame in range(4):
		await physics_frame
	if not ambience.playing or ambience.danger_gain != 1.0:
		_fail("A silent pursuer must not be given away by ducking.")
		return
	var base_db: float = ambience.volume_db
	ambience.update_mix(0.25, true, true)
	if not is_equal_approx(db_to_linear(ambience.volume_db - base_db), 0.6):
		_fail("Drilling must leave 60 percent of the ambience.")
		return
	game._open_pause_menu()
	var remaining: float = ambience.due[0]
	for frame in range(3):
		await physics_frame
	if not ambience.stream_paused or ambience.due[0] != remaining:
		_fail("Pausing must suspend both the stream and the scheduler.")
		return
	game._on_continue_requested()

	# Exercise the real step trigger, including a patrol outside audible range.
	rat.state = CaveRat.State.PATROL
	rat.position = joe.position + Vector2.DOWN * 350.0
	_step(rat)
	if ambience.step_hold > 0.0:
		_fail("A distant step must not affect the mix.")
		return
	rat.position = joe.position + Vector2.DOWN * 170.0
	_step(rat)
	ambience.update_mix(0.2, false, false)
	if not is_equal_approx(db_to_linear(ambience.volume_db - base_db), 0.25):
		_fail("An audible patrol must lower ambience to a quarter.")
		return
	rat.state = CaveRat.State.CHASE
	_step(rat)
	ambience.update_mix(0.2, false, true)
	ambience.due[0] = 0.0
	ambience.update_mix(1.0, false, true)
	if ambience.playing or ambience.danger_gain != 0.0:
		_fail("A chase must suppress active and pending ambience.")
		return
	ambience.update_mix(3.0, false, false)
	if not ambience.playing or ambience.danger_gain >= 0.6 or ambience.danger_gain <= 0.3:
		_fail("Recovery must be gradual.")
		return
	ambience.update_mix(4.0, false, false)
	if ambience.danger_gain != 1.0:
		_fail("Normal gain must return after the chase.")
		return
	game._load_level(0)
	if ambience.playing or ambience.step_hold > 0.0 or ambience.chase_heard:
		_fail("New levels must clear the old stream and threat state.")
		return
	ambience.due[0] = 0.0
	ambience.update_mix(0.1, false, false)
	game.lives = 1
	game.take_damage()
	if ambience.playing:
		_fail("Game Over must stop the cave sounds.")
		return
	# Let the mixer process the last stop and the Game Over cue before teardown.
	await create_timer(0.15).timeout
	game.get_node("GameOverSound").stop()
	paused = false
	await create_timer(0.25).timeout
	game.queue_free()
	await create_timer(0.5).timeout
	print("PASS: cave sounds, silence, pause, drilling, patrol, chase, recovery, reset and Game Over")
	quit()


func _step(rat: CaveRat) -> void:
	rat.visual_previous_position = rat.position - Vector2.RIGHT
	rat.step_distance = 36.0
	rat._process(1.0 / 60.0)


func _fail(message: String) -> void:
	paused = false
	push_error(message)
	quit(1)
