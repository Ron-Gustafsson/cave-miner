class_name CaveLevelItem
extends Area2D

@export var is_exit: bool = false
var unlocked: bool = false


func set_unlocked(value: bool) -> void:
	unlocked = value
	queue_redraw()


func _draw() -> void:
	if is_exit:
		draw_rect(Rect2(-23, -29, 46, 58), Color("#727b83"))
		draw_rect(Rect2(-18, -24, 36, 48), Color("#37695a") if unlocked else Color("#563d43"))
		draw_circle(Vector2(10, 0), 4, Color("#f5cb54") if unlocked else Color("#cc6161"))
	else:
		draw_circle(Vector2(-11, -7), 12, Color("#f5cb54"))
		draw_circle(Vector2(-11, -7), 5, Color("#554019"))
		draw_line(Vector2(-2, 1), Vector2(18, 19), Color("#f5cb54"), 7.0)
		draw_line(Vector2(12, 12), Vector2(12, 20), Color("#f5cb54"), 6.0)
