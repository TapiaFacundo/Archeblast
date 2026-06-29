class_name Shotgun
extends Node2D

const PELLET_SCENE = preload("res://scenes/weapons/ShotgunPellet.tscn")
const SHOOT_SOUND = preload("res://assets/audio/sfx/Escopeta.mp3")

@onready var timer = $Timer
@onready var sprite = $Sprite2D
@onready var muzzle = $Muzzle
@onready var frenzy_cooldown = $FrenzyCooldown
@onready var frenzy_duration = $FrenzyDuration

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null

var damage: float = 10.0
var pellet_count: int = 10
var spread_degrees: float = 45.0
var max_range: float = 200.0
var pellet_speed: float = 400.0

var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0

var is_evolved: bool = false
var is_in_frenzy: bool = false
var frenzy_interval: float = 40.0
var frenzy_length: float = 5.0
var frenzy_fire_rate: float = 0.1
var normal_wait_time: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	frenzy_cooldown.timeout.connect(_on_frenzy_cooldown_timeout)
	frenzy_duration.timeout.connect(_on_frenzy_duration_timeout)
	timer.start()

func _process(_delta: float) -> void:
	if player == null:
		return
	rotation = player.last_direction.angle()
	sprite.flip_v = player.last_direction.x < 0

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	fire()

func fire() -> void:
	AudioManager.play_sfx(SHOOT_SOUND, -17.0)
	
	var base_angle = player.last_direction.angle()
	var half_spread = deg_to_rad(spread_degrees) / 2.0
	
	for i in pellet_count:
		var random_offset = randf_range(-half_spread, half_spread)
		var pellet_angle = base_angle + random_offset
		var pellet_direction = Vector2.RIGHT.rotated(pellet_angle)
		
		var random_speed = randf_range(550.0, 850.0)
		var random_scale = randf_range(0.8, 1.2)
		
		var pellet = PELLET_SCENE.instantiate()
		player.get_parent().add_child(pellet)
		pellet.global_position = muzzle.global_position
		pellet.setup(pellet_direction, damage * damage_multiplier, max_range, random_speed, random_scale)
		
	if not is_in_frenzy:
		show_recoil()

func show_recoil() -> void:
	var recoil_angle = -30.0
	if player.last_direction.x < 0:
		recoil_angle = 30.0
	sprite.rotation = deg_to_rad(recoil_angle)
	var tween = create_tween()
	tween.tween_property(sprite, "rotation", 0.0, 0.25)

func start_frenzy_system() -> void:
	frenzy_cooldown.wait_time = frenzy_interval
	frenzy_cooldown.start()

func _on_frenzy_cooldown_timeout() -> void:
	is_in_frenzy = true
	normal_wait_time = timer.wait_time
	timer.wait_time = frenzy_fire_rate
	frenzy_duration.wait_time = frenzy_length
	frenzy_duration.start()

func _on_frenzy_duration_timeout() -> void:
	is_in_frenzy = false
	timer.wait_time = normal_wait_time
	frenzy_cooldown.wait_time = frenzy_interval
	frenzy_cooldown.start()

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 5
			pellet_count += 2
		3:
			base_wait_time = max(base_wait_time - 0.3, 0.3)
			update_timer()
			max_range += 25
		4:
			damage += 5
			pellet_count += 2
		5:
			is_evolved = true
			start_frenzy_system()
		6:
			base_wait_time = max(base_wait_time - 0.3, 0.3)
			update_timer()
			max_range += 25
		7:
			damage += 10
			pellet_count += 3
			frenzy_interval = 20.0
		8:
			damage += 10
			max_range += 60
			base_wait_time = max(base_wait_time - 0.2, 0.3)
			update_timer()
			frenzy_length = 7.5
