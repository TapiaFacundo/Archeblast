extends PanelContainer

signal buy_pressed(weapon_data)
signal card_clicked(card)

var weapon_data: WeaponData = null
var press_position: Vector2 = Vector2.ZERO
var is_pressing: bool = false
const TAP_THRESHOLD: float = 10.0

func _ready() -> void:
	gui_input.connect(_on_gui_input)
	$VBoxContainer/BuyButton.pressed.connect(_on_buy_pressed)
	$VBoxContainer/BuyButton.visible = false

func setup(p_weapon_data: WeaponData) -> void:
	weapon_data = p_weapon_data
	$VBoxContainer/WeaponIcon.texture = weapon_data.icon
	$VBoxContainer/WeaponName.text = weapon_data.weapon_name
	
	if weapon_data.weapon_type == "melee":
		$VBoxContainer/WeaponType.text = "Cuerpo a cuerpo"
	else:
		$VBoxContainer/WeaponType.text = "A distancia"
	
	$VBoxContainer/PriceContainer/PriceLabel.text = str(weapon_data.price)
	
	update_state()

func update_state() -> void:
	if SaveManager.is_weapon_unlocked(weapon_data.weapon_id):
		$VBoxContainer/PriceContainer/PriceLabel.text = "Comprada"
		$VBoxContainer/PriceContainer/ArtefactoIcon.visible = false
		$VBoxContainer/BuyButton.visible = false
		modulate = Color(0.6, 0.6, 0.6)
	else:
		modulate = Color.WHITE

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			# El dedo toca: guardamos la posición inicial
			press_position = event.global_position
			is_pressing = true
		else:
			# El dedo suelta: medimos cuánto se movió
			if is_pressing:
				is_pressing = false
				var distance = event.global_position.distance_to(press_position)
				if distance < TAP_THRESHOLD:
					# Fue un tap (no se movió): selecciona el panel
					if not SaveManager.is_weapon_unlocked(weapon_data.weapon_id):
						card_clicked.emit(self)
				# Si se movió más que el umbral, fue un drag (scroll), no hace nada

func show_buy_button() -> void:
	if SaveManager.is_weapon_unlocked(weapon_data.weapon_id):
		return
	$VBoxContainer/BuyButton.visible = true
	# El botón se desactiva si no hay suficientes Artefactos
	$VBoxContainer/BuyButton.disabled = SaveManager.get_artefactos() < weapon_data.price
	$VBoxContainer/Control.visible = false

func hide_buy_button() -> void:
	$VBoxContainer/BuyButton.visible = false
	$VBoxContainer/Control.visible = true

func _on_buy_pressed() -> void:
	buy_pressed.emit(weapon_data)
