class_name Sword
extends Node2D

const EXTRA_SLASH_SCENE = preload("res://scenes/weapons/ExtraSlash.tscn")

@onready var pivot = $Pivot
@onready var sprite = $Pivot/Sprite2D
@onready var hit_area = $Pivot/HitArea
@onready var timer = $Timer

const SWING_SOUND = preload("res://assets/audio/sfx/Espada.mp3")

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 35.0
var spin_duration: float = 0.5
var spin_count: int = 1
var sword_size: float = 1.0
var hit_enemies: Array = []
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0
var extra_slash_count: int = 0
var extra_slash_damage_percent: float = 0.0
var extra_slash_size: float = 1.3

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	hit_area.monitoring = false
	sprite.visible = false
	pivot.scale = Vector2(sword_size, sword_size)

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	timer.stop()
	hit_area.monitoring = true
	sprite.visible = true
	pivot.rotation = 0.0
	AudioManager.play_sfx(SWING_SOUND, -10.0)
	
	spawn_extra_slashes()
	
	var target_rotation = 0.0
	for i in spin_count:
		hit_enemies.clear()
		target_rotation += TAU
		var tween = create_tween()
		tween.tween_property(pivot, "rotation", target_rotation, spin_duration)
		await tween.finished
	
	hit_area.monitoring = false
	sprite.visible = false
	timer.start()

func spawn_extra_slashes() -> void:
	if extra_slash_count <= 0:
		return
	
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var margin = 80.0
	var half_w = (visible_size.x / 2.0) - margin
	var half_h = (visible_size.y / 2.0) - margin
	
	var slash_damage = damage * damage_multiplier * extra_slash_damage_percent
	var exclusion_radius = 220.0
	var slash_separation = 120.0
	var used_positions = []
	
	for i in extra_slash_count:
		var spawn_pos = Vector2.ZERO
		var attempts = 0
		while attempts < 20:
			var rand_x = cam_center.x + randf_range(-half_w, half_w)
			var rand_y = cam_center.y + randf_range(-half_h, half_h)
			spawn_pos = Vector2(rand_x, rand_y)
			
			var valid = spawn_pos.distance_to(player.global_position) >= exclusion_radius
			
			if valid:
				for pos in used_positions:
					if spawn_pos.distance_to(pos) < slash_separation:
						valid = false
						break
			
			if valid:
				break
			attempts += 1
		
		used_positions.append(spawn_pos)
		
		var slash = EXTRA_SLASH_SCENE.instantiate()
		slash.setup(slash_damage, spin_duration, spin_count, extra_slash_size)
		get_tree().current_scene.add_child(slash)
		slash.global_position = spawn_pos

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
			base_wait_time = max(base_wait_time - 0.1, 0.3)
			update_timer()
		3:
			damage += 45
		4:
			sword_size += 0.4
			pivot.scale = Vector2(sword_size, sword_size)
		5:
			extra_slash_count = 3
			extra_slash_damage_percent = 0.25
		6:
			spin_count += 1
			spin_duration = max(spin_duration - 0.05, 0.15)
			extra_slash_size = 1.5
		7:
			damage += 70.0
			base_wait_time = max(base_wait_time - 0.3, 0.3)
			update_timer()
			extra_slash_count = 5
			extra_slash_damage_percent = 0.40
		8:
			sword_size += 0.4
			pivot.scale = Vector2(sword_size, sword_size)
			spin_count += 1
			spin_duration = max(spin_duration - 0.1, 0.15)
			extra_slash_count = 6
			extra_slash_damage_percent = 0.50
			extra_slash_size = 1.7
