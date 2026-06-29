class_name Cannon
extends Node2D

const CANNON_BALL_SCENE = preload("res://scenes/weapons/CannonBall.tscn")

@onready var timer = $Timer
@onready var cannon_pivot = $CannonPivot
@onready var cannons = [
	$CannonPivot/Cannon0,
	$CannonPivot/Cannon1,
	$CannonPivot/Cannon2,
	$CannonPivot/Cannon3
]

const SHOOT_SOUND = preload("res://assets/audio/sfx/Cañon.mp3")

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 75.0
var knockback_force: float = 460.0
var ball_size: float = 1.7
var ready_to_attack: bool = false
var active_cannons: int = 1
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	update_cannon_visibility()

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _process(_delta: float) -> void:
	if ready_to_attack:
		var target = get_random_enemy()
		if target != null:
			ready_to_attack = false
			attack(target)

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
	ready_to_attack = true

func attack(target: Node2D) -> void:
	cannon_pivot.look_at(target.global_position)
	
	for i in active_cannons:
		var cannon = cannons[i]
		fire_from_cannon(cannon)
	
	AudioManager.play_sfx(SHOOT_SOUND, -12.0)
	player.camera_shake(8.0, 0.2)
	
	timer.start()
	
	show_cannons(true)
	await get_tree().create_timer(0.4).timeout
	show_cannons(false)

func fire_from_cannon(cannon: Node2D) -> void:
	var muzzle = cannon.get_node("MuzzlePoint")
	var muzzle_particles = muzzle.get_node("MuzzleParticles")
	var direction = (muzzle.global_position - cannon.global_position).normalized()
	
	var ball = CANNON_BALL_SCENE.instantiate()
	ball.setup(direction, damage * damage_multiplier, knockback_force, ball_size)
	get_tree().current_scene.add_child(ball)
	ball.global_position = muzzle.global_position
	muzzle_particles.emitting = true

func show_cannons(value: bool) -> void:
	for i in active_cannons:
		cannons[i].get_node("Sprite2D").visible = value

func update_cannon_visibility() -> void:
	for i in cannons.size():
		cannons[i].visible = i < active_cannons

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			base_wait_time = max(base_wait_time - 0.2, 1.0)
			update_timer()
		3:
			damage += 75
		4:
			ball_size += 0.2
		5:
			active_cannons = 2
			update_cannon_visibility()
		6:
			knockback_force += 800.0
			ball_size += 0.4
		7:
			base_wait_time = max(base_wait_time - 0.4, 1.0)
			update_timer()
		8:
			damage += 100.0
			active_cannons = 4
			update_cannon_visibility()
			ball_size += 0.4
