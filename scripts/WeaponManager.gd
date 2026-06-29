class_name WeaponManager
extends Node

var player: Node2D

func setup(p_player: Node2D) -> void:
	player = p_player

func equip_weapon(weapon_data: WeaponData) -> void:
	var weapon = weapon_data.scene.instantiate()
	weapon.weapon_data = weapon_data
	add_child(weapon)
	weapon.setup(player)
	apply_character_multipliers(weapon, weapon_data)
	if weapon.has_method("apply_attack_speed"):
		weapon.apply_attack_speed(player.character_data.attack_speed)

func apply_character_multipliers(weapon: Node, weapon_data: WeaponData) -> void:
	var character = player.character_data
	var global_mult = character.damage
	var type_mult = 1.0
	
	if weapon_data.weapon_type == "melee":
		type_mult = character.melee_damage
	else:
		type_mult = character.ranged_damage
	
	var total_mult = global_mult * type_mult
	
	if weapon.has_method("apply_damage_multiplier"):
		weapon.apply_damage_multiplier(total_mult)
