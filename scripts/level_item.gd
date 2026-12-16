class_name CaveLevelItem
extends Area2D

@export var is_exit: bool = false
var unlocked: bool = false
var animation: RefCounted = preload("res://scripts/pickup_animation.gd").new()
@onready var player: Node2D = get_parent().get_node("MinerJoe")


func _physics_process(delta: float) -> void:
	if visible:
		animation.update(self, player, delta)
	else:
		animation.proximity = 0.0


func set_unlocked(value: bool) -> void:
	unlocked = value
	queue_redraw()


func _draw() -> void:
	if is_exit:
		_draw_door()
	else:
		_draw_key()


func _draw_key() -> void:
	var lift: float = sin(animation.time * 2.8) * animation.proximity * 3.0
	draw_set_transform(Vector2(0, -lift), sin(animation.time * 2.2) * animation.proximity * 0.13)
	draw_line(Vector2(-3, 0), Vector2(18, 20), Color("#634024"), 10.0, true)
	draw_line(Vector2(-3, 0), Vector2(18, 20), Color("#eab445"), 6.0, true)
	draw_polyline(PackedVector2Array([Vector2(9, 12), Vector2(8, 18), Vector2(14, 18)]), Color("#634024"), 7.0, true)
	draw_polyline(PackedVector2Array([Vector2(9, 12), Vector2(8, 18), Vector2(14, 18)]), Color("#f5cb54"), 3.0, true)
	draw_circle(Vector2(-10, -8), 13.0, Color("#634024"))
	draw_circle(Vector2(-10, -8), 10.5, Color("#f5cb54"))
	draw_circle(Vector2(-10, -8), 5.0, Color("#634024"))
	draw_circle(Vector2(-10, -8), 3.0, Color("#d49531"))
	draw_arc(Vector2(-10, -8), 8.0, PI, TAU, 12, Color("#fff1b1"), 2.0, true)
	draw_line(Vector2(1, 1), Vector2(17, 16), Color("#ffe7a0"), 1.5, true)
	draw_set_transform(Vector2.ZERO)
	animation.draw_sparkle(self, Color("#fff2b0"))


func _draw_door() -> void:
	var frame: PackedVector2Array = PackedVector2Array([Vector2(-26, 29), Vector2(-26, -23), Vector2(-18, -32), Vector2(18, -32), Vector2(26, -23), Vector2(26, 29)])
	draw_colored_polygon(frame, Color("#29303b"))
	draw_rect(Rect2(-23, -24, 46, 51), Color("#75808a"))
	draw_rect(Rect2(-19, -24, 38, 51), Color("#142a30") if unlocked else Color("#563b37"))
	draw_line(Vector2(-23, -27), Vector2(23, -27), Color("#a4a8aa"), 4.0, true)
	for side in [-1, 1]:
		for y in [-19, 0, 20]:
			draw_circle(Vector2(float(side) * 22.0, float(y)), 1.6, Color("#d0c3a2"))
	if unlocked:
		# Receding doorway and open door leaf are readable even without color.
		draw_rect(Rect2(-15, -20, 30, 43), Color("#28584f"))
		draw_rect(Rect2(-9, -17, 21, 37), Color("#142a30"))
		draw_colored_polygon(PackedVector2Array([Vector2(-19, -24), Vector2(-7, -18), Vector2(-7, 30), Vector2(-19, 25)]), Color("#a07446"))
		draw_line(Vector2(-8, -16), Vector2(-8, 27), Color("#edbd73"), 2.0, true)
		draw_circle(Vector2(-10, 5), 1.8, Color("#ffe1a0"))
		var pulse: float = 0.75 + sin(animation.time * 3.0) * 0.15
		draw_polyline(PackedVector2Array([Vector2(0, -3), Vector2(6, -9), Vector2(12, -3)]), Color(0.65, 1.0, 0.76, pulse), 2.5, true)
		draw_line(Vector2(6, -8), Vector2(6, 8), Color(0.65, 1.0, 0.76, pulse), 2.5, true)
	else:
		for x in [-12, -3, 6, 15]:
			draw_line(Vector2(float(x), -21), Vector2(float(x), 24), Color("#9b6b46"), 3.0)
		for y in [-15, 17]:
			draw_rect(Rect2(-19, y, 38, 5), Color("#353b45"))
			draw_line(Vector2(-18, y), Vector2(18, y), Color("#9da0a0"), 1.0)
		draw_line(Vector2(-17, -10), Vector2(16, 13), Color("#252b35"), 5.0, true)
		draw_arc(Vector2(0, -1), 5.0, PI, TAU, 12, Color("#c3b292"), 3.0, true)
		draw_rect(Rect2(-7, -1, 14, 12), Color("#d99949"))
		draw_circle(Vector2(0, 3), 2.0, Color("#3d292d"))
		draw_line(Vector2(0, 3), Vector2(0, 7), Color("#3d292d"), 2.0)
	draw_circle(Vector2(0, -27), 4.0, Color("#a6efb0") if unlocked else Color("#e57761"))
	draw_rect(Rect2(-27, 27, 54, 4), Color("#343841"))
	draw_line(Vector2(-25, 27), Vector2(25, 27), Color("#b1aa94"), 2.0)
