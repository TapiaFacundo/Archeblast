class_name BasicEnemy
extends CharacterBody2D

const XP_GEM_SCENE = preload("res://scenes/XpGem.tscn")

@onready var sprite = $Sprite2D
@onready var animation_player = $AnimationPlayer
@onready var damage_area = $DamageArea
@onready var death_particles = $DeathParticles

@export var enemy_data: EnemyData

var max_health: float
var current_health: float
var speed: float
var player: Node2D
var is_dying: bool = false

func setup(data: EnemyData, p_player: Node2D, health_mult: float = 1.0) -> void:
	enemy_data = data
	max_health = data.max_health * health_mult
	current_health = max_health
	speed = data.speed
	sprite.texture = data.texture
	player = p_player
	animation_player.play("walk")
	animation_player.speed_scale = data.animation_speed
	damage_area.area_entered.connect(_on_damage_area_area_entered)
	add_to_group("enemies")

var knockback_velocity: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if player == null:
		return
	
	if knockback_velocity != Vector2.ZERO:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, 0.2)
		if knockback_velocity.length() < 5.0:
			knockback_velocity = Vector2.ZERO
	else:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		sprite.flip_h = direction.x < 0
	
	move_and_slide()

func take_damage(amount: float) -> void:
	if is_dying:
		return
	current_health -= amount
	flash_damage()
	if current_health <= 0:
		die()

func die() -> void:
	is_dying = true
	remove_from_group("enemies")
	spawn_xp_gem()
	death_particles.emitting = true
	sprite.visible = false
	animation_player.stop()
	await get_tree().create_timer(0.3).timeout
	queue_free()

func spawn_xp_gem() -> void:
	if enemy_data.xp_gem_data == null:
		return
	var gem = XP_GEM_SCENE.instantiate()
	get_tree().current_scene.call_deferred("add_child", gem)
	gem.global_position = global_position
	gem.setup(enemy_data.xp_gem_data)

func _on_damage_area_area_entered(area: Area2D) -> void:
	if area.name == "Hitbox":
		player.get_node("HealthComponent").take_damage(1)
		apply_nearby_knockback()

func apply_knockback(force: Vector2) -> void:
	knockback_velocity = force * (1.0 - enemy_data.knockback_resistance)

func apply_nearby_knockback() -> void:
	var knockback_radius = 100.0
	var knockback_force = 800.0
	
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		if distance < knockback_radius:
			var direction = (enemy.global_position - player.global_position).normalized()
			enemy.apply_knockback(direction * knockback_force)

func flash_damage() -> void:
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.RED, 0.05)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.05)
