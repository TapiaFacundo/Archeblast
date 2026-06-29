extends Node2D

@onready var ray_area = $RayArea
@onready var collision_shape = $RayArea/CollisionShape2D
@onready var tick_timer = $Timer

var damage: float = 20.0
var ray_length: float = 2000.0
var ray_width: float = 12.0
var start_offset: float = 22.0
var enemies_inside: Array = []
var damage_multiplier: float = 1.0

var is_evolved: bool = false
var rotation_speed: float = 0.9

func _ready() -> void:
	tick_timer.timeout.connect(_on_tick_timeout)
	ray_area.body_entered.connect(_on_body_entered)
	ray_area.body_exited.connect(_on_body_exited)
	setup_shape()
	tick_timer.start()

func setup(p_direction: Vector2, p_damage: float, p_damage_mult: float) -> void:
	rotation = p_direction.angle()
	damage = p_damage
	damage_multiplier = p_damage_mult

func setup_shape() -> void:
	var rect = RectangleShape2D.new()
	rect.size = Vector2(ray_length, ray_width)
	collision_shape.shape = rect
	collision_shape.position = Vector2(start_offset + ray_length / 2.0, 0)

func _process(delta: float) -> void:
	if not is_evolved:
		return
	rotation += rotation_speed * delta

func _on_tick_timeout() -> void:
	for enemy in enemies_inside:
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			enemy.take_damage(damage * damage_multiplier)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		enemies_inside.append(body)

func _on_body_exited(body: Node2D) -> void:
	enemies_inside.erase(body)

func _draw() -> void:
	var start_point = Vector2(start_offset, 0)
	var end_point = Vector2(start_offset + ray_length, 0)
	draw_line(start_point, end_point, Color(0.5, 0.1, 0.8), ray_width)
	draw_line(start_point, end_point, Color(0.8, 0.6, 1.0), ray_width * 0.4)
