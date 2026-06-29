class_name WeaponCard
extends PanelContainer

signal card_pressed(card: WeaponCard)

var data: Dictionary = {}
var press_started_inside: bool = false
var base_scale: Vector2 = Vector2.ONE

func setup(p_data: Dictionary) -> void:
	data = p_data
	$VBoxContainer/WeaponName.text = p_data.weapon_name
	$VBoxContainer/WeaponDescription.text = p_data.description.replace("\\n", "\n")
	
	if p_data.type == "heal":
		$VBoxContainer/WeaponLevel.visible = false
		$VBoxContainer/HealIcon.visible = true
		$VBoxContainer/WeaponIcon.visible = false
		$VBoxContainer/WeaponName.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))
	elif p_data.type == "artefactos":
		$VBoxContainer/WeaponLevel.visible = false
		$VBoxContainer/HealIcon.visible = false
		$VBoxContainer/WeaponIcon.visible = false
		$VBoxContainer/ArtefactoIcon.visible = true
		$VBoxContainer/WeaponName.add_theme_color_override("font_color", Color(0.4, 0.7, 1.0))
	else:
		$VBoxContainer/WeaponLevel.visible = true
		$VBoxContainer/HealIcon.visible = false
		$VBoxContainer/WeaponIcon.visible = true
		$VBoxContainer/WeaponIcon.texture = p_data.icon
		$VBoxContainer/WeaponLevel.text = "Nivel " + str(p_data.level)
		$VBoxContainer/WeaponName.add_theme_color_override("font_color", Color.WHITE)
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			press_started_inside = true
		elif press_started_inside:
			press_started_inside = false
			card_pressed.emit(self)

func set_selected(selected: bool) -> void:
	if selected:
		modulate = Color.WHITE
	else:
		modulate = Color(0.6, 0.6, 0.6)
