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
var damage: float = 35.0
var knockback_force: float = 1200.0
var club_size: float = 1.0
var hit_enemies: Array = []
var swing_duration: float = 0.30
var stun_enabled: bool = false
var stun_duration: float = 1.0
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	sprite.visible = false
	hit_area.monitoring = false
	pivot.scale = Vector2(club_size, club_size)

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func _on_timer_timeout() -> void:
	hit_enemies.clear()
	
	var direction = player.last_direction
	var base_angle = direction.angle()
	
	sprite.visible = true
	hit_area.monitoring = true
	var swing = deg_to_rad(90.0)
	pivot.rotation = base_angle - swing
	AudioManager.play_sfx(SWING_SOUND, -17.5)
	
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
		body.take_damage(damage * damage_multiplier)
		if body.has_method("apply_knockback"):
			var knockback_dir = (body.global_position - player.global_position).normalized()
			body.apply_knockback(knockback_dir * knockback_force)
		if stun_enabled and body.has_method("apply_stun"):
			body.apply_stun(stun_duration)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			base_wait_time = max(base_wait_time - 0.1, 0.4)
			update_timer()
			swing_duration = max(swing_duration - 0.02, 0.08)
		3:
			damage += 25
		4:
			knockback_force += 300.0
			club_size += 0.2
			pivot.scale = Vector2(club_size, club_size)
		5:
			stun_enabled = true
			stun_duration = 1.0
		6:
			damage += 50.0
		7:
			base_wait_time = max(base_wait_time - 0.2, 0.4)
			update_timer()
			swing_duration = max(swing_duration - 0.02, 0.08)
			knockback_force += 600.0
			stun_duration = 2.0
		8:
			damage += 100.0
			club_size += 0.3
			pivot.scale = Vector2(club_size, club_size)
			stun_duration = 3.0
