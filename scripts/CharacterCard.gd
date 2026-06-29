class_name CharacterCard
extends PanelContainer

signal card_selected(card: CharacterCard)

var is_selected: bool = false

const STANDARD_SPEED: float = 100.0
const STANDARD_ATTACK_SPEED: float = 1.0
const STANDARD_DAMAGE: float = 1.0

var character_data: CharacterData = null
var is_locked: bool = false

func setup(p_character: CharacterData) -> void:
	character_data = p_character
	
	# Nombre
	$VBoxContainer/CharacterName.text = p_character.character_name
	
	# Sprite (animación idle)
	if p_character.sprite_frames != null:
			$VBoxContainer/SpriteHolder/CharacterSprite.sprite_frames = p_character.sprite_frames
			$VBoxContainer/SpriteHolder/CharacterSprite.play("idle")
	
	# Vida (número directo)
	$VBoxContainer/HealthStat.text = "Vida: " + str(p_character.max_health)
	
	# Velocidad (porcentaje)
	set_stat_label($VBoxContainer/SpeedStat, "Velocidad", p_character.speed, STANDARD_SPEED)
	
	# Velocidad de ataque (porcentaje)
	set_stat_label($VBoxContainer/AttackSpeedStat, "Vel. ataque", p_character.attack_speed, STANDARD_ATTACK_SPEED)
	
	# Daño melee (global × melee, porcentaje)
	var melee_total = p_character.damage * p_character.melee_damage
	set_stat_label($VBoxContainer/MeleeDamageStat, "Daño melee", melee_total, STANDARD_DAMAGE)
	
	# Daño distancia (global × ranged, porcentaje)
	var ranged_total = p_character.damage * p_character.ranged_damage
	set_stat_label($VBoxContainer/RangedDamageStat, "Daño dist.", ranged_total, STANDARD_DAMAGE)
	
	# Arma inicial
# Arma inicial
	if p_character.initial_weapon != null:
		$VBoxContainer/WeaponIcon.texture = p_character.initial_weapon.icon

func set_stat_label(label: Label, stat_name: String, value: float, standard: float) -> void:
	var percent = int(round((value / standard - 1.0) * 100.0))
	
	var text = stat_name + ": "
	if percent > 0:
		text += "+" + str(percent) + "%"
		label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))
	elif percent < 0:
		text += str(percent) + "%"
		label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	else:
		text += "0%"
		label.add_theme_color_override("font_color", Color.WHITE)
	
	label.text = text

func _gui_input(event: InputEvent) -> void:
	if is_locked:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		card_selected.emit(self)

func set_selected(selected: bool) -> void:
	if is_locked:
		return
	is_selected = selected
	if selected:
		modulate = Color.WHITE
	else:
		modulate = Color(0.6, 0.6, 0.6)

func set_locked() -> void:
	is_locked = true
	$LockIcon.visible = true
	modulate = Color(0.4, 0.4, 0.4)
