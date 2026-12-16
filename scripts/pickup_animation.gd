extends RefCounted

var time: float = 0.0
var proximity: float = 0.0


func update(item: Node2D, player: Node2D, delta: float) -> void:
	time = fposmod(time + delta, 120.0)
	var target: float = clampf(1.0 - item.global_position.distance_to(player.global_position) / 160.0, 0.0, 1.0)
	if target > 0.0:
		var sight: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(item.global_position, player.global_position, 1)
		if not item.get_world_2d().direct_space_state.intersect_ray(sight).is_empty():
			target = 0.0
	proximity = move_toward(proximity, target, delta * 4.0)
	item.queue_redraw()


func draw_sparkle(canvas: CanvasItem, tint: Color) -> void:
	if proximity < 0.01:
		return
	var position: Vector2 = Vector2(cos(time * 2.2) * 24.0, sin(time * 2.2) * 21.0 - 4.0)
	var length: float = (2.0 + absf(sin(time * 4.0)) * 3.0) * proximity
	tint.a = proximity * 0.85
	canvas.draw_line(position - Vector2(length, 0), position + Vector2(length, 0), tint, 1.5, true)
	canvas.draw_line(position - Vector2(0, length), position + Vector2(0, length), tint, 1.5, true)
