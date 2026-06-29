extends Node2D

var radius: float = 63.0
var color: Color = Color(1, 1, 1, 0.3)

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
