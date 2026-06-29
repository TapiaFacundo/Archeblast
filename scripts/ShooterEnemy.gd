class_name ShooterEnemy
extends CharacterBody2D

const ENEMY_PROJECTILE_SCENE = preload("res://scenes/enemies/EnemyProyectile.tscn")
const XP_GEM_SCENE = preload("res://scenes/XpGem.tscn")
const DEATH_PARTICLES_SCENE = preload("res://scenes/effects/DeathParticles.tscn")
const HIT_PARTICLES_SCENE = preload("res://scenes/effects/HitParticles.tscn")
const STUN_EFFECT_SCENE = preload("res://scenes/effects/StunEffect.tscn")
const DAMAGE_NUMBER_SCENE = preload("res://scenes/effects/DamageNumber.tscn")

var stun_effect_instance: Node = null

@onready var sprite = $Sprite2D
@onready var animation_player = $AnimationPlayer
@onready var damage_area = $DamageArea
@onready var shoot_point = $ShootPoint

@export var enemy_data: EnemyData

enum State { APPROACH, SHOOT, RETREAT }

var max_health: float
var current_health: float
var speed: float
var player: Node2D
var is_dying: bool = false
var knockback_velocity: Vector2 = Vector2.ZERO

var current_state: State = State.APPROACH
var shoot_range: float = 190.0
var retreat_range: float = 130.0
var shoot_cooldown: float = 3.0
var shoot_timer: float = 0.0

var is_stunned: bool = false
var stun_movement: Vector2 = Vector2.ZERO
var is_frozen: bool = false

var is_burning: bool = false
var burn_time_left: float = 0.0
var burn_damage: float = 30.0
var burn_tick_timer: float = 0.0

func setup(data: EnemyData, p_player: Node2D,  health_mult: float = 1.0) -> void:
	enemy_data = data
	max_health = data.max_health * health_mult
	current_health = max_health
	speed = data.speed
	sprite.texture = data.texture
	player = p_player
	animation_player.speed_scale = data.animation_speed
	damage_area.area_entered.connect(_on_damage_area_area_entered)
	add_to_group("enemies")
	
	var body_size = Vector2(data.body_width, data.body_height)
	
	var body_shape = $CollisionShape2D
	var body_rect = RectangleShape2D.new()
	body_rect.size = body_size
	body_shape.shape = body_rect
	
	var damage_shape = damage_area.get_node("CollisionShape2D")
	var damage_rect = RectangleShape2D.new()
	damage_rect.size = body_size * 0.9
	damage_shape.shape = damage_rect

func _physics_process(delta: float) -> void:
	if player == null:
		return
	
	if is_burning:
		process_burn(delta)
	
	if is_frozen:
		velocity = Vector2.ZERO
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
		animation_player.stop()
		sprite.rotation_degrees = 0
		move_and_slide()
		return
	
	if shoot_timer < shoot_cooldown:
		shoot_timer += delta
	
	var distance = global_position.distance_to(player.global_position)
	update_state(distance)
	execute_state(delta)
	move_and_slide()

func process_burn(delta: float) -> void:
	burn_time_left -= delta
	burn_tick_timer += delta
	
	var pulse = burn_tick_timer / 1.0
	sprite.modulate = Color.WHITE.lerp(Color(1.5, 0.6, 0.2), pulse)
	
	if burn_tick_timer >= 1.0:
		burn_tick_timer = 0.0
		take_damage(burn_damage)
	
	if burn_time_left <= 0.0:
		is_burning = false
		sprite.modulate = Color.WHITE

func apply_burn(p_damage: float, p_duration: float) -> void:
	burn_damage = p_damage
	burn_time_left = p_duration
	if not is_burning:
		is_burning = true
		burn_tick_timer = 0.0

func update_state(distance: float) -> void:
	match current_state:
		State.APPROACH:
			if distance <= shoot_range:
				current_state = State.SHOOT
		State.SHOOT:
			if distance > shoot_range + 50.0:
				current_state = State.APPROACH
			elif distance < retreat_range:
				current_state = State.RETREAT
		State.RETREAT:
			if distance >= retreat_range + 50.0:
				current_state = State.SHOOT

func execute_state(_delta: float) -> void:
	var direction = (player.global_position - global_position).normalized()
	
	match current_state:
		State.APPROACH:
			velocity = direction * speed
			sprite.flip_h = direction.x < 0
			if not animation_player.is_playing():
				animation_player.play("walk")
		State.RETREAT:
			velocity = -direction * speed
			sprite.flip_h = -direction.x < 0
			if not animation_player.is_playing():
				animation_player.play("walk")
		State.SHOOT:
			velocity = Vector2.ZERO
			sprite.flip_h = direction.x < 0
			animation_player.stop()
			sprite.rotation_degrees = 0
			if shoot_timer >= shoot_cooldown:
				shoot_timer = 0.0
				shoot()

func shoot() -> void:
	var direction = (player.global_position - global_position).normalized()
	var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
	projectile.setup(direction)
	projectile.global_position = shoot_point.global_position
	get_tree().current_scene.add_child(projectile)
	
	show_shoot_sprite()

func show_shoot_sprite() -> void:
	if enemy_data.shoot_texture == null:
		return
	sprite.texture = enemy_data.shoot_texture
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(self) and not is_dying:
		sprite.texture = enemy_data.texture

func take_damage(amount: float) -> void:
	if is_dying:
		return
	current_health -= amount
	flash_damage()
	ParticleManager.spawn(HIT_PARTICLES_SCENE, global_position)
	if SaveManager.get_damage_numbers():
		spawn_damage_number(amount)
	if current_health <= 0:
		die()

func flash_damage() -> void:
	if is_burning:
		return
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.RED, 0.05)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.05)

func die() -> void:
	is_dying = true
	remove_from_group("enemies")
	ParticleManager.spawn(DEATH_PARTICLES_SCENE, global_position)
	spawn_xp_gem()
	if enemy_data.can_drop_health:
		GemManager.try_spawn_health(global_position)
		GameManager.add_kill()
	call_deferred("queue_free")

func spawn_xp_gem() -> void:
	if enemy_data.xp_gem_data == null:
		return
	var gem = XP_GEM_SCENE.instantiate()
	gem.setup(enemy_data.xp_gem_data)
	gem.global_position = global_position
	get_tree().current_scene.call_deferred("add_child", gem)

func apply_knockback(force: Vector2) -> void:
	knockback_velocity = force

func apply_hitstop(duration: float) -> void:
	is_frozen = true
	await get_tree().create_timer(duration).timeout
	is_frozen = false

func apply_stun(duration: float) -> void:
	if is_stunned:
		return
	is_stunned = true
	stun_movement = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * (speed * 0.15)
	set_collision_mask_value(2, false)
	
	stun_effect_instance = STUN_EFFECT_SCENE.instantiate()
	add_child(stun_effect_instance)
	
	await get_tree().create_timer(duration).timeout
	
	is_stunned = false
	stun_movement = Vector2.ZERO
	set_collision_mask_value(2, true)
	if is_instance_valid(stun_effect_instance):
		stun_effect_instance.queue_free()
		stun_effect_instance = null

func _on_damage_area_area_entered(area: Area2D) -> void:
	if area.name == "Hitbox":
		player.get_node("HealthComponent").take_damage(1)

func spawn_damage_number(amount: float) -> void:
	var number = DAMAGE_NUMBER_SCENE.instantiate()
	get_tree().current_scene.add_child(number)
	number.global_position = global_position + Vector2(0, -20)
	number.setup(amount)
