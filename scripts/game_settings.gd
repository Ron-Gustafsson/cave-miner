class_name GameSettings
extends Resource

@export var tile_size: int = 64
@export var player_speed_tiles_per_second: float = 3.0
@export var enemy_speed_tiles_per_second: float = 2.0
@export var rat_chase_speed_tiles_per_second: float = 2.3
@export var rat_memory_seconds: float = 3.0
@export var rat_search_seconds: float = 2.0
@export var drill_duration_seconds: float = 0.4
@export var headlamp_range_tiles: float = 5.0
@export var ambient_light_range_tiles: float = 2.0
@export var rat_fade_seconds: float = 2.5
@export var rat_eye_range_tiles: float = 3.0
@export var rat_sound_range_tiles: float = 5.0
@export var damage_immunity_seconds: float = 1.2
@export var dynamite_fuse_seconds: float = 1.6
@export var dynamite_radius_tiles: float = 1.7
@export var dynamite_throw_speed: float = 460.0
@export var dynamite_throw_seconds: float = 0.4


func player_speed_pixels_per_second() -> float:
	return tile_size * player_speed_tiles_per_second
