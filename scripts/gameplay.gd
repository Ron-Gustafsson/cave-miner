class_name CaveGameplay
extends Node2D

const MENU_SCENE: PackedScene = preload("res://scenes/main_menu.tscn")
const RAT_SCENE: PackedScene = preload("res://scenes/cave_rat.tscn")
const HEART_SCENE: PackedScene = preload("res://scenes/heart_pickup.tscn")
const DYNAMITE_SCENE: PackedScene = preload("res://scenes/cave_dynamite.tscn")
const DYNAMITE_PICKUP_SCENE: PackedScene = preload("res://scenes/dynamite_pickup.tscn")
const STARTING_LIVES: int = 3
const MAX_LIVES: int = 5
const STARTING_DYNAMITE: int = 5
const SHAKE_DURATION: float = 0.24
const SHAKE_STRENGTH: float = 7.0

var pause_menu: CaveMenu
var level_index: int = 0
var has_key: bool = false
var transitioning: bool = false
var lives: int = STARTING_LIVES
var invulnerable_seconds: float = 0.0
var dynamite_count: int = STARTING_DYNAMITE
var starting_level_index: int = 0
var progress: CaveProgress = CaveProgress.new()
var progress_save_failed: bool = false
var shake_remaining: float = 0.0
var key_view_cell: Vector2i = Vector2i.ZERO
@onready var preferences: CavePreferences = get_node("/root/Preferences")
@onready var camera: Camera2D = $MinerJoe/Camera2D

func _ready() -> void:
	preferences.changed.connect(_on_preferences_changed)
	$Rats.rat_sound.connect($MinerJoe/CaveAmbience.on_rat_sound)
	$PickupSound.stream = _make_pickup_sound()
	$ExitSound.stream = _make_exit_sound()
	$HUD/Root/Back.pressed.connect(_on_back_pressed)
	$Key.body_entered.connect(_on_key_body_entered)
	$Exit.body_entered.connect(_on_exit_body_entered)
	$HUD/Root/Throw.pressed.connect(throw_dynamite)
	$HUD/Root/Place.pressed.connect(place_dynamite)
	progress.load_progress()
	if starting_level_index < 0 or starting_level_index >= CaveLevelCatalog.count() or starting_level_index > progress.unlocked_index:
		starting_level_index = 0
	_load_level(starting_level_index)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_T:
			throw_dynamite()
		elif event.physical_keycode == KEY_P:
			place_dynamite()


func _physics_process(delta: float) -> void:
	_update_camera_shake(delta)
	if lives <= 0 or transitioning:
		return
	invulnerable_seconds = maxf(0.0, invulnerable_seconds - delta)
	if key_view_cell != Vector2i.ZERO and not has_key:
		# Ease one tile toward the shaft without changing zoom or revealing hidden objects.
		var lookout: Vector2 = $Terrain.map_to_local(key_view_cell)
		var tile_size: float = $Terrain.settings.tile_size
		var distance: float = $MinerJoe.position.distance_to(lookout) / tile_size
		camera.position = lookout.direction_to($Key.position) * tile_size * (1.0 - smoothstep(0.0, 3.0, distance))
	_update_visibility()
	var nearest_chaser: float = $Rats.update_chase_audio(delta)
	$MinerJoe.update_heartbeat(nearest_chaser, delta)
	$MinerJoe/CaveAmbience.update_mix(delta, $MinerJoe.drilling, nearest_chaser < $MinerJoe.settings.rat_sound_range_tiles)
	for child in $Rats.get_children():
		var rat: CaveRat = child
		if rat.state != CaveRat.State.DEAD and rat.global_position.distance_to($MinerJoe.global_position) <= 39.0 and rat.get_node("ContactArea").overlaps_body($MinerJoe):
			take_damage(rat.global_position)
			if lives <= 0:
				return
	for child in $Hearts.get_children():
		var heart: CaveHeart = child
		if lives < MAX_LIVES and not heart.is_queued_for_deletion() and heart.global_position.distance_to($MinerJoe.global_position) <= 42.0 and heart.overlaps_body($MinerJoe):
			lives += 1
			_update_lives()
			_play_pickup_sound()
			heart.queue_free()
	for child in $DynamitePickups.get_children():
		var pickup: CaveDynamitePickup = child
		if not pickup.is_queued_for_deletion() and pickup.global_position.distance_to($MinerJoe.global_position) <= 42.0 and pickup.overlaps_body($MinerJoe):
			dynamite_count += 1
			_update_dynamite()
			_play_pickup_sound()
			pickup.queue_free()


func _update_visibility() -> void:
	if not has_key:
		_reveal($Key)
	_reveal($Exit)
	for group: Node2D in [$Rats, $Hearts, $DynamitePickups]:
		for item: Node2D in group.get_children():
			_reveal(item)


