class_name LevelUpScreen
extends CanvasLayer

signal option_selected(data: Dictionary)

const WEAPON_CARD_SCENE = preload("res://scenes/ui/WeaponCard.tscn")

@onready var card_container = $CardContainer
@onready var confirm_button = $ConfirmButton

var selected_card: WeaponCard = null

func _ready() -> void:
	confirm_button.pressed.connect(_on_confirm_pressed)

func show_options(options: Array) -> void:
	get_tree().paused = true
	visible = true
	selected_card = null
	confirm_button.disabled = true
	
	for child in card_container.get_children():
		child.queue_free()
	
	for option in options:
		if option.is_empty():
			continue
		var card = WEAPON_CARD_SCENE.instantiate()
		card_container.add_child(card)
		card.setup(option)
		card.modulate = Color(0.6, 0.6, 0.6)
		card.card_pressed.connect(_on_card_pressed)

func _on_card_pressed(card: WeaponCard) -> void:
	if selected_card != null:
		selected_card.set_selected(false)
	selected_card = card
	card.set_selected(true)
	confirm_button.disabled = false

func _on_confirm_pressed() -> void:
	if selected_card == null:
		return
	var data = selected_card.data
	get_tree().paused = false
	visible = false
	option_selected.emit(data)
