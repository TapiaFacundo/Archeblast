extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var health_component = $HealthComponent
@onready var weapon_manager = $WeaponManager
@onready var level_component = $LevelComponent
@onready var hud = $"../HUD"
@onready var level_up_screen = $"../LevelUpScreen"
@onready var game_over = $"../GameOver"
@onready var virtual_joystick = $"../VirtualJoystick"

@export var character_data: CharacterData
var last_direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	if GameManager.selected_character != null:
		character_data = GameManager.selected_character
	
	if character_data == null:
		push_error("Player: no hay CharacterData asignado")
		return
	if character_data.sprite_frames != null:
		animated_sprite.sprite_frames = character_data.sprite_frames
		animated_sprite.play("idle")
	health_component.setup(character_data.max_health)
	health_component.died.connect(_on_died)
	health_component.damaged.connect(_on_damaged)
	weapon_manager.setup(self)
	level_component.level_up.connect(_on_level_up)
	hud.setup(character_data.max_health, level_component.get_xp_needed())
	level_component.show_level_up_screen.connect(_on_show_level_up_screen)
	level_up_screen.option_selected.connect(_on_option_selected)
	var all_weapons = preload("res://data/weapons/all_weapons.tres")
	level_component.setup_weapons(all_weapons.weapons)
	weapon_manager.equip_weapon(character_data.initial_weapon)
	level_component.register_weapon(weapon_manager.get_child(0))
	health_component.health_changed.connect(_on_health_changed)
	level_component.xp_changed.connect(_on_xp_changed)

func _physics_process(_delta: float) -> void:
	var direction = get_input_direction()
	
	if direction != Vector2.ZERO:
			velocity = direction * character_data.speed
			animated_sprite.play("walk")
			animated_sprite.flip_h = direction.x < 0
			last_direction = direction
	else:
		velocity = Vector2.ZERO
		animated_sprite.play("idle")

	if Input.is_action_just_pressed("ui_accept"):
		level_component.add_xp(level_component.get_xp_needed())
	move_and_slide()

func get_input_direction() -> Vector2:
	return virtual_joystick.get_direction()

func _on_died() -> void:
	virtual_joystick.reset()
	game_over.show_game_over()

func _on_health_changed(current_health: int) -> void:
	hud.update_hearts(current_health, character_data.max_health)

func _on_xp_changed(current_xp: int, xp_needed: int) -> void:
	hud.update_xp(current_xp, xp_needed)

func _on_level_up(new_level: int) -> void:
	print("Nivel: ", new_level)
	hud.update_xp(0, level_component.get_xp_needed())

func camera_shake(intensity: float, duration: float) -> void:
	var tween = create_tween()
	var original_offset = $Camera2D.offset
	for i in 5:
		tween.tween_property($Camera2D, "offset", Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)), duration / 5)
	tween.tween_property($Camera2D, "offset", original_offset, 0.1)

func _on_show_level_up_screen(options: Array) -> void:
	virtual_joystick.reset()
	level_up_screen.show_options(options)

func _on_option_selected(data: Dictionary) -> void:
	if data.is_empty():
		return
	if data.type == "new_weapon":
		weapon_manager.equip_weapon(data.weapon_data)
		level_component.register_weapon(weapon_manager.get_child(weapon_manager.get_child_count() - 1))
	elif data.type == "upgrade_weapon":
		data.weapon_instance.upgrade()

func _on_damaged() -> void:
	var blink_count = 5
	var blink_duration = 0.1
	for i in blink_count:
		animated_sprite.modulate.a = 0.3
		await get_tree().create_timer(blink_duration).timeout
		animated_sprite.modulate.a = 1.0
		await get_tree().create_timer(blink_duration).timeout
