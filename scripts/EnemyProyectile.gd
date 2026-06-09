class_name EnemyProjectile
extends Area2D

var direction: Vector2 = Vector2.ZERO
var speed: float = 150.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)

func setup(p_direction: Vector2) -> void:
	direction = p_direction
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.name == "Hitbox":
		area.get_parent().get_node("HealthComponent").take_damage(1)
		queue_free()

func _on_screen_exited() -> void:
	queue_free()
