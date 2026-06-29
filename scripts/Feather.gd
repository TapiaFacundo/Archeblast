extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 150.0
var damage: float = 0.0
var damage_multiplier: float = 1.0
var lifetime: float = 2.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func setup(p_direction: Vector2, p_damage: float, p_damage_mult: float, p_speed: float) -> void:
	direction = p_direction.normalized()
	damage = p_damage
	damage_multiplier = p_damage_mult
	speed = p_speed
	rotation = direction.angle()
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage * damage_multiplier)
		queue_free()
