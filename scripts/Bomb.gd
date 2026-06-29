class_name Bomb
extends Node2D

const EXPLOSION_SCENE = preload("res://scenes/weapons/Explosion.tscn")
const FIRE_ZONE_SCENE = preload("res://scenes/weapons/FireZone.tscn")

@onready var animated_sprite = $AnimatedSprite2D

var damage: float = 60.0
var explosion_radius: float = 80.0
var flight_time: float = 0.4
var arc_height: float = 100.0

var start_position: Vector2
var target_position: Vector2
var player: Node2D = null

var leaves_fire: bool = false
var fire_count: int = 6
var fire_damage: float = 8.0
var fire_tick_interval: float = 0.5
var fire_lifetime: float = 3.0
var fire_radius: float = 60.0
var fire_scale: float = 2.0

func setup(p_start: Vector2, p_target: Vector2, p_damage: float, p_radius: float, p_player: Node2D, p_leaves_fire: bool = false) -> void:
	start_position = p_start
	target_position = p_target
	damage = p_damage
	explosion_radius = p_radius
	player = p_player
	leaves_fire = p_leaves_fire

func _ready() -> void:
	global_position = start_position
	animated_sprite.frame = 0
	animated_sprite.pause()
	fly_to_target()

func fly_to_target() -> void:
	var tween = create_tween()
	tween.tween_method(update_arc_position, 0.0, 1.0, flight_time)
	await tween.finished
	start_fuse()

func update_arc_position(t: float) -> void:
	var horizontal = start_position.lerp(target_position, t)
	var height_offset = -arc_height * sin(t * PI)
	global_position = horizontal + Vector2(0, height_offset)

func start_fuse() -> void:
	global_position = target_position
	animated_sprite.play("fuse")
	await animated_sprite.animation_finished
	explode()

func explode() -> void:
	var explosion = EXPLOSION_SCENE.instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position
	explosion.scale = Vector2.ONE * 0.70 * (explosion_radius / 80.0)
	
	if player != null and player.has_method("camera_shake"):
		player.camera_shake(8.0, 0.2)
	
	damage_enemies_in_radius()
	
	if leaves_fire:
		spawn_fire()
	
	queue_free()

func spawn_fire() -> void:
	for i in fire_count:
		var fire = FIRE_ZONE_SCENE.instantiate()
		fire.setup(fire_damage, fire_tick_interval, fire_lifetime, fire_scale)
		get_tree().current_scene.add_child(fire)
		var offset = Vector2(randf_range(-fire_radius, fire_radius), randf_range(-fire_radius, fire_radius))
		fire.global_position = global_position + offset

func damage_enemies_in_radius() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			var dist = global_position.distance_to(enemy.global_position)
			if dist <= explosion_radius:
				enemy.take_damage(damage)
