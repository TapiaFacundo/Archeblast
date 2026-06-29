extends Area2D
var direction: Vector2 = Vector2.RIGHT
var speed: float = 400.0
var damage: float = 0.0
var max_range: float = 150.0
var start_position: Vector2

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func setup(p_direction: Vector2, p_damage: float, p_max_range: float, p_speed: float = 400.0, p_scale: float = 1.0) -> void:
	direction = p_direction.normalized()
	damage = p_damage
	max_range = p_max_range
	speed = p_speed
	rotation = direction.angle()
	scale = Vector2.ONE * p_scale
	start_position = global_position

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	if global_position.distance_to(start_position) >= max_range:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
