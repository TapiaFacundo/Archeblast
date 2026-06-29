class_name Shuriken
extends Area2D

const HIT_SOUND = preload("res://assets/audio/sfx/shurikenImpacta.ogg")

@onready var sprite = $Sprite2D


var damage: float = 30.0
var speed: float = 400.0
var direction: Vector2 = Vector2.RIGHT
var rotation_speed: float = 15.0

var can_bounce: bool = false
var max_bounces: int = 3
var bounces_done: int = 0
var last_hit_enemy: Node2D = null
var crit_chance: float = 0.15
var hitstop_duration: float = 0.03
var is_frozen: bool = false

func setup(p_direction: Vector2, p_damage: float, p_can_bounce: bool = false, p_max_bounces: int = 3, p_crit_chance: float = 0.15, p_speed: float = 400.0) -> void:
	direction = p_direction
	damage = p_damage
	can_bounce = p_can_bounce
	max_bounces = p_max_bounces
	crit_chance = p_crit_chance
	speed = p_speed

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	if is_frozen:
		return
	global_position += direction * speed * delta
	sprite.rotation += rotation_speed * delta

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return
	if body == last_hit_enemy:
		return
	
	var final_damage = damage
	if randf() < crit_chance:
		final_damage = damage * 2.0
	body.take_damage(final_damage)
	last_hit_enemy = body
	AudioManager.play_sfx(HIT_SOUND, -18.0)
	
	if can_bounce and bounces_done < max_bounces:
		var next_target = get_nearest_enemy_excluding(body)
		if next_target != null:
			bounces_done += 1
			do_hitstop(body)
			direction = (next_target.global_position - global_position).normalized()
		else:
			queue_free()
	else:
		queue_free()

func do_hitstop(enemy: Node2D) -> void:
	is_frozen = true
	if is_instance_valid(enemy) and enemy.has_method("apply_hitstop"):
		enemy.apply_hitstop(hitstop_duration)
	await get_tree().create_timer(hitstop_duration).timeout
	is_frozen = false

func get_nearest_enemy_excluding(excluded: Node2D) -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF
	for enemy in enemies:
		if enemy == excluded:
			continue
		var dist = global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy
	return nearest
