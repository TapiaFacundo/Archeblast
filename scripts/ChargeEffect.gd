extends Node2D

var radius: float = 0.0
var color: Color = Color(0.3, 1.0, 0.3, 0.8)

func _draw() -> void:
	if radius > 0.0:
		draw_circle(Vector2.ZERO, radius, color)

func set_radius(value: float) -> void:
	radius = value
	queue_redraw()
