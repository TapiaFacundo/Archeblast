extends PickupItem

func apply_effect() -> void:
	# Atrae toda la XP hacia el jugador
	attract_all_xp()

func attract_all_xp() -> void:
	var gems = get_tree().get_nodes_in_group("xp_gems")
	for gem in gems:
		if is_instance_valid(gem) and gem.has_method("attract_to_player"):
			gem.attract_to_player(player)
