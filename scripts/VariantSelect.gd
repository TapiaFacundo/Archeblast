extends Control

const CHARACTER_CARD_SCENE = preload("res://scenes/ui/CharacterCard.tscn")

@onready var character_container = $CharacterContainer
@onready var confirm_button = $HBoxContainer/ConfirmButton
@onready var back_button = $HBoxContainer/BackButton

var cards: Array = []
var selected_variant: CharacterData = null

func _ready() -> void:
	var archetype = GameManager.selected_archetype
	if archetype == null:
		get_tree().change_scene_to_file("res://scenes/ui/CharacterSelect.tscn")
		return
	
	for variant in archetype.variants:
		var card = CHARACTER_CARD_SCENE.instantiate()
		character_container.add_child(card)
		card.setup(variant)
		
		var is_unlocked = variant.is_starter or SaveManager.is_skin_unlocked(variant.skin_id)
		if is_unlocked:
			card.card_selected.connect(_on_card_selected.bind(variant))
			card.set_selected(false)
		else:
			card.set_locked()
		
		cards.append(card)
	
	confirm_button.pressed.connect(_on_confirm_pressed)
	back_button.pressed.connect(_on_back_pressed)
	confirm_button.disabled = true
	AudioManager.play_menu_music(preload("res://assets/audio/music/Menu.mp3"), -12.0)

func _on_card_selected(selected_card, variant) -> void:
	selected_variant = variant
	for card in cards:
		card.set_selected(card == selected_card)
	confirm_button.disabled = false

func _on_confirm_pressed() -> void:
	if selected_variant == null:
		return
	GameManager.selected_character = selected_variant
	get_tree().change_scene_to_file("res://scenes/World.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/CharacterSelect.tscn")
