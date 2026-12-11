class_name MinerJoystick
extends Control

var direction: Vector2 = Vector2.ZERO
var active_touch_index: int = -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func reset() -> void:
	active_touch_index = -1
	direction = Vector2.ZERO
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed and active_touch_index == -1 and get_global_rect().has_point(touch.position):
			active_touch_index = touch.index
			_set_direction(touch.position)
		elif not touch.pressed and touch.index == active_touch_index:
			active_touch_index = -1
			direction = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == active_touch_index:
		_set_direction(event.position)


func _set_direction(screen_position: Vector2) -> void:
	var center: Vector2 = global_position + size * 0.5
	direction = (screen_position - center).limit_length(size.x * 0.4) / (size.x * 0.4)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	draw_circle(center, size.x * 0.48, Color(0.9, 0.8, 0.62, 0.28))
	draw_circle(center, size.x * 0.38, Color(0.23, 0.22, 0.2, 0.56))
	draw_circle(center + direction * size.x * 0.4, size.x * 0.18, Color(0.98, 0.76, 0.31, 0.9))
