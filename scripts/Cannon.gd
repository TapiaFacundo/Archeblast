class_name Cannon
extends Node2D

@onready var sprite = $Sprite2D
@onready var timer = $Timer
@onready var muzzle_point = $MuzzlePoint

var player: Node2D
var damage: float = 20.0

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.timeout.connect(_on_timer_timeout)

func _process(delta: float) -> void:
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
	
	look_at(target.global_position)
	sprite.visible = true
	
	var direction = (target.global_position - global_position).normalized()
	fire(direction)
	
	await get_tree().create_timer(0.6).timeout
	sprite.visible = false

func fire(direction: Vector2) -> void:
	var CANNON_BALL = preload("res://scenes/weapons/CannonBall.tscn")
	var ball = CANNON_BALL.instantiate()
	ball.setup(direction, damage)
	get_tree().current_scene.add_child(ball)
	ball.global_position = muzzle_point.global_position
	player.camera_shake(8.0, 0.2)
