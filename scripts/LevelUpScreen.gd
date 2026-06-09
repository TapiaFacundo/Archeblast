class_name LevelUpScreen
extends CanvasLayer

signal option_selected(data: Dictionary)

const WEAPON_CARD_SCENE = preload("res://scenes/ui/WeaponCard.tscn")

@onready var card_container = $CardContainer

func show_options(options: Array) -> void:
	get_tree().paused = true
	visible = true
	
	for child in card_container.get_children():
		child.queue_free()
	
	for option in options:
		if option.is_empty():
			continue
		var card = WEAPON_CARD_SCENE.instantiate()
		card_container.add_child(card)
		card.setup(option)
		card.card_selected.connect(_on_card_selected)

func _on_card_selected(data: Dictionary) -> void:
	get_tree().paused = false
	visible = false
	option_selected.emit(data)