func _reveal(item: Node2D) -> void:
	var origin: Vector2 = $MinerJoe.global_position
	var alpha: float = $MinerJoe.lamp_visibility(item.global_position - origin)
	for charge: CaveDynamite in $Dynamites.get_children():
		if charge.exploded and charge.global_position.distance_to(item.global_position) < charge.settings.tile_size * charge.settings.dynamite_radius_tiles:
			alpha = maxf(alpha, minf(1.0, charge.explosion_light.energy))
	var rat: CaveRat = item as CaveRat
	var clear_view: bool = true
	if (alpha > 0.0 or (rat != null and rat.needs_sight())) and origin != item.global_position:
		var ray: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(origin, item.global_position, 1)
		if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			clear_view = false
			alpha = 0.0
	if rat != null:
		rat.update_visibility(alpha, clear_view)
		# Reflections, explosion light and the nearby ambient light cannot trigger a hiss.
		var offset: Vector2 = item.global_position - origin
		rat.in_beam = clear_view and alpha >= 0.35 and not offset.is_zero_approx() and $MinerJoe.lamp_visibility(offset, true) >= 0.35
		return
	item.visible = alpha > 0.0
	item.modulate.a = alpha


func _play_pickup_sound() -> void:
	$PickupSound.play()


func _make_pickup_sound() -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var sample_count: int = 7718
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(sample_count * 2)
	var notes: Array[float] = [523.25, 659.25, 783.99]
	for sample_index in range(sample_count):
		var progress: float = float(sample_index) / float(sample_count)
		var note_index: int = mini(int(progress * 3.0), 2)
		var note_progress: float = fmod(progress * 3.0, 1.0)
		var envelope: float = (1.0 - note_progress) * minf(1.0, note_progress * 30.0)
		var phase: float = float(sample_index) * TAU * notes[note_index] / 22050.0
		var sample: int = roundi((sin(phase) + sin(phase * 2.0) * 0.2) * envelope * 8500.0)
		samples.encode_s16(sample_index * 2, sample)
	stream.data = samples
	return stream


func take_damage(source: Vector2 = Vector2.INF) -> void:
	if lives <= 0 or invulnerable_seconds > 0.0 or transitioning:
		return
	lives -= 1
	invulnerable_seconds = $MinerJoe.settings.damage_immunity_seconds
	if lives == 0:
		$MinerJoe.stop_heartbeat()
		$MinerJoe/CaveAmbience.stop()
		$DamageSound.stop()
		$GameOverSound.play()
	else:
		$DamageSound.play()
	preferences.vibrate_damage()
	if preferences.camera_shake_enabled:
		shake_remaining = SHAKE_DURATION
		camera.offset = Vector2(SHAKE_STRENGTH, 0.0)
	$MinerJoe.show_damage(invulnerable_seconds, source)
	$HUD/DamageFeedback.trigger($MinerJoe.get_global_transform_with_canvas().origin, lives == 0)
	_update_lives()
	if lives == 0:
		$MinerJoe.is_dead = true
		_show_game_over()


func _update_camera_shake(delta: float) -> void:
	if shake_remaining <= 0.0:
		return
	shake_remaining = maxf(0.0, shake_remaining - delta)
	var fade: float = shake_remaining / SHAKE_DURATION
	var elapsed: float = SHAKE_DURATION - shake_remaining
	camera.offset = Vector2(cos(elapsed * 58.0), sin(elapsed * 73.0)) * SHAKE_STRENGTH * fade


func _on_preferences_changed() -> void:
	if not preferences.camera_shake_enabled:
		_clear_camera_shake()


func _clear_camera_shake() -> void:
	shake_remaining = 0.0
	camera.offset = Vector2.ZERO


func _make_exit_sound() -> AudioStreamWAV:
	# Latch, hinge creak, then a short resolving chime; it survives level loading.
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(19845 * 2)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 31824
	for index in range(19845):
		var seconds: float = float(index) / 22050.0
		var latch: float = random.randf_range(-1.0, 1.0) * exp(-seconds * 65.0) * 0.45
		var hinge: float = sin(TAU * (140.0 * seconds + 45.0 * seconds * seconds) + sin(seconds * 49.0) * 0.6) * maxf(0.0, 1.0 - seconds / 0.45) * minf(seconds * 50.0, 1.0) * 0.17
		var chime: float = 0.0
		for note in range(3):
			var elapsed: float = seconds - 0.24 - float(note) * 0.1
			if elapsed > 0.0:
				var frequency: float = [523.25, 659.25, 1046.5][note]
				chime += sin(TAU * frequency * elapsed) * exp(-elapsed * 8.0) * minf(elapsed * 100.0, 1.0) * 0.16
		var fade: float = minf(1.0, (0.9 - seconds) * 30.0)
		samples.encode_s16(index * 2, roundi((latch + hinge + chime) * fade * 24000.0))
	stream.data = samples
	return stream


