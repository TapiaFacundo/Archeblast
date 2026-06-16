class_name BasicEnemy
extends CharacterBody2D

const XP_GEM_SCENE = preload("res://scenes/XpGem.tscn")
const DEATH_PARTICLES_SCENE = preload("res://scenes/effects/DeathParticles.tscn")
const HIT_PARTICLES_SCENE = preload("res://scenes/effects/HitParticles.tscn")
const STUN_EFFECT_SCENE = preload("res://scenes/effects/StunEffect.tscn")
var stun_effect_instance: Node = null

@onready var sprite = $Sprite2D
@onready var animation_player = $AnimationPlayer
@onready var damage_area = $DamageArea

@export var enemy_data: EnemyData

var max_health: float
var current_health: float
var speed: float
var player: Node2D
var is_dying: bool = false
var knockback_velocity: Vector2 = Vector2.ZERO
var is_stunned: bool = false
var stun_movement: Vector2 = Vector2.ZERO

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
	var damage_shape = damage_area.get_node("CollisionShape2D")
	var capsule = CapsuleShape2D.new()
	capsule.radius = data.damage_radius
	capsule.height = data.damage_height
	damage_shape.shape = capsule

func _physics_process(delta: float) -> void:
	if player == null:
		return
	
	if knockback_velocity != Vector2.ZERO:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, 0.2)
		if knockback_velocity.length() < 5.0:
			knockback_velocity = Vector2.ZERO
		move_and_slide()
		return
	
	if is_stunned:
		velocity = stun_movement
		move_and_slide()
		return
	
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	sprite.flip_h = direction.x < 0
	move_and_slide()

func take_damage(amount: float) -> void:
	if is_dying:
		return
	current_health -= amount
	flash_damage()
	ParticleManager.spawn(HIT_PARTICLES_SCENE, global_position)
	if current_health <= 0:
		die()

func die() -> void:
	is_dying = true
	remove_from_group("enemies")
	$CollisionShape2D.set_deferred("disabled", true)
	spawn_xp_gem()
	ParticleManager.spawn(DEATH_PARTICLES_SCENE, global_position)
	call_deferred("queue_free")

func spawn_xp_gem() -> void:
	if enemy_data.xp_gem_data == null:
		return
	GemManager.spawn_gem(enemy_data.xp_gem_data, global_position)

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

func apply_stun(duration: float) -> void:
	if is_stunned:
		return
	is_stunned = true
	stun_movement = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * (speed * 0.15)
	
	stun_effect_instance = STUN_EFFECT_SCENE.instantiate()
	add_child(stun_effect_instance)
	
	await get_tree().create_timer(duration).timeout
	
	is_stunned = false
	stun_movement = Vector2.ZERO
	if is_instance_valid(stun_effect_instance):
		stun_effect_instance.queue_free()
		stun_effect_instance = null
