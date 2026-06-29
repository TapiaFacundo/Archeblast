extends Control

const ALL_ARCHETYPES = preload("res://data/characters/archetypes/all_archetypes.tres")
const CHARACTER_CARD_SCENE = preload("res://scenes/ui/CharacterCard.tscn")

@onready var character_container = $CharacterContainer
@onready var confirm_button = $HBoxContainer/ConfirmButton
@onready var back_button = $HBoxContainer/BackButton

var cards: Array = []
var selected_archetype: CharacterArchetype = null

func _ready() -> void:
	for archetype in ALL_ARCHETYPES.archetypes:
		var card = CHARACTER_CARD_SCENE.instantiate()
		character_container.add_child(card)
		card.setup(archetype.variants[0])
		card.card_selected.connect(_on_card_selected.bind(archetype))
		cards.append(card)
		card.set_selected(false)
	AudioManager.play_menu_music(preload("res://assets/audio/music/Menu.mp3"), -12.0)
	
	confirm_button.pressed.connect(_on_confirm_pressed)
	back_button.pressed.connect(_on_back_pressed)
	confirm_button.disabled = true

func _on_card_selected(selected_card, archetype) -> void:
	selected_archetype = archetype
	for card in cards:
		card.set_selected(card == selected_card)
	confirm_button.disabled = false

func _on_confirm_pressed() -> void:
	if selected_archetype == null:
		return
	GameManager.selected_archetype = selected_archetype
	get_tree().change_scene_to_file("res://scenes/ui/VariantSelect.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
