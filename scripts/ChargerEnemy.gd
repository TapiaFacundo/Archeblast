class_name ChargerEnemy
extends CharacterBody2D

const XP_GEM_SCENE = preload("res://scenes/XpGem.tscn")
const DEATH_PARTICLES_SCENE = preload("res://scenes/effects/DeathParticles.tscn")
const HIT_PARTICLES_SCENE = preload("res://scenes/effects/HitParticles.tscn")
const STUN_EFFECT_SCENE = preload("res://scenes/effects/StunEffect.tscn")
const DAMAGE_NUMBER_SCENE = preload("res://scenes/effects/DamageNumber.tscn")

var stun_effect_instance: Node = null

@onready var sprite = $Sprite2D
@onready var animation_player = $AnimationPlayer
@onready var damage_area = $DamageArea

@export var enemy_data: EnemyData

enum State { CHASE, PREPARE, CHARGE, RECOVER }

var max_health: float
var current_health: float
var speed: float
var player: Node2D
var is_dying: bool = false
var knockback_velocity: Vector2 = Vector2.ZERO

var current_state: State = State.CHASE
var charge_trigger_distance: float = 250.0
var prepare_time: float = 1.0
var charge_speed: float = 400.0
var charge_duration: float = 0.7
var recover_time: float = 1.0
var charge_direction: Vector2 = Vector2.ZERO
var state_timer: float = 0.0

var is_stunned: bool = false
var stun_movement: Vector2 = Vector2.ZERO
var prepare_tween: Tween = null
var tint_tween: Tween = null
var is_frozen: bool = false

var is_burning: bool = false
var burn_time_left: float = 0.0
var burn_damage: float = 30.0
var burn_tick_timer: float = 0.0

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
	
	var body_size = Vector2(data.body_width, data.body_height)
	
	var body_shape = $CollisionShape2D
	var body_rect = RectangleShape2D.new()
	body_rect.size = body_size
	body_shape.shape = body_rect
	
	var damage_shape = damage_area.get_node("CollisionShape2D")
	var damage_rect = RectangleShape2D.new()
	damage_rect.size = body_size * 0.75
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
		move_and_slide()
		return
	
	match current_state:
		State.CHASE:
			state_chase()
		State.PREPARE:
			state_prepare(delta)
		State.CHARGE:
			state_charge(delta)
		State.RECOVER:
			state_recover(delta)
	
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

func state_chase() -> void:
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	sprite.flip_h = direction.x < 0
	if not animation_player.is_playing():
		animation_player.play("walk")
	
	var distance = global_position.distance_to(player.global_position)
	if distance <= charge_trigger_distance:
		start_prepare()

func start_prepare() -> void:
	current_state = State.PREPARE
	state_timer = 0.0
	velocity = Vector2.ZERO
	animation_player.stop()
	sprite.rotation_degrees = 0
	start_prepare_feedback()

func state_prepare(delta: float) -> void:
	velocity = Vector2.ZERO
	state_timer += delta
	if state_timer >= prepare_time:
		start_charge()

func start_charge() -> void:
	current_state = State.CHARGE
	state_timer = 0.0
	charge_direction = (player.global_position - global_position).normalized()
	sprite.flip_h = charge_direction.x < 0
	if enemy_data.shoot_texture != null:
		sprite.texture = enemy_data.shoot_texture
	set_collision_mask_value(2, false)

func state_charge(delta: float) -> void:
	velocity = charge_direction * charge_speed
	state_timer += delta
	if state_timer >= charge_duration:
		start_recover()

func start_recover() -> void:
	current_state = State.RECOVER
	state_timer = 0.0
	sprite.texture = enemy_data.texture
	set_collision_mask_value(2, true)

func state_recover(delta: float) -> void:
	velocity = Vector2.ZERO
	state_timer += delta
	if state_timer >= recover_time:
		current_state = State.CHASE

func start_prepare_feedback() -> void:
	prepare_tween = create_tween()
	prepare_tween.set_loops(int(prepare_time / 0.1))
	prepare_tween.tween_property(sprite, "position", Vector2(3, 0), 0.05)
	prepare_tween.tween_property(sprite, "position", Vector2(-3, 0), 0.05)
	
	if is_burning:
		return
	
	tint_tween = create_tween()
	tint_tween.set_loops(int(prepare_time / 0.2))
	tint_tween.tween_property(sprite, "modulate", Color(1.5, 1.5, 0.5), 0.1)
	tint_tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)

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
	knockback_velocity = force * (1.0 - enemy_data.knockback_resistance)

func apply_hitstop(duration: float) -> void:
	is_frozen = true
	await get_tree().create_timer(duration).timeout
	is_frozen = false

func apply_stun(duration: float) -> void:
	if is_stunned:
		return
	is_stunned = true
	stun_movement = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * (speed * 0.15)
	
	if prepare_tween != null and prepare_tween.is_valid():
		prepare_tween.kill()
	if tint_tween != null and tint_tween.is_valid():
		tint_tween.kill()
	sprite.position = Vector2.ZERO
	if not is_burning:
		sprite.modulate = Color.WHITE
	sprite.texture = enemy_data.texture
	set_collision_mask_value(2, false)
	
	current_state = State.CHASE
	state_timer = 0.0
	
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
