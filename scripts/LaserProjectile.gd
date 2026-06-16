class_name LaserProjectile
extends Area2D

var direction: Vector2 = Vector2.ZERO
var speed: float = 200.0
var damage: float = 10.0

var fragment_count: int = 0
var fragment_damage: float = 0.0

const LASER_IMPACT_SCENE = preload("res://scenes/weapons/LaserImpact.tscn")
const LASER_FRAGMENT_SCENE = preload("res://scenes/weapons/LaserFragment.tscn")

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)

func setup(p_direction: Vector2, p_damage: float, p_fragment_count: int = 0, p_fragment_damage: float = 0.0) -> void:
	direction = p_direction
	damage = p_damage
	fragment_count = p_fragment_count
	fragment_damage = p_fragment_damage
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		spawn_impact()
		if fragment_count > 0:
			spawn_fragments()
		queue_free()

func spawn_fragments() -> void:
	for i in fragment_count:
		var angle = randf() * TAU
		var frag_dir = Vector2.RIGHT.rotated(angle)
		var fragment = LASER_FRAGMENT_SCENE.instantiate()
		fragment.setup(frag_dir, fragment_damage)
		fragment.global_position = global_position
		get_tree().current_scene.call_deferred("add_child", fragment)

func spawn_impact() -> void:
	var impact = LASER_IMPACT_SCENE.instantiate()
	impact.global_position = global_position
	get_tree().current_scene.add_child(impact)

func _on_screen_exited() -> void:
	queue_free()
