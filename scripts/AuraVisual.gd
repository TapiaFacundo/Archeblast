extends Node2D
var radius: float = 60.0
var ring_color: Color = Color(0.1, 0.7, 0.4)
var ring_thickness: float = 2.5
var ring_spacing: float = 12.0

var base_color: Color = Color(0.1, 0.7, 0.4)

func _ready() -> void:
	base_color = ring_color

func _draw() -> void:
	var current_r = ring_spacing
	while current_r <= radius:
		draw_arc(Vector2.ZERO, current_r, 0, TAU, 64, ring_color, ring_thickness, false)
		current_r += ring_spacing + ring_thickness

func update_radius(new_radius: float) -> void:
	radius = new_radius
	queue_redraw()

func flash() -> void:
	var bright_color = Color(0.9, 1.0, 0.95)
	var tween = create_tween()
	tween.tween_method(set_ring_color, base_color, bright_color, 0.4)
	tween.tween_method(set_ring_color, bright_color, base_color, 0.4)

func set_ring_color(c: Color) -> void:
	ring_color = c
	queue_redraw()
