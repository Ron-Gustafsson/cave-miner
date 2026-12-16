extends Control

const DURATION: float = 0.48
var remaining: float = 0.0
var impact: Vector2 = Vector2.ZERO
var fatal_hit: bool = false


func trigger(screen_position: Vector2, fatal: bool) -> void:
	impact = screen_position
	fatal_hit = fatal
	remaining = DURATION
	queue_redraw()


func clear() -> void:
	remaining = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if remaining <= 0.0 or (get_tree().paused and not fatal_hit):
		return
	remaining = maxf(0.0, remaining - delta)
	queue_redraw()


func _draw() -> void:
	if remaining <= 0.0:
		return
	var progress: float = 1.0 - remaining / DURATION
	var fade: float = 1.0 - progress
	# A short border pulse leaves the playfield and menu readable.
	for index in range(5):
		var inset: float = float(index) * 7.0
		var bounds: Rect2 = Rect2(Vector2.ONE * inset, size - Vector2.ONE * inset * 2.0)
		draw_rect(bounds, Color(0.9, 0.12, 0.19, fade * (0.32 - float(index) * 0.055)), false, 7.0)
	if progress < 0.55:
		for index in range(9):
			var direction: Vector2 = Vector2.from_angle(float(index) * TAU / 9.0)
			var distance: float = 24.0 + progress * 66.0
			draw_line(impact + direction * distance, impact + direction * (distance + 13.0 * fade), Color(1.0, 0.8, 0.59, fade), 3.0, true)
	var center: Vector2 = impact + Vector2(0, -40.0 - progress * 32.0)
	for side in [-1, 1]:
		draw_set_transform(center + Vector2(float(side) * progress * 9.0, 0), float(side) * progress * 0.3, Vector2(float(side), 1.0))
		var half: PackedVector2Array = PackedVector2Array([Vector2(0, -4), Vector2(5, -9), Vector2(11, -8), Vector2(14, -3), Vector2(12, 3), Vector2(0, 14), Vector2(3, 5), Vector2(0, 2), Vector2(3, -1)])
		draw_colored_polygon(half, Color(1.0, 0.28, 0.37, fade))
	draw_set_transform(Vector2.ZERO)
