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

const PLAYER_DEATH_PARTICLES = preload("res://scenes/effects/PlayerDeathParticles.tscn")
const LEVEL_UP_SOUND = preload("res://assets/audio/sfx/Level up.mp3")
const GAME_OVER_SOUND = preload("res://assets/audio/sfx/GameOver.mp3")
const DAMAGE_SOUNDS = [
	preload("res://assets/audio/sfx/Damage1.ogg"),
	preload("res://assets/audio/sfx/Damage2.ogg"),
	preload("res://assets/audio/sfx/Damage3.ogg")
]
const SHIELD_DURATION: float = 10.0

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
	level_component.health_component = health_component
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
	set_physics_process(false)
	$WeaponManager.process_mode = Node.PROCESS_MODE_DISABLED
	$WeaponManager.visible = false
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	virtual_joystick.reset()
	AudioManager.stop_playlist()
	AudioManager.play_sfx(GAME_OVER_SOUND, -5.0)
	
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color(1.5, 0.2, 0.2, 1.0), 0.6)
	await tween.finished
	
	ParticleManager.spawn(PLAYER_DEATH_PARTICLES, global_position)
	
	var fade_tween = create_tween()
	fade_tween.tween_property(animated_sprite, "modulate:a", 0.0, 1.0)
	await fade_tween.finished
	
	await get_tree().create_timer(0.9).timeout
	
	game_over.show_game_over()

func _on_health_changed(current_health: int) -> void:
	hud.update_hearts(current_health, character_data.max_health)

func _on_xp_changed(current_xp: int, xp_needed: int) -> void:
	hud.update_xp(current_xp, xp_needed, level_component.current_level)

func _on_level_up(new_level: int) -> void:
	hud.update_xp(0, level_component.get_xp_needed(), new_level)
	AudioManager.play_sfx(LEVEL_UP_SOUND, -8.0)

func camera_shake(intensity: float, duration: float) -> void:
	var tween = create_tween()
	var original_offset = $Camera2D.offset
	for i in 5:
		tween.tween_property($Camera2D, "offset", Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)), duration / 5)
	tween.tween_property($Camera2D, "offset", original_offset, 0.1)

func camera_zoom_punch() -> void:
	var camera = $Camera2D
	var base_zoom = camera.zoom
	var punch_zoom = base_zoom * 1.1
	
	var tween = create_tween()
	tween.tween_property(camera, "zoom", punch_zoom, 0.08)
	tween.tween_property(camera, "zoom", base_zoom, 0.15)

func _on_show_level_up_screen(options: Array) -> void:
	var has_valid_option = false
	for option in options:
		if not option.is_empty():
			has_valid_option = true
			break
	
	if not has_valid_option:
		return
	
	hud.get_node("PauseButton").disabled = true
	virtual_joystick.reset()
	level_up_screen.show_options(options)

func _on_option_selected(data: Dictionary) -> void:
	if data.is_empty():
		health_component.start_silent_invincibility(1.0)
		return
	if data.type == "new_weapon":
		weapon_manager.equip_weapon(data.weapon_data)
		level_component.register_weapon(weapon_manager.get_child(weapon_manager.get_child_count() - 1))
	elif data.type == "upgrade_weapon":
		data.weapon_instance.upgrade()
		check_weapon_achievements(data.weapon_instance)
	elif data.type == "heal":
		health_component.heal(1)
	elif data.type == "artefactos":
		SaveManager.add_artefactos(25)
	health_component.start_silent_invincibility(1.0)
	hud.get_node("PauseButton").disabled = false

func _on_damaged() -> void:
	var random_sound = DAMAGE_SOUNDS[randi() % DAMAGE_SOUNDS.size()]
	AudioManager.play_sfx(random_sound, -5.0)
	camera_zoom_punch()
	
	var blink_count = 5
	var blink_duration = 0.1
	for i in blink_count:
		animated_sprite.modulate.a = 0.3
		await get_tree().create_timer(blink_duration).timeout
		animated_sprite.modulate.a = 1.0
		await get_tree().create_timer(blink_duration).timeout

func check_weapon_achievements(weapon_instance) -> void:
	var weapon_id = weapon_instance.weapon_data.weapon_id
	var level = weapon_instance.current_level
	
	if level >= 5:
		AchievementManager.unlock_achievement("evolve_" + weapon_id)
	if level >= 8:
		AchievementManager.unlock_achievement("max_" + weapon_id)

func activate_shield() -> void:
	$ShieldBubble.health_component = health_component
	$ShieldBubble.show_bubble(SHIELD_DURATION)

func show_shield_bubble(duration: float) -> void:
	$ShieldBubble.show_bubble(duration)
