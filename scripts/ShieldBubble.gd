extends Node2D

var radius: float = 28.0
var bubble_color: Color = Color(0.3, 0.9, 0.8, 0.35)
var border_color: Color = Color(0.4, 1.0, 0.9, 0.7)

var time_left: float = 0.0
var is_active: bool = false
var blink_timer: float = 0.0
var health_component: Node = null

const BLINK_START: float = 2.0
const BLINK_RATE: float = 0.15

func _ready() -> void:
	visible = false

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, bubble_color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, border_color, 2.0)

func _process(delta: float) -> void:
	if not is_active:
		return
	
	time_left -= delta
	
	if time_left <= BLINK_START:
		blink_timer += delta
		if blink_timer >= BLINK_RATE:
			blink_timer = 0.0
			visible = not visible
	
	if time_left <= 0.0:
		is_active = false
		visible = false
		if health_component != null:
			health_component.set_shield(false)

func show_bubble(duration: float) -> void:
	time_left = duration
	is_active = true
	visible = true
	blink_timer = 0.0
	queue_redraw()
	if health_component != null:
		health_component.set_shield(true)
