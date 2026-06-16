class_name Katana
extends Node2D

const SLASH_EFFECT_SCENE = preload("res://scenes/weapons/SlashEffect.tscn")
const SLASH_SOUND = preload("res://assets/audio/sfx/Katana.mp3")

@onready var animated_sprite = $AnimatedSprite2D
@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 25.0
var attack_radius: float = 200.0
var max_targets: int = 3
var slashes_per_enemy: int = 4
var instakill_chance: float = 0.0
var ready_to_attack: bool = false

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.timeout.connect(_on_timer_timeout)
	animated_sprite.visible = false

func _process(delta: float) -> void:
	if ready_to_attack:
		var targets = get_targets_in_radius()
		if not targets.is_empty():
			ready_to_attack = false
			attack(targets)

func _on_timer_timeout() -> void:
	ready_to_attack = true

func attack(targets: Array) -> void:
	play_draw_animation()
	AudioManager.play_sfx(SLASH_SOUND, -10.0)
	timer.start()
	for enemy in targets:
		attack_enemy(enemy)

func get_targets_in_radius() -> Array:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var in_radius = []
	
	for enemy in enemies:
		var dist = player.global_position.distance_to(enemy.global_position)
		if dist <= attack_radius:
			in_radius.append(enemy)
	
	in_radius.sort_custom(func(a, b):
		var dist_a = player.global_position.distance_to(a.global_position)
		var dist_b = player.global_position.distance_to(b.global_position)
		return dist_a < dist_b
	)
	
	return in_radius.slice(0, max_targets)

func attack_enemy(enemy: Node2D) -> void:
	var enemy_position = enemy.global_position
	
	for i in slashes_per_enemy:
		var is_instakill = randf() < instakill_chance
		spawn_slash(enemy_position, is_instakill)
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			if is_instakill and enemy.has_method("die") and not enemy.is_dying:
				enemy.die()
			else:
				enemy.take_damage(damage)
		await get_tree().create_timer(0.08).timeout

func spawn_slash(pos: Vector2, is_instakill: bool = false) -> void:
	var slash = SLASH_EFFECT_SCENE.instantiate()
	slash.global_position = pos
	slash.is_instakill = is_instakill
	get_tree().current_scene.add_child(slash)

func play_draw_animation() -> void:
	if player.last_direction.x < 0:
		animated_sprite.scale.x = -abs(animated_sprite.scale.x)
		animated_sprite.rotation_degrees = 40
	else:
		animated_sprite.scale.x = abs(animated_sprite.scale.x)
		animated_sprite.rotation_degrees = -40
	animated_sprite.visible = true
	animated_sprite.play("draw")
	await animated_sprite.animation_finished
	animated_sprite.visible = false

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			timer.wait_time = max(timer.wait_time - 0.5, 1.0)
		3:
			max_targets += 3
		4:
			damage += 20
		5:
			instakill_chance = 0.01
			max_targets += 4
		6:
			slashes_per_enemy += 2
			attack_radius += 50
		7:
			timer.wait_time = max(timer.wait_time - 1, 1.0)
			instakill_chance = 0.02
			damage += 50
		8:
			max_targets += 5
			slashes_per_enemy += 1
			instakill_chance = 0.03
