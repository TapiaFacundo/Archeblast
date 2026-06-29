class_name Scroll
extends Node2D

const MAGIC_RAY_SCENE = preload("res://scenes/weapons/MagicRay.tscn")
const SHOOT_SOUND = preload("res://assets/audio/sfx/Pergamino.ogg")

@onready var shoot_cooldown = $ShootCooldown
@onready var ray_duration = $RayDuration

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null

var damage: float = 5.0
var ray_count: int = 1
var ray_lifetime: float = 1.5
var cooldown_time: float = 3.0

var damage_multiplier: float = 1.0
var attack_speed: float = 1.0

var is_evolved: bool = false
var active_rays: Array = []

func setup(p_player: Node2D) -> void:
	player = p_player
	shoot_cooldown.one_shot = true
	ray_duration.one_shot = true
	shoot_cooldown.timeout.connect(_on_shoot_cooldown_timeout)
	ray_duration.timeout.connect(_on_ray_duration_timeout)
	shoot_cooldown.wait_time = cooldown_time
	shoot_cooldown.start()

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed

func _on_shoot_cooldown_timeout() -> void:
	AudioManager.play_sfx(SHOOT_SOUND, 0.0)
	fire_rays()
	ray_duration.wait_time = ray_lifetime
	ray_duration.start()

func _on_ray_duration_timeout() -> void:
	clear_rays()
	shoot_cooldown.wait_time = cooldown_time
	shoot_cooldown.start()

func fire_rays() -> void:
	if is_evolved:
		fire_rays_evolved()
	else:
		fire_rays_normal()

func fire_rays_normal() -> void:
	var targets = get_random_enemies(ray_count)
	for target in targets:
		var direction = (target.global_position - player.global_position).normalized()
		spawn_ray(direction)

func fire_rays_evolved() -> void:
	# Reparte los rayos uniformemente en el círculo
	for i in ray_count:
		var angle = (TAU / ray_count) * i
		var direction = Vector2.RIGHT.rotated(angle)
		spawn_ray(direction)

func spawn_ray(direction: Vector2) -> void:
	var ray = MAGIC_RAY_SCENE.instantiate()
	add_child(ray)
	ray.global_position = player.global_position
	ray.setup(direction, damage, damage_multiplier)
	ray.is_evolved = is_evolved
	active_rays.append(ray)

func clear_rays() -> void:
	for ray in active_rays:
		if is_instance_valid(ray):
			ray.queue_free()
	active_rays.clear()

func get_random_enemies(count: int) -> Array:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var visible_enemies = []
	
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var half_w = visible_size.x / 2.0
	var half_h = visible_size.y / 2.0
	
	for enemy in enemies:
		var ex = enemy.global_position.x
		var ey = enemy.global_position.y
		if ex >= cam_center.x - half_w and ex <= cam_center.x + half_w and ey >= cam_center.y - half_h and ey <= cam_center.y + half_h:
			visible_enemies.append(enemy)
	
	visible_enemies.shuffle()
	
	var selected = []
	for i in min(count, visible_enemies.size()):
		selected.append(visible_enemies[i])
	return selected

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 5
		3:
			cooldown_time = max(cooldown_time - 0.5, 1.0)
		4:
			ray_count += 1
		5:
			is_evolved = true
		6:
			damage += 15
			ray_lifetime += 0.5
		7:
			ray_count += 1
			cooldown_time = max(cooldown_time - 0.5, 1.0)
		8:
			damage += 25
			ray_count += 1
			ray_lifetime += 1.0
