class_name Sword
extends Node2D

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

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.timeout.connect(_on_timer_timeout)
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	hit_area.monitoring = false
	sprite.visible = false
	pivot.scale = Vector2(sword_size, sword_size)

func _on_timer_timeout() -> void:
	timer.stop()
	hit_area.monitoring = true
	sprite.visible = true
	pivot.rotation = 0.0
	AudioManager.play_sfx(SWING_SOUND, -10.0)
	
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

func _on_hit_area_body_entered(body: Node2D) -> void:
	if body in hit_enemies:
		return
	if body.has_method("take_damage"):
		hit_enemies.append(body)
		body.take_damage(damage)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			timer.wait_time = max(timer.wait_time - 0.1, 0.3)
		3:
			damage += 45
		4:
			sword_size += 0.4
			pivot.scale = Vector2(sword_size, sword_size)
		5:
			pass
		6:
			spin_count += 1
			spin_duration = max(spin_duration - 0.05, 0.15)
		7:
			damage += 70.0
			timer.wait_time = max(timer.wait_time - 0.3, 0.3)
		8:
			sword_size += 0.4
			pivot.scale = Vector2(sword_size, sword_size)
			spin_count += 1
			spin_duration = max(spin_duration - 0.1, 0.15)
