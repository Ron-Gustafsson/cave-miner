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

func _ready() -> void:
	$PickupSound.stream = _make_pickup_sound()
	$DamageSound.stream = _make_damage_sound()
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
	if lives <= 0 or transitioning:
		return
	invulnerable_seconds = maxf(0.0, invulnerable_seconds - delta)
	for child in $Rats.get_children():
		var rat: CaveRat = child
		if rat.state != CaveRat.State.DEAD and rat.global_position.distance_to($MinerJoe.global_position) <= 39.0 and rat.get_node("ContactArea").overlaps_body($MinerJoe):
			take_damage()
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


func _make_damage_sound() -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var sample_count: int = 7718
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(sample_count * 2)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 92571
	var phase: float = 0.0
	for sample_index in range(sample_count):
		var progress: float = float(sample_index) / float(sample_count)
		phase += TAU * (155.0 - 90.0 * progress) / 22050.0
		var fade: float = pow(1.0 - progress, 1.8)
		var noise: float = random.randf_range(-1.0, 1.0) * 0.25 * pow(1.0 - progress, 3.0)
		var sample: int = roundi((sin(phase) * 0.68 + noise) * fade * 13000.0)
		samples.encode_s16(sample_index * 2, sample)
	stream.data = samples
	return stream


func take_damage() -> void:
	if lives <= 0 or invulnerable_seconds > 0.0 or transitioning:
		return
	lives -= 1
	invulnerable_seconds = $MinerJoe.settings.damage_immunity_seconds
	$DamageSound.play()
	$MinerJoe.show_damage(invulnerable_seconds)
	_update_lives()
	if lives == 0:
		$MinerJoe.is_dead = true
		_show_game_over()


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
		take_damage()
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
	var level: CaveLevel = CaveLevelCatalog.level(index)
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
	$Terrain.load_layout(level.layout)
	for previous_rat in $Rats.get_children():
		previous_rat.free()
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
	if progress_save_failed:
		$HUD/Root/Hint.text = "Progress could not be saved."


func _on_key_body_entered(body: Node2D) -> void:
	if body != $MinerJoe or has_key or transitioning or lives <= 0:
		return
	has_key = true
	_play_pickup_sound()
	$Key.hide()
	$Key.set_deferred("monitoring", false)
	$Exit.set_unlocked(true)
	_update_status()


func _on_exit_body_entered(body: Node2D) -> void:
	if body != $MinerJoe or transitioning or lives <= 0:
		return
	if not has_key:
		$HUD/Root/Hint.text = "The exit is locked. Find the key."
		return
	transitioning = true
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
	pause_menu.get_node("Center/Content/Status").text = "Progress could not be saved" if progress_save_failed else "Two levels complete; more are in development"
	pause_menu.get_node("Center/Content/Continue").hide()
	pause_menu.get_node("Center/Content/Restart").hide()
	pause_menu.get_node("Center/Content/Play").text = "Play Again"


func _update_status() -> void:
	$HUD/Root/LevelStatus.text = "Level %d  ·  Key %s" % [level_index + 1, "Yes" if has_key else "No"]
	$HUD/Root/Hint.text = "Reach the exit" if has_key else "Find the key, then reach the exit"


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
