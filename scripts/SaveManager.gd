extends Node

const SAVE_PATH = "user://savegame.json"

var data: Dictionary = {
	"artefactos": 0,
	"crono_cristales": 0,
	"unlocked_weapons": [],
	"unlocked_skins": [],
	"completed_achievements": [],
	"music_volume": 1.0,
	"sfx_volume": 1.0,
	"joystick_fixed": false,
	"joystick_right_side": false,
	"damage_numbers": false
}

func _ready() -> void:
	load_game()

func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: no se pudo abrir el archivo para guardar")
		return
	var json_string = JSON.stringify(data)
	file.store_string(json_string)
	file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("SaveManager: no se pudo abrir el archivo para cargar")
		return
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	if parse_result != OK:
		push_error("SaveManager: error al parsear el guardado")
		return
	
	var loaded = json.data
	if typeof(loaded) == TYPE_DICTIONARY:
		for key in data.keys():
			if loaded.has(key):
				data[key] = loaded[key]

# --- Currencies ---

func add_artefactos(amount: int) -> void:
	data["artefactos"] += amount
	save_game()

func spend_artefactos(amount: int) -> bool:
	if data["artefactos"] >= amount:
		data["artefactos"] -= amount
		save_game()
		return true
	return false

func get_artefactos() -> int:
	return data["artefactos"]

func add_crono_cristales(amount: int) -> void:
	data["crono_cristales"] += amount
	save_game()

func spend_crono_cristales(amount: int) -> bool:
	if data["crono_cristales"] >= amount:
		data["crono_cristales"] -= amount
		save_game()
		return true
	return false

func get_crono_cristales() -> int:
	return data["crono_cristales"]

# --- Armas ---

func unlock_weapon(weapon_id: String) -> void:
	if not data["unlocked_weapons"].has(weapon_id):
		data["unlocked_weapons"].append(weapon_id)
		save_game()

func is_weapon_unlocked(weapon_id: String) -> bool:
	return data["unlocked_weapons"].has(weapon_id)

# --- Skins ---

func unlock_skin(skin_id: String) -> void:
	if not data["unlocked_skins"].has(skin_id):
		data["unlocked_skins"].append(skin_id)
		save_game()

func is_skin_unlocked(skin_id: String) -> bool:
	return data["unlocked_skins"].has(skin_id)

# --- Logros ---

func complete_achievement(achievement_id: String) -> void:
	if not data["completed_achievements"].has(achievement_id):
		data["completed_achievements"].append(achievement_id)
		save_game()

func is_achievement_completed(achievement_id: String) -> bool:
	return data["completed_achievements"].has(achievement_id)

func set_music_volume(value: float) -> void:
	data["music_volume"] = value
	save_game()

func get_music_volume() -> float:
	return data["music_volume"]

func set_sfx_volume(value: float) -> void:
	data["sfx_volume"] = value
	save_game()

func get_sfx_volume() -> float:
	return data["sfx_volume"]

func set_joystick_fixed(value: bool) -> void:
	data["joystick_fixed"] = value
	save_game()

func get_joystick_fixed() -> bool:
	return data["joystick_fixed"]

func set_joystick_right_side(value: bool) -> void:
	data["joystick_right_side"] = value
	save_game()

func get_joystick_right_side() -> bool:
	return data["joystick_right_side"]

func set_damage_numbers(value: bool) -> void:
	data["damage_numbers"] = value
	save_game()

func get_damage_numbers() -> bool:
	return data["damage_numbers"]
