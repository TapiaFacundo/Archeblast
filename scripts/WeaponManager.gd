class_name WeaponManager
extends Node

var player: Node2D

func setup(p_player: Node2D) -> void:
	player = p_player

func equip_weapon(weapon_scene: PackedScene) -> void:
	var weapon = weapon_scene.instantiate()
	add_child(weapon)
	weapon.setup(player)
