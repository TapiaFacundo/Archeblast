class_name Boulder
extends Node2D

const ROCK_SCENE = preload("res://scenes/weapons/OrbitingRock.tscn")
const SPAWN_SOUND = preload("res://assets/audio/sfx/roca.ogg")

@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null

var damage: float = 25.0
var rock_count: int = 3
var orbit_radius: float = 90.0
var orbit_speed: float = 2.5
var active_time: float = 6.0
var inactive_time: float = 3.0

var damage_multiplier: float = 1.0
var attack_speed: float = 1.0

var rocks: Array = []
var is_active: bool = false
var current_angle: float = 0.0
var rock_scale: float = 1.0

var is_evolved: bool = false
var outer_rocks: Array = []
var outer_rock_count: int = 4
var outer_orbit_radius: float = 190.0
var outer_orbit_speed: float = 4.0
var outer_angle: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	start_active_phase()

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed

func _process(delta: float) -> void:
	if not is_active:
		return
	current_angle += orbit_speed * delta
	update_rock_positions()
	
	if is_evolved:
		outer_angle += outer_orbit_speed * delta
		update_outer_rock_positions()

func update_outer_rock_positions() -> void:
	for i in outer_rocks.size():
		if not is_instance_valid(outer_rocks[i]):
			continue
		var angle = outer_angle + (TAU / outer_rocks.size()) * i
		var offset = Vector2.RIGHT.rotated(angle) * outer_orbit_radius
		outer_rocks[i].global_position = player.global_position + offset

func update_rock_positions() -> void:
	for i in rocks.size():
		if not is_instance_valid(rocks[i]):
			continue
		var angle = current_angle + (TAU / rocks.size()) * i
		var offset = Vector2.RIGHT.rotated(angle) * orbit_radius
		rocks[i].global_position = player.global_position + offset

func start_active_phase() -> void:
	is_active = true
	spawn_rocks()
	AudioManager.play_sfx(SPAWN_SOUND, -30.0)
	timer.wait_time = active_time
	timer.start()

func start_inactive_phase() -> void:
	is_active = false
	clear_rocks()
	timer.wait_time = inactive_time
	timer.start()

func _on_timer_timeout() -> void:
	if is_active:
		start_inactive_phase()
	else:
		start_active_phase()

func spawn_rocks() -> void:
	for i in rock_count:
		var rock = ROCK_SCENE.instantiate()
		add_child(rock)
		rock.setup(damage, damage_multiplier)
		rock.scale = Vector2.ONE * rock_scale
		rocks.append(rock)
	update_rock_positions()
	
	if is_evolved:
		spawn_outer_rocks()

func spawn_outer_rocks() -> void:
	for i in outer_rock_count:
		var rock = ROCK_SCENE.instantiate()
		add_child(rock)
		rock.setup(damage, damage_multiplier)
		rock.scale = Vector2.ONE * rock_scale
		outer_rocks.append(rock)
	update_outer_rock_positions()

func clear_rocks() -> void:
	for rock in rocks:
		if is_instance_valid(rock):
			rock.queue_free()
	rocks.clear()
	
	for rock in outer_rocks:
		if is_instance_valid(rock):
			rock.queue_free()
	outer_rocks.clear()

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 15
		3:
			rock_count += 1
			active_time += 1.0
		4:
			orbit_speed += 0.5
			rock_scale += 0.2
		5:
			is_evolved = true
		6:
			rock_count += 1
			damage += 25
			outer_rock_count += 1
		7:
			orbit_speed += 0.5
			rock_scale += 0.2
			active_time += 1.0
		8:
			damage += 35
			active_time += 2.0
			rock_scale += 0.3
			outer_rock_count += 1
