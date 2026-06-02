class_name LevelComponent
extends Node

signal level_up(new_level: int)
signal xp_changed(current_xp: int, xp_needed: int)

var current_level: int = 1
var current_xp: int = 0

func get_xp_needed() -> int:
	return 50 + (current_level - 1) * 10

func add_xp(amount: int) -> void:
	current_xp += amount
	xp_changed.emit(current_xp, get_xp_needed())
	
	while current_xp >= get_xp_needed():
		current_xp -= get_xp_needed()
		current_level += 1
		level_up.emit(current_level)
