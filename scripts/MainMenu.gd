extends Control

func _ready() -> void:
	$VBoxContainer/PlayButton.pressed.connect(_on_play_pressed)
	$VBoxContainer/ShopButton.pressed.connect(_on_shop_pressed)
	$VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$VBoxContainer/ExitButton.pressed.connect(_on_exit_pressed)
	$VBoxContainer/AchievementsButton.pressed.connect(_on_achievements_pressed)
	AudioManager.play_menu_music(preload("res://assets/audio/music/Menu.mp3"), -12.0)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/CharacterSelect.tscn")

func _on_shop_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/Shop.tscn")

func _on_settings_pressed() -> void:
	$SettingsPanel.show_settings()

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_achievements_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/AchievementsScreen.tscn")
