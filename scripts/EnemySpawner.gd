class_name EnemySpawner
extends Node2D

@export var enemy_scene: PackedScene
@export var enemy_data: EnemyData
@export var spawn_interval: float = 2.0

var player: Node2D
var timer: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player

func _process(delta: float) -> void:
	if player == null:
		return
	
	timer += delta
	if timer >= spawn_interval:
		timer = 0.0
		spawn_enemy()

func spawn_enemy() -> void:
	var enemy = enemy_scene.instantiate()
	enemy.global_position = get_spawn_position()
	get_parent().get_node("Enemies").add_child(enemy)
	enemy.setup(enemy_data, player)

func get_spawn_position() -> Vector2:
	var screen_size = get_viewport().get_visible_rect().size
	var margin = 100.0
	
	var side = randi() % 4
	match side:
		0: return Vector2(randf_range(0, screen_size.x), -margin)
		1: return Vector2(randf_range(0, screen_size.x), screen_size.y + margin)
		2: return Vector2(-margin, randf_range(0, screen_size.y))
		3: return Vector2(screen_size.x + margin, randf_range(0, screen_size.y))
	
	return Vector2.ZERO
