extends AudioStreamPlayer2D

enum Sound { DROP, STONE, AIR, RUMBLE }

const CLIPS := [
	[preload("res://assets/audio/cave_drop1.wav"), preload("res://assets/audio/cave_drop2.wav")],
	[preload("res://assets/audio/cave_stone1.wav"), preload("res://assets/audio/cave_stone2.wav")],
	[preload("res://assets/audio/cave_air1.wav"), preload("res://assets/audio/cave_air2.wav")],
	[preload("res://assets/audio/cave_rumble.wav")],
]
# Give short levels a varied opening before using the regular repeat intervals.
const FIRST_DELAYS := [Vector2(1.5, 3.5), Vector2(5, 13), Vector2(6, 15), Vector2(15, 36)]
const INTERVALS := [Vector2(5, 14), Vector2(10, 26), Vector2(10, 22), Vector2(22, 49)]
const LEVELS_DB := [-23.0, -24.0, -27.0, -26.0]
const RECOVERY_SECONDS: float = 6.5

@export_range(0.0, 1.0, 0.01) var ambience_level: float = 1.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var due: Array[float] = []
var quiet_left: float = 0.0
var silence_due: float = 0.0
var step_hold: float = 0.0
var chase_heard: bool = false
var danger_gain: float = 1.0
var drill_gain: float = 1.0
var clip_db: float = 0.0
var drop_interval: Vector2 = INTERVALS[Sound.DROP]


func _ready() -> void:
	finished.connect(_rest)


func reset(wet_cave: bool = false) -> void:
	stop()
	drop_interval = Vector2(3.0, 8.0) if wet_cave else INTERVALS[Sound.DROP]
	step_hold = 0.0
	chase_heard = false
	danger_gain = 1.0
	drill_gain = 1.0
	quiet_left = 0.0
	silence_due = rng.randf_range(24.0, 48.0)
	due.resize(CLIPS.size())
	for sound in range(CLIPS.size()):
		_schedule(sound, FIRST_DELAYS[sound])


func _schedule(sound: int, interval: Vector2) -> void:
	due[sound] = rng.randf_range(interval.x, interval.y)


func _rest() -> void:
	# Let the full echo decay before a quiet stretch begins.
	if silence_due <= 0.0:
		quiet_left = rng.randf_range(4.0, 10.0)
		silence_due = quiet_left + rng.randf_range(28.0, 55.0)
	else:
		quiet_left = rng.randf_range(0.65, 1.8)


func on_rat_sound(chasing: bool) -> void:
	# Latch on a real sound, never on a hidden rat's detection radius.
	step_hold = 0.5
	if chasing:
		chase_heard = true


func update_mix(delta: float, drilling: bool, chase_in_range: bool) -> void:
	chase_heard = chase_heard and chase_in_range
	step_hold = maxf(0.0, step_hold - delta)
	var target: float = 0.25 if step_hold > 0.0 else 1.0
	if chase_heard:
		target = 0.0
	var rate: float = 8.0 if target < danger_gain else 1.0 / RECOVERY_SECONDS
	danger_gain = move_toward(danger_gain, target, rate * delta)
	drill_gain = move_toward(drill_gain, 0.6 if drilling else 1.0, delta * 2.5)
	if danger_gain == 0.0 or ambience_level == 0.0:
		if playing:
			stop()
		return
	if playing:
		_apply_gain()
	# Freeze the event clock during danger so cues cannot pile up.
	if target < 1.0:
		return
	silence_due -= delta
	quiet_left = maxf(0.0, quiet_left - delta)
	var next: int = 0
	for sound in range(due.size()):
		due[sound] -= delta
		if due[sound] < due[next]:
			next = sound
	if not playing and quiet_left <= 0.0 and due[next] <= 0.0:
		_play_sound(next)
		_schedule(next, drop_interval if next == Sound.DROP else INTERVALS[next])


func _apply_gain() -> void:
	volume_db = clip_db + linear_to_db(ambience_level * minf(drill_gain, danger_gain))


func _play_sound(sound: int) -> void:
	var variants: Array = CLIPS[sound]
	stream = variants[rng.randi_range(0, variants.size() - 1)]
	pitch_scale = rng.randf_range(0.84, 1.19)
	clip_db = LEVELS_DB[sound] + rng.randf_range(-2.5, 1.0)
	# Gentle stereo placement relative to Joe leaves the edges for footsteps.
	position.x = rng.randf_range(-160.0, 160.0)
	_apply_gain()
	play()
