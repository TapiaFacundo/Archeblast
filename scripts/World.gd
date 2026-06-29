extends Node2D

@onready var player = $Player
@onready var enemy_spawner = $EnemySpawner
@onready var pause_screen = $PauseScreen
@onready var pause_button = $HUD/PauseButton
@onready var item_spawner = $ItemSpawner

var elapsed_time: float = 0.0
var achievement_15min_given: bool = false
var achievement_30min_given: bool = false

func _ready() -> void:
	enemy_spawner.setup(player)
	item_spawner.setup(player, $HUD/ItemArrow)
	AudioManager.start_playlist()
	pause_button.pressed.connect(_on_pause_pressed)
	pause_screen.resume_pressed.connect(_on_resume_pressed)
	pause_screen.settings_pressed.connect(_on_settings_pressed)
	pause_screen.menu_pressed.connect(_on_menu_pressed)
	GameManager.reset_kill_count()

func _process(delta: float) -> void:
	elapsed_time += delta
	
	if not achievement_15min_given and elapsed_time >= 900.0:
		achievement_15min_given = true
		var archetype_id = GameManager.selected_archetype.archetype_id
		AchievementManager.unlock_achievement("survive_" + archetype_id)
	
	if not achievement_30min_given and elapsed_time >= 1800.0:
		achievement_30min_given = true
		AchievementManager.unlock_achievement("survive_30")

func _on_pause_pressed() -> void:
	get_tree().paused = true
	$VirtualJoystick.reset()
	pause_screen.show_pause()

func _on_resume_pressed() -> void:
	get_tree().paused = false
	pause_screen.hide_pause()

func _on_settings_pressed() -> void:
	$SettingsPanel.show_settings()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
