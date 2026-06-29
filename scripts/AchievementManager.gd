extends Node

# Cada logro: id -> { "reward": cantidad de Crono-Cristales, "name": nombre legible }
var achievements: Dictionary = {
	# Supervivencia
	"survive_30": { "reward": 30, "name": "Sobrevivir 30 minutos" },
	"survive_cavernicola": { "reward": 10, "name": "Sobrevivir 15 min con el Cavernícola" },
	"survive_pirata": { "reward": 10, "name": "Sobrevivir 15 min con el Pirata" },
	"survive_ninja": { "reward": 10, "name": "Sobrevivir 15 min con el Ninja" },
	"survive_caballero": { "reward": 10, "name": "Sobrevivir 15 min con el Caballero" },
	"survive_cyborg": { "reward": 10, "name": "Sobrevivir 15 min con el Cyborg" },
	
	# Armas - maxear a nivel 8
	"max_cannon": { "reward": 10, "name": "Mejorar el Cañón al nivel 8" },
	"max_club": { "reward": 10, "name": "Mejorar el Garrote al nivel 8" },
	"max_katana": { "reward": 10, "name": "Mejorar la Katana al nivel 8" },
	"max_laser": { "reward": 10, "name": "Mejorar el Láser al nivel 8" },
	"max_sword": { "reward": 10, "name": "Mejorar la Espada al nivel 8" },
	"max_spear": { "reward": 10, "name": "Mejorar la Lanza al nivel 8" },
	"max_shuriken": { "reward": 10, "name": "Mejorar el Shuriken al nivel 8" },
	"max_torch": { "reward": 10, "name": "Mejorar la Antorcha al nivel 8" },
	"max_bomb": { "reward": 10, "name": "Mejorar la Bomba al nivel 8" },
	"max_hack": { "reward": 10, "name": "Mejorar el Hackeo al nivel 8" },
	"max_shotgun": { "reward": 10, "name": "Mejorar la Escopeta al nivel 8" },
	"max_scroll": { "reward": 10, "name": "Mejorar el Pergamino al nivel 8" },
	"max_bow": { "reward": 10, "name": "Mejorar el Arco al nivel 8" },
	"max_boulder": { "reward": 10, "name": "Mejorar la Roca al nivel 8" },
	"max_parrot": { "reward": 10, "name": "Mejorar el Loro al nivel 8" },
	
	# Armas - evolucionar (nivel 5)
	"evolve_cannon": { "reward": 5, "name": "Hacer evolucionar el Cañón" },
	"evolve_club": { "reward": 5, "name": "Hacer evolucionar el Garrote" },
	"evolve_katana": { "reward": 5, "name": "Hacer evolucionar la Katana" },
	"evolve_laser": { "reward": 5, "name": "Hacer evolucionar el Láser" },
	"evolve_sword": { "reward": 5, "name": "Hacer evolucionar la Espada" },
	"evolve_spear": { "reward": 5, "name": "Hacer evolucionar la Lanza" },
	"evolve_shuriken": { "reward": 5, "name": "Hacer evolucionar el Shuriken" },
	"evolve_torch": { "reward": 5, "name": "Hacer evolucionar la Antorcha" },
	"evolve_bomb": { "reward": 5, "name": "Hacer evolucionar la Bomba" },
	"evolve_hack": { "reward": 5, "name": "Hacer evolucionar el Hackeo" },
	"evolve_shotgun": { "reward": 5, "name": "Hacer evolucionar la Escopeta" },
	"evolve_scroll": { "reward": 5, "name": "Hacer evolucionar el Pergamino" },
	"evolve_bow": { "reward": 5, "name": "Hacer evolucionar el Arco" },
	"evolve_boulder": { "reward": 5, "name": "Hacer evolucionar la Roca" },
	"evolve_parrot": { "reward": 5, "name": "Hacer evolucionar el Loro" },
	
	# Desbloqueo de armas por arquetipo
	"unlock_ninja": { "reward": 10, "name": "Desbloquear todas las armas del Ninja" },
	"unlock_cavernicola": { "reward": 10, "name": "Desbloquear todas las armas del Cavernícola" },
	"unlock_cyborg": { "reward": 10, "name": "Desbloquear todas las armas del Cyborg" },
	"unlock_pirata": { "reward": 10, "name": "Desbloquear todas las armas del Pirata" },
	"unlock_caballero": { "reward": 10, "name": "Desbloquear todas las armas del Caballero" }
}

func unlock_achievement(id: String) -> void:
	if not achievements.has(id):
		push_error("AchievementManager: logro desconocido '%s'" % id)
		return
	
	if SaveManager.is_achievement_completed(id):
		return
	
	SaveManager.complete_achievement(id)
	var reward = achievements[id]["reward"]
	SaveManager.add_crono_cristales(reward)
