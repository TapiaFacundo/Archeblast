class_name HealthComponent
extends Node

signal health_changed(current_health: int)
signal died

var max_health: int
var current_health: int

func setup(p_max_health: int) -> void:
	max_health = p_max_health
	current_health = p_max_health

func take_damage(amount: int) -> void:
	if current_health <= 0:
		return
	
	current_health -= amount
	health_changed.emit(current_health)
	
	if current_health <= 0:
		died.emit()

func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health)
