extends CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	$Panel/VBoxContainer/MusicSlider.value = SaveManager.get_music_volume()
	$Panel/VBoxContainer/SFXSlider.value = SaveManager.get_sfx_volume()
	
	$Panel/VBoxContainer/MusicSlider.value_changed.connect(_on_music_changed)
	$Panel/VBoxContainer/SFXSlider.value_changed.connect(_on_sfx_changed)
	$Panel/VBoxContainer/CloseButton.pressed.connect(_on_close_pressed)
	
	# Joystick
	$Panel/VBoxContainer/JoystickFixedCheck.button_pressed = SaveManager.get_joystick_fixed()
	$Panel/VBoxContainer/JoystickSideCheck.button_pressed = SaveManager.get_joystick_right_side()
	$Panel/VBoxContainer/JoystickFixedCheck.toggled.connect(_on_joystick_fixed_toggled)
	$Panel/VBoxContainer/JoystickSideCheck.toggled.connect(_on_joystick_side_toggled)
	update_side_check_visibility()
	
	$Panel/VBoxContainer/DamageNumbersCheck.button_pressed = SaveManager.get_damage_numbers()
	$Panel/VBoxContainer/DamageNumbersCheck.toggled.connect(_on_damage_numbers_toggled)
	
	hide()

func show_settings() -> void:
	$Panel/VBoxContainer/MusicSlider.value = SaveManager.get_music_volume()
	$Panel/VBoxContainer/SFXSlider.value = SaveManager.get_sfx_volume()
	$Panel/VBoxContainer/JoystickFixedCheck.button_pressed = SaveManager.get_joystick_fixed()
	$Panel/VBoxContainer/JoystickSideCheck.button_pressed = SaveManager.get_joystick_right_side()
	$Panel/VBoxContainer/DamageNumbersCheck.button_pressed = SaveManager.get_damage_numbers()
	update_side_check_visibility()
	show()

func _on_music_changed(value: float) -> void:
	AudioManager.set_music_volume(value)
	SaveManager.set_music_volume(value)

func _on_sfx_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	SaveManager.set_sfx_volume(value)

func _on_joystick_fixed_toggled(pressed: bool) -> void:
	SaveManager.set_joystick_fixed(pressed)
	update_side_check_visibility()
	update_joystick_if_active()

func _on_joystick_side_toggled(pressed: bool) -> void:
	SaveManager.set_joystick_right_side(pressed)
	update_joystick_if_active()

func update_side_check_visibility() -> void:
	$Panel/VBoxContainer/JoystickSideCheck.visible = $Panel/VBoxContainer/JoystickFixedCheck.button_pressed

func update_joystick_if_active() -> void:
	var joysticks = get_tree().get_nodes_in_group("joystick")
	for joystick in joysticks:
		joystick.reload_config()

func _on_damage_numbers_toggled(pressed: bool) -> void:
	SaveManager.set_damage_numbers(pressed)

func _on_close_pressed() -> void:
	hide()
