extends PickupItem

func apply_effect() -> void:
	# Protege al jugador unos segundos
	if player.has_method("activate_shield"):
		player.activate_shield()
