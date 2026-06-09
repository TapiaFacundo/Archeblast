class_name Club
extends Node2D

@onready var pivot = $Pivot
@onready var sprite = $Pivot/Sprite2D
@onready var hit_area = $Pivot/HitArea
@onready var timer = $Timer

const SWING_SOUND = preload("res://assets/audio/sfx/Garrote.mp3")

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 25.0
var knockback_force: float = 1200.0
var club_size: float = 1.0
var hit_enemies: Array = []
var swing_duration: float = 0.22

func setup(p_player: Node2D) -> void:
	player = p_player
	timer.timeout.connect(_on_timer_timeout)
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	sprite.visible = false
	hit_area.monitoring = false
	pivot.scale = Vector2(club_size, club_size)

func _on_timer_timeout() -> void:
	hit_enemies.clear()
	
	var direction = player.last_direction
	var base_angle = direction.angle()
	
	sprite.visible = true
	hit_area.monitoring = true
	var swing = deg_to_rad(90.0)
	pivot.rotation = base_angle - swing
	AudioManager.play_sfx(SWING_SOUND, -15.0)
	
	var tween = create_tween()
	tween.tween_property(pivot, "rotation", base_angle + swing, swing_duration)
	await tween.finished
	
	sprite.visible = false
	hit_area.monitoring = false

func _on_hit_area_body_entered(body: Node2D) -> void:
	if body in hit_enemies:
		return
	if body.has_method("take_damage"):
		hit_enemies.append(body)
		body.take_damage(damage)
		if body.has_method("apply_knockback"):
			var knockback_dir = (body.global_position - player.global_position).normalized()
			body.apply_knockback(knockback_dir * knockback_force)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			timer.wait_time = max(timer.wait_time - 0.1, 0.4)
			swing_duration = max(swing_duration - 0.02, 0.08)
		3:
			damage += 10
		4:
			knockback_force += 300.0
			club_size += 0.2
			pivot.scale = Vector2(club_size, club_size)
		5:
			pass
		6:
			damage += 40.0
		7:
			timer.wait_time = max(timer.wait_time - 0.2, 0.4)
			knockback_force += 600.0
		8:
			damage += 75.0
			club_size += 0.3
			pivot.scale = Vector2(club_size, club_size)
