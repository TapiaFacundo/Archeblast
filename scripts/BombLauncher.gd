class_name BombLauncher
extends Node2D

const BOMB_SCENE = preload("res://scenes/weapons/Bomb.tscn")

@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 60.0
var explosion_radius: float = 80.0
var throw_range: float = 250.0
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0
var leaves_fire: bool = false
var fire_count: int = 10
var fire_scale: float = 1.5
var fire_lifetime: float = 3.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	var target = get_random_enemy_in_range()
	if target == null:
		return
	launch_bomb(target.global_position)

func get_random_enemy_in_range() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var enemies_in_range = []
	
	for enemy in enemies:
		var dist = player.global_position.distance_to(enemy.global_position)
		if dist <= throw_range:
			enemies_in_range.append(enemy)
	
	if enemies_in_range.is_empty():
		return null
	return enemies_in_range[randi() % enemies_in_range.size()]

func launch_bomb(target_position: Vector2) -> void:
	var bomb = BOMB_SCENE.instantiate()
	get_tree().current_scene.add_child(bomb)
	bomb.setup(player.global_position, target_position, damage * damage_multiplier, explosion_radius, player, leaves_fire)
	bomb.fire_count = fire_count
	bomb.fire_scale = fire_scale
	bomb.fire_lifetime = fire_lifetime

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			base_wait_time = max(base_wait_time - 0.2, 0.8)
			update_timer()
		3:
			damage += 40
		4:
			explosion_radius += 30
		5:
			leaves_fire = true
		6:
			damage += 75
			explosion_radius += 40
			fire_count += 5
		7:
			base_wait_time = max(base_wait_time - 0.4, 0.8)
			update_timer()
			fire_scale += 0.5
			fire_count += 5
		8:
			damage += 125
			explosion_radius += 50
			fire_lifetime += 2.0
