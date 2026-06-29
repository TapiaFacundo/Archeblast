class_name ShurikenLauncher
extends Node2D

const SHURIKEN_SCENE = preload("res://scenes/weapons/Shuriken.tscn")
const SHOOT_SOUND = preload("res://assets/audio/sfx/shuriken.ogg")

@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 30.0
var can_bounce: bool = false
var max_bounces: int = 2
var crit_chance: float = 0.0
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0
var shuriken_speed: float = 400.0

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
	var target = get_nearest_enemy()
	if target == null:
		return
	AudioManager.play_sfx(SHOOT_SOUND, -15.0)
	launch_shuriken(target)

func get_nearest_enemy() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF
	for enemy in enemies:
		var dist = player.global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy
	return nearest

func launch_shuriken(target: Node2D) -> void:
	var shuriken = SHURIKEN_SCENE.instantiate()
	get_tree().current_scene.add_child(shuriken)
	shuriken.global_position = player.global_position
	var direction = (target.global_position - player.global_position).normalized()
	shuriken.setup(direction, damage * damage_multiplier, can_bounce, max_bounces, crit_chance, shuriken_speed)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			base_wait_time = max(base_wait_time - 0.2, 0.3)
			update_timer()
		3:
			damage += 30
			crit_chance = 0.15
		4:
			base_wait_time = max(base_wait_time - 0.3, 0.3)
			update_timer()
		5:
			can_bounce = true
		6:
			damage += 40
			base_wait_time = max(base_wait_time - 0.4, 0.3)
			update_timer()
			crit_chance = 0.30
		7:
			max_bounces += 2
			shuriken_speed += 100
		8:
			damage += 50
			max_bounces += 2
			crit_chance = 0.60
