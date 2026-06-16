class_name Laser
extends Node2D

const LASER_PROJECTILE_SCENE = preload("res://scenes/weapons/LaserProjectile.tscn")

@onready var sprite = $Sprite2D
@onready var timer = $Timer
@onready var muzzle_point = $MuzzlePoint
@onready var charge_effect = $MuzzlePoint/ChargeEffect

const SHOOT_SOUND = preload("res://assets/audio/sfx/Laser.mp3")

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 45.0
var is_charging: bool = false
var fragment_count: int = 0
var fragment_damage_percent: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.timeout.connect(_on_timer_timeout)
	sprite.visible = false

func _process(delta: float) -> void:
	if is_charging:
		return
	var target = get_nearest_enemy()
	if target != null:
		look_at(target.global_position)

func get_nearest_enemy() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF
	for enemy in enemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy
	return nearest

func _on_timer_timeout() -> void:
	var target = get_nearest_enemy()
	if target == null:
		return
	
	is_charging = true
	look_at(target.global_position)
	sprite.visible = true
	
	var direction = (target.global_position - global_position).normalized()
	
	var tween = create_tween()
	tween.tween_method(charge_effect.set_radius, 0.0, 20.0, 0.15)
	await tween.finished
	
	charge_effect.set_radius(0.0)
	fire(direction)
	AudioManager.play_sfx(SHOOT_SOUND, -20.0)
	await get_tree().create_timer(0.1).timeout
	sprite.visible = false
	is_charging = false

func fire(direction: Vector2) -> void:
	var projectile = LASER_PROJECTILE_SCENE.instantiate()
	var frag_dmg = damage * fragment_damage_percent
	projectile.setup(direction, damage, fragment_count, frag_dmg)
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = muzzle_point.global_position

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 30.0
		3:
			timer.wait_time = max(timer.wait_time - 0.1, 0.2)
		4:
			damage += 25.0
		5:
			fragment_count = 3
			fragment_damage_percent = 0.25
		6:
			damage += 50.0
		7:
			timer.wait_time = max(timer.wait_time - 0.15, 0.2)
		8:
			damage += 100.0
			fragment_count = 7
			fragment_damage_percent = 0.75
