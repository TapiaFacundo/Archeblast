class_name LevelComponent
extends Node

signal level_up(new_level: int)
signal xp_changed(current_xp: int, xp_needed: int)
signal show_level_up_screen(options: Array)

var current_level: int = 1
var current_xp: int = 0
var equipped_weapons: Array = []
var available_weapons: Array = []
var health_component = null

func get_xp_needed() -> int:
	return int(4 + pow(current_level, 1.85))

func setup_weapons(p_available_weapons: Array) -> void:
	available_weapons = []
	for weapon in p_available_weapons:
		if weapon.is_starter or SaveManager.is_weapon_unlocked(weapon.weapon_id):
			available_weapons.append(weapon)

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
					"weapon_data": weapon,
					"icon": weapon.icon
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
					"weapon_instance": eq,
					"icon": eq.weapon_data.icon
				})
	
	# Seleccionar 3 opciones aleatorias
	possible_options.shuffle()
	for i in min(3, possible_options.size()):
		options.append(possible_options[i])
	
	# Rellenar con vacíos si hay menos de 3
	while options.size() < 3:
		options.append({})
	
	var everything_maxed = possible_options.is_empty()
	
	# Si todo está maxeado, la opción de Artefactos siempre aparece
	if everything_maxed:
		options[0] = make_artefactos_card()
	
	# Manejo de la carta de curación
	if is_player_hurt():
		if everything_maxed:
			# La curación va en otra ranura distinta a los Artefactos
			options[1] = make_heal_card()
		elif randf() < 0.3:
			# Buscar un espacio vacío primero
			var empty_index = -1
			for i in options.size():
				if options[i].is_empty():
					empty_index = i
					break
			
			if empty_index != -1:
				# Hay un espacio vacío, la curación lo ocupa sin quitar mejoras
				options[empty_index] = make_heal_card()
			else:
				# No hay espacios vacíos, reemplaza una opción al azar
				var replace_index = randi() % 3
				options[replace_index] = make_heal_card()
	
	return options

func make_artefactos_card() -> Dictionary:
	return {
		"type": "artefactos",
		"weapon_name": "Artefactos",
		"description": "Reclama 25 Artefactos",
		"level": 0
	}

func make_heal_card() -> Dictionary:
	return {
		"type": "heal",
		"weapon_name": "Curación",
		"description": "Recupera 1 corazón",
		"level": 0
	}

func is_player_hurt() -> bool:
	if health_component == null:
		return false
	return health_component.current_health < health_component.max_health

func register_weapon(weapon_instance) -> void:
	equipped_weapons.append(weapon_instance)
