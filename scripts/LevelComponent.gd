class_name LevelComponent
extends Node

signal level_up(new_level: int)
signal xp_changed(current_xp: int, xp_needed: int)
signal show_level_up_screen(options: Array)

var current_level: int = 1
var current_xp: int = 0
var equipped_weapons: Array = []
var available_weapons: Array = []

func get_xp_needed() -> int:
	return 20 + (current_level - 1) * 10

func setup_weapons(p_available_weapons: Array) -> void:
	available_weapons = p_available_weapons.duplicate()

func add_xp(amount: int) -> void:
	current_xp += amount
	xp_changed.emit(current_xp, get_xp_needed())
	
	while current_xp >= get_xp_needed():
		current_xp -= get_xp_needed()
		current_level += 1
		level_up.emit(current_level)
		var options = generate_options()
		show_level_up_screen.emit(options)

func generate_options() -> Array:
	var options = []
	var possible_options = []
	
	# Agregar armas no equipadas si hay slots disponibles
	if equipped_weapons.size() < 5:
		for weapon in available_weapons:
			var already_equipped = false
			for eq in equipped_weapons:
				if eq.weapon_data.weapon_name == weapon.weapon_name:
					already_equipped = true
					break
			if not already_equipped:
				possible_options.append({
					"type": "new_weapon",
					"weapon_name": weapon.weapon_name,
					"description": weapon.description,
					"level": 1,
					"weapon_data": weapon
				})
	
	# Agregar mejoras de armas equipadas
	for eq in equipped_weapons:
			if eq.current_level < eq.weapon_data.max_level:
				var next_level = eq.current_level + 1
				var upgrade_desc = ""
				var index = next_level - 2
				if index >= 0 and index < eq.weapon_data.upgrade_descriptions.size():
					upgrade_desc = eq.weapon_data.upgrade_descriptions[index]
				possible_options.append({
					"type": "upgrade_weapon",
					"weapon_name": eq.weapon_data.weapon_name,
					"description": upgrade_desc,
					"level": next_level,
					"weapon_instance": eq
				})
	
	# Seleccionar 3 opciones aleatorias
	possible_options.shuffle()
	for i in min(3, possible_options.size()):
		options.append(possible_options[i])
	
	# Rellenar con vacíos si hay menos de 3
	while options.size() < 3:
		options.append({})
	
	return options

func register_weapon(weapon_instance) -> void:
	equipped_weapons.append(weapon_instance)
