class_name Torch
extends Node2D

const FIRE_ZONE_SCENE = preload("res://scenes/weapons/FireZone.tscn")
const SWING_SOUND = preload("res://assets/audio/sfx/Antorcha.mp3")

@onready var pivot = $Pivot
@onready var sprite = $Pivot/Sprite2D
@onready var hit_area = $Pivot/HitArea
@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 25.0
var torch_size: float = 1.0
var hit_enemies: Array = []
var swing_duration: float = 0.2
var swing_angle: float = 75.0
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0
var fire_count: int = 10
var fire_damage: float = 7.5
var fire_tick_interval: float = 0.3
var fire_lifetime: float = 2.0
var fire_scale: float = 1.5
var burn_enabled: bool = false
var burn_damage: float = 30.0
var burn_duration: float = 5.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	sprite.visible = false
	hit_area.monitoring = false
	pivot.scale = Vector2(torch_size, torch_size)

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	hit_enemies.clear()
	
	var target = get_nearest_enemy()
	if target == null:
		return
	
	var direction = (target.global_position - player.global_position).normalized()
	var base_angle = direction.angle() + deg_to_rad(90.0)
	
	sprite.visible = true
	hit_area.monitoring = true
	var swing = deg_to_rad(swing_angle)
	pivot.rotation = base_angle - swing
	AudioManager.play_sfx(SWING_SOUND, -20.0)
	
	var tween = create_tween()
	tween.tween_property(pivot, "rotation", base_angle + swing, swing_duration)
	
	spawn_fire_during_swing()
	
	await tween.finished
	
	sprite.visible = false
	hit_area.monitoring = false

func get_nearest_enemy() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF
	for enemy in enemies:
		var dist = player.global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy
	return nearest

func spawn_fire_during_swing() -> void:
	for i in fire_count:
		var delay = (swing_duration / fire_count) * i
		_spawn_fire_delayed(delay)

func _spawn_fire_delayed(delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	var fire = FIRE_ZONE_SCENE.instantiate()
	fire.setup(fire_damage * damage_multiplier, fire_tick_interval, fire_lifetime, fire_scale, burn_enabled, burn_damage, burn_duration)
	get_tree().current_scene.add_child(fire)
	var spread = 12.0
	var offset = Vector2(randf_range(-spread, spread), randf_range(-spread, spread))
	fire.global_position = hit_area.global_position + offset

func _on_hit_area_body_entered(body: Node2D) -> void:
	if body in hit_enemies:
		return
	if body.has_method("take_damage"):
		hit_enemies.append(body)
		body.take_damage(damage * damage_multiplier)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			base_wait_time = max(base_wait_time - 0.1, 0.4)
			update_timer()
		3:
			damage += 20
			fire_damage += 5
		4:
			swing_angle = 90.0
			fire_count += 5
		5:
			burn_enabled = true
		6:
			fire_lifetime += 1.0
			fire_count += 5
		7:
			base_wait_time = max(base_wait_time - 0.3, 0.4)
			update_timer()
			fire_tick_interval -= 0.1
			fire_scale += 0.5
		8:
			damage += 40
			fire_damage += 20
			fire_lifetime += 2.0
