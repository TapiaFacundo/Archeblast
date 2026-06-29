class_name Spear
extends Node2D

@onready var pivot = $Pivot
@onready var sprite = $Pivot/Sprite2D
@onready var hit_area = $Pivot/HitArea
@onready var timer = $Timer

const SWING_SOUND = preload("res://assets/audio/sfx/Garrote.mp3")
const SPRITE_ANTICIPATION = preload("res://assets/sprites/weapons/LanzaAnticipo.png")
const SPRITE_THRUST = preload("res://assets/sprites/weapons/Lanza.png")

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 50.0
var thrust_distance: float = 220.0
var thrust_duration: float = 0.25
var thrust_range: float = 250.0
var spear_size: float = 1.0
var hit_enemies: Array = []
var ready_to_attack: bool = false
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0
var is_evolved: bool = false
var thrust_angles: Array = [0.0]
var rest_position: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	sprite.visible = false
	hit_area.monitoring = false
	pivot.scale = Vector2(spear_size, spear_size)
	rest_position = sprite.position.x

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	ready_to_attack = true

func _process(_delta: float) -> void:
	if ready_to_attack:
		var target = get_random_enemy_in_range()
		if target != null:
			ready_to_attack = false
			attack(target)

func get_random_enemy_in_range() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var enemies_in_range = []
	for enemy in enemies:
		var dist = player.global_position.distance_to(enemy.global_position)
		if dist <= thrust_range:
			enemies_in_range.append(enemy)
	if enemies_in_range.is_empty():
		return null
	return enemies_in_range[randi() % enemies_in_range.size()]

func attack(target: Node2D) -> void:
	timer.start()
	
	var base_direction = await anticipate(target)
	
	for angle in thrust_angles:
		await do_thrust(base_direction.rotated(deg_to_rad(angle)))

func anticipate(target: Node2D) -> Vector2:
	sprite.position.x = rest_position
	hit_area.position.x = rest_position
	sprite.texture = SPRITE_ANTICIPATION
	sprite.visible = true
	
	var anticipation_time = 0.5
	var elapsed = 0.0
	var last_direction = (target.global_position - player.global_position).normalized()
	while elapsed < anticipation_time:
		if is_instance_valid(target):
			last_direction = (target.global_position - player.global_position).normalized()
			pivot.rotation = last_direction.angle()
		elapsed += get_process_delta_time()
		await get_tree().process_frame
	
	return last_direction

func do_thrust(direction: Vector2) -> void:
	hit_enemies.clear()
	pivot.rotation = direction.angle()
	
	sprite.position.x = rest_position
	hit_area.position.x = rest_position
	sprite.texture = SPRITE_THRUST
	sprite.visible = true
	hit_area.monitoring = true
	AudioManager.play_sfx(SWING_SOUND, -15.0)
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "position:x", rest_position + thrust_distance, thrust_duration)
	tween.tween_property(hit_area, "position:x", rest_position + thrust_distance, thrust_duration)
	await tween.finished
	
	sprite.visible = false
	hit_area.monitoring = false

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
			base_wait_time = max(base_wait_time - 0.1, 0.5)
			update_timer()
		3:
			damage += 30
		4:
			thrust_distance += 50
			thrust_duration -= 0.05
		5:
			thrust_angles = [0.0, 15.0, -15.0]
		6:
			damage += 50
		7:
			base_wait_time = max(base_wait_time - 0.2, 0.5)
			update_timer()
			thrust_duration -= 0.05
		8:
			damage += 80
			thrust_distance += 75
			thrust_angles = [0.0, 15.0, -15.0, 30.0, -30.0]
