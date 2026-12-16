class_name CaveHeart
extends Area2D

var animation: RefCounted = preload("res://scripts/pickup_animation.gd").new()
@onready var player: Node2D = get_parent().get_parent().get_node("MinerJoe")


func _physics_process(delta: float) -> void:
	animation.update(self, player, delta)


func _draw() -> void:
	var beat: float = pow(maxf(0.0, sin(animation.time * 7.0)), 8.0) + pow(maxf(0.0, sin(animation.time * 7.0 - 1.1)), 12.0) * 0.45
	var size: float = 1.0 + beat * animation.proximity * 0.17
	draw_set_transform(Vector2(0, -sin(animation.time * 2.0) * animation.proximity * 2.0), 0.0, Vector2.ONE * size)
	var heart: PackedVector2Array = PackedVector2Array([Vector2(0, -11), Vector2(-7, -17), Vector2(-15, -16), Vector2(-21, -10), Vector2(-21, -3), Vector2(-16, 5), Vector2(0, 21), Vector2(16, 5), Vector2(21, -3), Vector2(21, -10), Vector2(15, -16), Vector2(7, -17)])
	draw_colored_polygon(heart, Color("#ed425b"))
	var border: PackedVector2Array = heart.duplicate()
	border.append(heart[0])
	draw_polyline(border, Color("#602338"), 2.5, true)
	draw_polyline(PackedVector2Array([Vector2(-17, 1), Vector2(0, 17), Vector2(17, 1)]), Color("#bb2d4d"), 3.0, true)
	draw_arc(Vector2(-10, -7), 5.0, PI, TAU, 12, Color("#ffb9bc"), 3.0, true)
	draw_circle(Vector2(-15, -6), 1.8, Color("#fff0d6"))
	draw_set_transform(Vector2.ZERO)
	animation.draw_sparkle(self, Color("#ffd6c4"))
