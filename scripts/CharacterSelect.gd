extends Control

const ALL_CHARACTERS = preload("res://data/characters/all_characters.tres")

@onready var character_container = $CharacterContainer

func _ready() -> void:
	for character in ALL_CHARACTERS.characters:
		var button = Button.new()
		button.text = character.character_name
		button.custom_minimum_size = Vector2(150, 80)
		button.pressed.connect(_on_character_selected.bind(character))
		character_container.add_child(button)

func _on_character_selected(character: CharacterData) -> void:
	GameManager.selected_character = character
	get_tree().change_scene_to_file("res://scenes/World.tscn")