func throw_dynamite() -> void:
	_spawn_dynamite(true)


func place_dynamite() -> void:
	_spawn_dynamite(false)


func _spawn_dynamite(thrown: bool) -> void:
	if dynamite_count <= 0 or lives <= 0 or transitioning or get_tree().paused:
		return
	var direction: Vector2 = $MinerJoe.facing.normalized()
	var dynamite: CaveDynamite = DYNAMITE_SCENE.instantiate()
	dynamite.configure(direction, thrown)
	dynamite.global_position = $MinerJoe.global_position + direction * 28.0 if thrown else $MinerJoe.global_position
	$Dynamites.add_child(dynamite)
	dynamite_count -= 1
	_update_dynamite()


func detonate_dynamite(center: Vector2) -> void:
	var radius: float = $MinerJoe.settings.tile_size * $MinerJoe.settings.dynamite_radius_tiles
	var center_cell: Vector2i = $Terrain.local_to_map($Terrain.to_local(center))
	var cell_range: int = ceili($MinerJoe.settings.dynamite_radius_tiles) + 1
	var dirt_to_remove: Array[Vector2i] = []
	for y in range(center_cell.y - cell_range, center_cell.y + cell_range + 1):
		for x in range(center_cell.x - cell_range, center_cell.x + cell_range + 1):
			var cell: Vector2i = Vector2i(x, y)
			if not $Terrain.navigation_grid.is_in_boundsv(cell) or not $Terrain.is_dirt(cell):
				continue
			var cell_center: Vector2 = $Terrain.to_global($Terrain.map_to_local(cell))
			if center.distance_to(cell_center) <= radius and not _rock_blocks_blast(center, cell_center):
				dirt_to_remove.append(cell)
	if $MinerJoe.global_position.distance_to(center) <= radius and not _rock_blocks_blast(center, $MinerJoe.global_position):
		take_damage(center)
	for child in $Rats.get_children():
		var rat: CaveRat = child
		if rat.state != CaveRat.State.DEAD and rat.global_position.distance_to(center) <= radius and not _rock_blocks_blast(center, rat.global_position):
			rat.die()
	for cell in dirt_to_remove:
		$Terrain.remove_dirt(cell)


func _rock_blocks_blast(from_position: Vector2, to_position: Vector2) -> bool:
	var distance: float = from_position.distance_to(to_position)
	var steps: int = ceili(distance / 8.0)
	for step in range(1, steps + 1):
		var sample: Vector2 = from_position.lerp(to_position, float(step) / float(steps))
		if $Terrain.is_rock($Terrain.local_to_map($Terrain.to_local(sample))):
			return true
	return false


func _load_level(index: int) -> void:
	if index < 0 or index >= CaveLevelCatalog.count():
		push_error("Invalid level index: %d" % index)
		return
	_setup_level(index, CaveLevelCatalog.level(index))


func _setup_level(index: int, level: CaveLevel) -> void:
	if not level.is_valid():
		push_error("Invalid level data: %d" % index)
		return
	level_index = index
	has_key = false
	transitioning = false
	invulnerable_seconds = 0.0
	dynamite_count = STARTING_DYNAMITE
	$PickupSound.stop()
	$DamageSound.stop()
	$GameOverSound.stop()
	_clear_camera_shake()
	$HUD/DamageFeedback.clear()
	$Terrain.load_level(level)
	key_view_cell = level.key_view_cell
	camera.position = Vector2.ZERO
	var extent: Vector2i = $Terrain.navigation_grid.region.size * $Terrain.settings.tile_size
	camera.limit_right = extent.x
	camera.limit_bottom = extent.y
	for previous_rat in $Rats.get_children():
		previous_rat.free()
	$Rats.hiss_delay = 0.0
	$MinerJoe/CaveAmbience.reset(level.wet_cave)
	for previous_heart in $Hearts.get_children():
		previous_heart.free()
	for previous_pickup in $DynamitePickups.get_children():
		previous_pickup.free()
	for previous_dynamite in $Dynamites.get_children():
		previous_dynamite.free()
	$MinerJoe.position = $Terrain.map_to_local(level.spawn_cell)
	$MinerJoe.velocity = Vector2.ZERO
	$MinerJoe.reset_health_state()
	$HUD/Root/VirtualJoystick.reset()
	$Key.position = $Terrain.map_to_local(level.key_cell)
	$Key.show()
	$Key.monitoring = true
	$Exit.position = $Terrain.map_to_local(level.exit_cell)
	$Exit.set_unlocked(false)
	var direct_rat: CaveRat
	for rat_index in range(level.rat_cells.size()):
		var rat: CaveRat = RAT_SCENE.instantiate()
		var tactic: CaveRat.Tactic = CaveRat.Tactic.DIRECT if rat_index % 2 == 0 else CaveRat.Tactic.FLANK
		rat.configure($Terrain, $MinerJoe, level.rat_cells[rat_index], tactic, rat_index)
		if tactic == CaveRat.Tactic.FLANK:
			rat.partner = direct_rat
		else:
			direct_rat = rat
		$Rats.add_child(rat)
	for heart_cell in level.heart_cells:
		var heart: CaveHeart = HEART_SCENE.instantiate()
		heart.position = $Terrain.map_to_local(heart_cell)
		$Hearts.add_child(heart)
	for dynamite_cell in level.dynamite_cells:
		var pickup: CaveDynamitePickup = DYNAMITE_PICKUP_SCENE.instantiate()
		pickup.position = $Terrain.map_to_local(dynamite_cell)
		$DynamitePickups.add_child(pickup)
	_update_status()
	_update_lives()
	_update_dynamite()
	_update_visibility()


