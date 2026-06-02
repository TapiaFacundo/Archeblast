extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var health_component = $HealthComponent
@onready var weapon_manager = $WeaponManager
@onready var level_component = $LevelComponent

@export var character_data: CharacterData

func _ready() -> void:
	if character_data == null:
		push_error("Player: no hay CharacterData asignado")
		return
	health_component.setup(character_data.max_health)
	health_component.died.connect(_on_died)
	weapon_manager.setup(self)
	var CANNON = preload("res://scenes/weapons/Cannon.tscn")
	weapon_manager.equip_weapon(CANNON)
	level_component.level_up.connect(_on_level_up)

func _physics_process(_delta: float) -> void:
	var direction = get_input_direction()
	
	if direction != Vector2.ZERO:
		velocity = direction * character_data.speed
		animated_sprite.play("walk")
		animated_sprite.flip_h = direction.x < 0
	else:
		velocity = Vector2.ZERO
		animated_sprite.play("idle")
	
	move_and_slide()

func get_input_direction() -> Vector2:
	var direction = Vector2.ZERO
	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")
	return direction.normalized()

func _on_died() -> void:
	print("Player muerto")

func _on_level_up(new_level: int) -> void:
	print("Nivel: ", new_level)

func camera_shake(intensity: float, duration: float) -> void:
	var tween = create_tween()
	var original_offset = $Camera2D.offset
	for i in 5:
		tween.tween_property($Camera2D, "offset", Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)), duration / 5)
	tween.tween_property($Camera2D, "offset", original_offset, 0.1)
