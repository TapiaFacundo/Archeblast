class_name Bow
extends Node2D

const ARROW_RAIN_SCENE = preload("res://scenes/weapons/ArrowRain.tscn")
const SIGNAL_ARROW_SCENE = preload("res://scenes/weapons/SignalArrow.tscn")
const SHOOT_SOUND = preload("res://assets/audio/sfx/Arco.mp3")

@onready var timer = $Timer
@onready var bow_sprite = $AnimatedSprite2D

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null

var damage: float = 25.0
var arrow_count: int = 12
var rain_radius: float = 80.0
var spawn_height: float = 400.0
var rain_delay: float = 0.5
var rain_duration: float = 1.0

var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0
var target_y_offset: float = 75.0

var pending_target: Vector2 = Vector2.ZERO
var arrows_explode: bool = false
var explosion_chance: float = 0.03
var explosion_damage: float = 50.0
var explosion_radius: float = 70.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	bow_sprite.frame_changed.connect(_on_bow_frame_changed)
	bow_sprite.animation_finished.connect(_on_bow_animation_finished)
	bow_sprite.visible = false
	timer.start()

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	var target = get_enemy_cluster_center()
	if target != Vector2.ZERO:
		pending_target = target
		bow_sprite.visible = true
		bow_sprite.play("shoot")

func _on_bow_frame_changed() -> void:
	if bow_sprite.frame == 3 and bow_sprite.animation == "shoot":
		AudioManager.play_sfx(SHOOT_SOUND, -14.0)
		fire_signal_arrow()

func _on_bow_animation_finished() -> void:
	bow_sprite.visible = false

func fire_signal_arrow() -> void:
	var arrow = SIGNAL_ARROW_SCENE.instantiate()
	get_tree().current_scene.add_child(arrow)
	arrow.global_position = global_position
	
	var target = pending_target
	await get_tree().create_timer(rain_delay).timeout
	spawn_arrow_rain(target)

func spawn_arrow_rain(target: Vector2) -> void:
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var top_edge = cam_center.y - visible_size.y / 2.0
	
	for i in arrow_count:
		var offset_x = randf_range(-rain_radius, rain_radius)
		var land_x = target.x + offset_x
		var spawn_pos = Vector2(land_x, top_edge - randf_range(50.0, 200.0))
		var land_y = target.y + target_y_offset + randf_range(-rain_radius / 2.0, rain_radius / 2.0)
		
		var arrow = ARROW_RAIN_SCENE.instantiate()
		get_tree().current_scene.add_child(arrow)
		arrow.global_position = spawn_pos
		arrow.setup(damage, damage_multiplier, land_y, arrows_explode, explosion_chance, explosion_damage, explosion_radius)
		
		await get_tree().create_timer(rain_duration / arrow_count).timeout

func get_enemy_cluster_center() -> Vector2:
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
		return Vector2.ZERO
	
	var sum = Vector2.ZERO
	for enemy in visible_enemies:
		sum += enemy.global_position
	return sum / visible_enemies.size()

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 10
		3:
			arrow_count += 4
		4:
			rain_radius += 20
		5:
			arrows_explode = true
		6:
			damage += 15
			explosion_damage += 15.0
			explosion_chance += 0.03
		7:
			base_wait_time = max(base_wait_time - 0.4, 1.0)
			update_timer()
			arrow_count += 4
			explosion_radius += 25.0
		8:
			damage += 25
			arrow_count += 6
			rain_radius += 40
			explosion_chance += 0.04
			explosion_damage += 35.0
