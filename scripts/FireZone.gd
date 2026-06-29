class_name FireZone
extends Area2D

var damage: float = 10.0
var tick_interval: float = 0.5
var lifetime: float = 3.0
var burn_enabled: bool = false
var burn_damage: float = 30.0
var burn_duration: float = 5.0
var enemies_inside: Array = []
var tick_timer: float = 0.0

func _ready() -> void:
	$AnimatedSprite2D.play("burn")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _process(delta: float) -> void:
	tick_timer += delta
	if tick_timer >= tick_interval:
		tick_timer = 0.0
		damage_enemies()

func damage_enemies() -> void:
	for enemy in enemies_inside:
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			enemy.take_damage(damage)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		enemies_inside.append(body)
		if burn_enabled and body.has_method("apply_burn"):
			body.apply_burn(burn_damage, burn_duration)

func _on_body_exited(body: Node2D) -> void:
	enemies_inside.erase(body)

func setup(p_damage: float, p_tick_interval: float, p_lifetime: float, p_scale: float = 1.0, p_burn_enabled: bool = false, p_burn_damage: float = 30.0, p_burn_duration: float = 5.0) -> void:
	damage = p_damage
	tick_interval = p_tick_interval
	lifetime = p_lifetime
	scale = Vector2(p_scale, p_scale)
	burn_enabled = p_burn_enabled
	burn_damage = p_burn_damage
	burn_duration = p_burn_duration
