extends Control

const ACHIEVEMENT_ENTRY = preload("res://scenes/ui/AchievementEntry.tscn")

func _ready() -> void:
	$BackButton.pressed.connect(_on_back_pressed)
	populate_achievements()

func populate_achievements() -> void:
	var container = $ScrollContainer/VBoxContainer
	for id in AchievementManager.achievements.keys():
		var achievement = AchievementManager.achievements[id]
		var entry = ACHIEVEMENT_ENTRY.instantiate()
		container.add_child(entry)
		var completed = SaveManager.is_achievement_completed(id)
		entry.setup(achievement["name"], achievement["reward"], completed)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
