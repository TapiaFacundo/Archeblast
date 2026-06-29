extends Area2D

const EXPLOSION_SCENE = preload("res://scenes/weapons/Explosion.tscn")
const STUCK_SOUND = preload("res://assets/audio/sfx/flecha.ogg")

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

var speed: float = 600.0
var damage: float = 0.0
var target_y: float = 0.0
var damage_multiplier: float = 1.0
var has_landed: bool = false

var stuck_texture = preload("res://assets/sprites/weapons/MitadFlecha.png")
var stuck_lifetime: float = 2.5

var can_explode: bool = false
var explosion_chance: float = 0.03
var explosion_damage: float = 50.0
var explosion_radius: float = 70.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func setup(p_damage: float, p_damage_mult: float, p_target_y: float, p_can_explode: bool = false, p_explosion_chance: float = 0.03, p_explosion_damage: float = 40.0, p_explosion_radius: float = 70.0) -> void:
	damage = p_damage
	damage_multiplier = p_damage_mult
	target_y = p_target_y
	can_explode = p_can_explode
	explosion_chance = p_explosion_chance
	explosion_damage = p_explosion_damage
	explosion_radius = p_explosion_radius

func _physics_process(delta: float) -> void:
	if has_landed:
		return
	global_position.y += speed * delta
	if global_position.y >= target_y:
		land()

func land() -> void:
	has_landed = true
	# Chequea si explota al aterrizar
	if can_explode and randf() < explosion_chance:
		explode()
		return
	# Si no explota, se clava en el piso
	AudioManager.play_sfx(STUCK_SOUND, -22.0)
	collision_shape.set_deferred("disabled", true)
	sprite.texture = stuck_texture
	await get_tree().create_timer(stuck_lifetime).timeout
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage * damage_multiplier)
		# Chequea si explota al impactar
		if can_explode and randf() < explosion_chance:
			explode()
		else:
			AudioManager.play_sfx(STUCK_SOUND, -22.0)
			queue_free()

func explode() -> void:
	var explosion = EXPLOSION_SCENE.instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position
	explosion.scale = Vector2.ONE * 0.70 * (explosion_radius / 80.0)
	
	damage_enemies_in_radius()
	queue_free()

func damage_enemies_in_radius() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			var dist = global_position.distance_to(enemy.global_position)
			if dist <= explosion_radius:
				enemy.take_damage(explosion_damage * damage_multiplier)
