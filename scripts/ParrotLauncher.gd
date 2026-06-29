class_name ParrotLauncher
extends Node2D

const PARROT_SCENE = preload("res://scenes/weapons/Parrot.tscn")

@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null

var damage: float = 40.0
var parrot_speed: float = 300.0
var parrot_lifetime: float = 7.0

var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0

var is_evolved: bool = false
var feather_interval: float = 2.5
var feather_count: int = 2
var feather_damage_ratio: float = 0.3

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
	launch_parrot()

func launch_parrot() -> void:
	var diagonals = [
		Vector2(1, 1).normalized(),
		Vector2(1, -1).normalized(),
		Vector2(-1, 1).normalized(),
		Vector2(-1, -1).normalized()
	]
	var dir = diagonals[randi() % diagonals.size()]
	
	var parrot = PARROT_SCENE.instantiate()
	get_tree().current_scene.add_child(parrot)
	parrot.global_position = player.global_position
	parrot.setup(dir, damage, damage_multiplier, parrot_speed, parrot_lifetime, player, is_evolved, feather_interval, feather_count, feather_damage_ratio)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 20
		3:
			parrot_speed += 40.0
			base_wait_time = max(base_wait_time - 0.5, 1.5)
			update_timer()
		4:
			parrot_lifetime += 2.0
		5:
			is_evolved = true
		6:
			damage += 30
			base_wait_time = max(base_wait_time - 0.5, 1.5)
			update_timer()
			feather_interval = 2.0
			feather_damage_ratio = 0.4
		7:
			parrot_speed += 50.0
			parrot_lifetime += 2.0
			feather_interval = 1.5
		8:
			damage += 35
			base_wait_time = max(base_wait_time - 0.5, 1.5)
			update_timer()
			feather_count = 4
			feather_damage_ratio = 0.6
