class_name LaserProjectile
extends Area2D

var direction: Vector2 = Vector2.ZERO
var speed: float = 200.0
var damage: float = 10.0

const LASER_IMPACT_SCENE = preload("res://scenes/weapons/LaserImpact.tscn")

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
		spawn_impact()
		queue_free()

func spawn_impact() -> void:
	var impact = LASER_IMPACT_SCENE.instantiate()
	impact.global_position = global_position
	get_tree().current_scene.add_child(impact)

func _on_screen_exited() -> void:
	queue_free()
