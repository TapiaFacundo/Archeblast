class_name WeaponCard
extends PanelContainer

signal card_selected(card_data: Dictionary)

var data: Dictionary = {}

func setup(p_data: Dictionary) -> void:
	data = p_data
	$VBoxContainer/WeaponName.text = p_data.weapon_name
	$VBoxContainer/WeaponDescription.text = p_data.description.replace("\\n", "\n")
	$VBoxContainer/WeaponLevel.text = "Nivel " + str(p_data.level)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			card_selected.emit(data)
