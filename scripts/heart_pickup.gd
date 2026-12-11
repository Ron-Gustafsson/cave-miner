class_name CaveHeart
extends Area2D


func _draw() -> void:
	# Temporary heart silhouette until the final item art is ready.
	var red: Color = Color("#e65768")
	draw_circle(Vector2(-9, -6), 11, red)
	draw_circle(Vector2(9, -6), 11, red)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -3), Vector2(20, -3), Vector2(0, 23)]), red)
