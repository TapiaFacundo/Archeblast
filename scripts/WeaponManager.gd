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
