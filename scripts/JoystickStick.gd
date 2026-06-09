extends Node2D

var radius: float = 31.5
var color: Color = Color(1, 1, 1, 0.6)

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
