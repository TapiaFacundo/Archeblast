class_name GameOver
extends CanvasLayer

func _ready() -> void:
	visible = false
	$VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)

func show_game_over() -> void:
	var kills = GameManager.enemies_killed
	var artefactos_ganados = int(kills * 0.25)
	SaveManager.add_artefactos(artefactos_ganados)
	
	$KillsLabel.text = "Enemigos derrotados: %d" % kills
	$HBoxContainer/ArtefactosLabel.text = "Artefactos ganados: %d" % artefactos_ganados
	
	get_tree().paused = true
	visible = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
