extends CanvasLayer

signal resume_pressed
signal settings_pressed
signal menu_pressed

func _ready() -> void:
	hide()
	$Panel/VBoxContainer/ResumeButton.pressed.connect(_on_resume_pressed)
	$Panel/VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$Panel/VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)

func show_pause() -> void:
	show()

func hide_pause() -> void:
	hide()

func _on_resume_pressed() -> void:
	resume_pressed.emit()

func _on_settings_pressed() -> void:
	settings_pressed.emit()

func _on_menu_pressed() -> void:
	menu_pressed.emit()
