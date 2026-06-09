class_name Cannon
extends Node2D

const CANNON_BALL_SCENE = preload("res://scenes/weapons/CannonBall.tscn")

@onready var sprite = $Sprite2D
@onready var timer = $Timer
@onready var muzzle_point = $MuzzlePoint
@onready var muzzle_particles = $MuzzlePoint/MuzzleParticles

const SHOOT_SOUND = preload("res://assets/audio/sfx/Cañon.mp3")

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 50.0
var knockback_force: float = 460.0
var ball_size: float = 1.7

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.timeout.connect(_on_timer_timeout)
	sprite.visible = false

func get_random_enemy() -> Node2D:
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
	
	if visible_enemies.is_empty():
		return null
	return visible_enemies[randi() % visible_enemies.size()]

func _on_timer_timeout() -> void:
	var target = get_random_enemy()
	if target == null:
		return
	
	look_at(target.global_position)
	sprite.visible = true
	
	var direction = (target.global_position - global_position).normalized()
	fire(direction)
	AudioManager.play_sfx(SHOOT_SOUND, -12.0)
	muzzle_particles.emitting = true
	player.camera_shake(8.0, 0.2)
	
	await get_tree().create_timer(0.4).timeout
	sprite.visible = false

func fire(direction: Vector2) -> void:
	var ball = CANNON_BALL_SCENE.instantiate()
	ball.setup(direction, damage, knockback_force, ball_size)
	get_tree().current_scene.add_child(ball)
	ball.global_position = muzzle_point.global_position

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			timer.wait_time = max(timer.wait_time - 0.1, 0.3)
		3:
			damage += 50
		4:
			ball_size += 0.2
		5:
			pass
		6:
			knockback_force += 800.0
			ball_size += 0.4
		7:
			timer.wait_time = max(timer.wait_time - 0.4, 0.3)
		8:
			damage += 100.0
