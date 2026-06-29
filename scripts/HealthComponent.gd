class_name HealthComponent
extends Node

signal health_changed(current_health: int)
signal died
signal damaged

var max_health: int
var current_health: int
var is_invincible: bool = false
var invincibility_time: float = 1.0
var shield_active: bool = false

func setup(p_max_health: int) -> void:
	max_health = p_max_health
	current_health = p_max_health

func take_damage(amount: int) -> void:
	if current_health <= 0:
		return
	if is_invincible or shield_active:
		return
	
	current_health -= amount
	health_changed.emit(current_health)
	damaged.emit()
	
	if current_health <= 0:
		died.emit()
	else:
		start_invincibility()

func start_invincibility() -> void:
	is_invincible = true
	await get_tree().create_timer(invincibility_time).timeout
	is_invincible = false

func start_silent_invincibility(duration: float) -> void:
	is_invincible = true
	await get_tree().create_timer(duration).timeout
	is_invincible = false

func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health)

func set_shield(value: bool) -> void:
	shield_active = value
