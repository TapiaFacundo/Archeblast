class_name CannonBall
extends Area2D

var direction: Vector2 = Vector2.ZERO
var speed: float = 150.0
var damage: float = 20.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)

func setup(p_direction: Vector2, p_damage: float) -> void:
	direction = p_direction
	damage = p_damage
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		apply_knockback_to_enemy(body)

func apply_knockback_to_enemy(enemy: Node2D) -> void:
	if enemy.has_method("apply_knockback"):
		enemy.apply_knockback(direction * 350.0)

func _on_screen_exited() -> void:
	queue_free()
