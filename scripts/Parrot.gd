extends Area2D

@onready var sprite = $AnimatedSprite2D

const FEATHER_SCENE = preload("res://scenes/weapons/Feather.tscn")
const PARROT_SOUNDS = [
	preload("res://assets/audio/sfx/loro1.ogg"),
	preload("res://assets/audio/sfx/loro2.ogg"),
	preload("res://assets/audio/sfx/loro3.ogg")
]

var direction: Vector2 = Vector2.RIGHT
var speed: float = 300.0
var damage: float = 0.0
var damage_multiplier: float = 1.0
var lifetime: float = 10.0
var hit_cadence: float = 0.5

var player: Node2D = null
var enemies_inside: Array = []
var hit_timers: Dictionary = {}

var is_evolved: bool = false
var feather_interval: float = 4.0
var feather_count: int = 2
var feather_damage_ratio: float = 0.3
var feather_timer: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	sprite.play("fly")

func setup(p_direction: Vector2, p_damage: float, p_damage_mult: float, p_speed: float, p_lifetime: float, p_player: Node2D, p_is_evolved: bool, p_feather_interval: float, p_feather_count: int, p_feather_ratio: float) -> void:
	direction = p_direction.normalized()
	damage = p_damage
	damage_multiplier = p_damage_mult
	speed = p_speed
	lifetime = p_lifetime
	player = p_player
	is_evolved = p_is_evolved
	feather_interval = p_feather_interval
	feather_count = p_feather_count
	feather_damage_ratio = p_feather_ratio
	get_tree().create_timer(lifetime).timeout.connect(queue_free)
	play_random_squawk(-14.0)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	bounce_off_camera_edges()
	update_sprite_orientation()
	
	# Daño con cadencia por enemigo
	for enemy in hit_timers.keys():
		hit_timers[enemy] -= delta
	for enemy in enemies_inside:
		if not is_instance_valid(enemy):
			continue
		if not hit_timers.has(enemy) or hit_timers[enemy] <= 0.0:
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage * damage_multiplier)
			hit_timers[enemy] = hit_cadence

	if is_evolved:
		feather_timer -= delta
		if feather_timer <= 0.0:
			feather_timer = feather_interval
			drop_feathers()

func bounce_off_camera_edges() -> void:
	if player == null:
		return
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var half_w = visible_size.x / 2.0
	var half_h = visible_size.y / 2.0
	
	var left = cam_center.x - half_w
	var right = cam_center.x + half_w
	var top = cam_center.y - half_h
	var bottom = cam_center.y + half_h
	
	if global_position.x <= left and direction.x < 0:
		direction.x = abs(direction.x)
	elif global_position.x >= right and direction.x > 0:
		direction.x = -abs(direction.x)
	
	if global_position.y <= top and direction.y < 0:
		direction.y = abs(direction.y)
	elif global_position.y >= bottom and direction.y > 0:
		direction.y = -abs(direction.y)

func update_sprite_orientation() -> void:
	sprite.rotation = direction.angle()
	sprite.flip_v = direction.x < 0

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		enemies_inside.append(body)

func _on_body_exited(body: Node2D) -> void:
	enemies_inside.erase(body)
	hit_timers.erase(body)

func drop_feathers() -> void:
	if randf() < 0.25:
		play_random_squawk(-14.0)
	
	var feather_damage = damage * feather_damage_ratio
	var back_direction = -direction  # dirección contraria al movimiento
	
	var directions = []
	if feather_count == 2:
		# Dos diagonales traseras (una V hacia atrás)
		directions.append(back_direction.rotated(deg_to_rad(30.0)))
		directions.append(back_direction.rotated(deg_to_rad(-30.0)))
	else:
		# Cuatro diagonales
		directions.append(Vector2(1, 1).normalized())
		directions.append(Vector2(1, -1).normalized())
		directions.append(Vector2(-1, 1).normalized())
		directions.append(Vector2(-1, -1).normalized())
	
	for dir in directions:
		var feather = FEATHER_SCENE.instantiate()
		get_tree().current_scene.add_child(feather)
		feather.global_position = global_position
		feather.setup(dir, feather_damage, damage_multiplier, 150.0)

func play_random_squawk(volume: float) -> void:
	var sound = PARROT_SOUNDS[randi() % PARROT_SOUNDS.size()]
	AudioManager.play_sfx(sound, volume)