func _on_key_body_entered(body: Node2D) -> void:
	if body != $MinerJoe or has_key or transitioning or lives <= 0:
		return
	has_key = true
	camera.position = Vector2.ZERO
	_play_pickup_sound()
	$Key.hide()
	$Key.set_deferred("monitoring", false)
	$Exit.set_unlocked(true)
	_update_status()


func _on_exit_body_entered(body: Node2D) -> void:
	if body != $MinerJoe or not has_key or transitioning or lives <= 0:
		return
	transitioning = true
	$MinerJoe.stop_heartbeat()
	$MinerJoe/CaveAmbience.stop()
	$ExitSound.play()
	if progress.complete_level(level_index):
		progress_save_failed = not progress.save_progress()
		if progress_save_failed:
			push_warning("Level progress could not be saved.")
	if level_index + 1 < CaveLevelCatalog.count():
		call_deferred("_load_level", level_index + 1)
	else:
		call_deferred("_show_prototype_completion")


func _show_prototype_completion() -> void:
	_open_pause_menu()
	pause_menu.get_node("Center/Content/Title").text = "TEST LEVELS CLEARED"
	var status: String = "%d levels complete. More are in development." % CaveLevelCatalog.count()
	pause_menu.get_node("Center/Content/Status").text = "Progress could not be saved" if progress_save_failed else status
	pause_menu.get_node("Center/Content/Continue").hide()
	pause_menu.get_node("Center/Content/Restart").hide()
	pause_menu.get_node("Center/Content/Play").text = "Play Again"


func _update_status() -> void:
	$HUD/Root/LevelStatus.text = "Level %d  ·  Key %s" % [level_index + 1, "Yes" if has_key else "No"]
	$HUD/Root/SaveError.visible = progress_save_failed


func _update_lives() -> void:
	$HUD/Root/LivesStatus.text = "Lives: %s%s" % ["♥ ".repeat(lives), "♡ ".repeat(MAX_LIVES - lives)]


func _update_dynamite() -> void:
	$HUD/Root/DynamiteStatus.text = "Dynamite: %d" % dynamite_count


func _show_game_over() -> void:
	if pause_menu != null:
		return
	$HUD/Root/VirtualJoystick.reset()
	pause_menu = MENU_SCENE.instantiate()
	pause_menu.in_game = true
	pause_menu.game_over = true
	pause_menu.retry_requested.connect(_on_retry_requested)
	$HUD.add_child(pause_menu)
	get_tree().paused = true


func _on_retry_requested() -> void:
	_restart_current_level()


func _on_restart_requested() -> void:
	_restart_current_level()


func _restart_current_level() -> void:
	$ExitSound.stop()
	pause_menu.queue_free()
	pause_menu = null
	get_tree().paused = false
	lives = STARTING_LIVES
	_load_level(level_index)


func _on_back_pressed() -> void:
	_open_pause_menu()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and is_inside_tree():
		_open_pause_menu()


func _open_pause_menu() -> void:
	if pause_menu != null:
		return
	$HUD/Root/VirtualJoystick.reset()
	pause_menu = MENU_SCENE.instantiate()
	pause_menu.in_game = true
	pause_menu.continue_requested.connect(_on_continue_requested)
	pause_menu.restart_requested.connect(_on_restart_requested)
	$HUD.add_child(pause_menu)
	get_tree().paused = true


func _on_continue_requested() -> void:
	pause_menu.queue_free()
	pause_menu = null
	get_tree().paused = false
