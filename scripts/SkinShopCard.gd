extends PanelContainer

signal buy_pressed(skin_data)
signal card_clicked(card)

var skin_data: CharacterData = null
var press_position: Vector2 = Vector2.ZERO
var is_pressing: bool = false
const TAP_THRESHOLD: float = 10.0

func _ready() -> void:
	gui_input.connect(_on_gui_input)
	$VBoxContainer/BuyButton.pressed.connect(_on_buy_pressed)
	$VBoxContainer/BuyButton.visible = false

func setup(p_skin_data: CharacterData) -> void:
	skin_data = p_skin_data
	$VBoxContainer/SkinName.text = skin_data.character_name
	
	if skin_data.sprite_frames != null:
		$VBoxContainer/SpriteHolder/SkinSprite.sprite_frames = skin_data.sprite_frames
		$VBoxContainer/SpriteHolder/SkinSprite.play("idle")
	
	$VBoxContainer/PriceContainer/PriceLabel.text = str(skin_data.price)
	
	update_state()

func update_state() -> void:
	if SaveManager.is_skin_unlocked(skin_data.skin_id):
		$VBoxContainer/PriceContainer/PriceLabel.text = "Comprada"
		$VBoxContainer/PriceContainer/CristalIcon.visible = false
		$VBoxContainer/BuyButton.visible = false
		modulate = Color(0.6, 0.6, 0.6)
	else:
		modulate = Color.WHITE

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			press_position = event.global_position
			is_pressing = true
		else:
			if is_pressing:
				is_pressing = false
				var distance = event.global_position.distance_to(press_position)
				if distance < TAP_THRESHOLD:
					if not SaveManager.is_skin_unlocked(skin_data.skin_id):
						card_clicked.emit(self)

func show_buy_button() -> void:
	if SaveManager.is_skin_unlocked(skin_data.skin_id):
		return
	$VBoxContainer/BuyButton.visible = true
	$VBoxContainer/BuyButton.disabled = SaveManager.get_crono_cristales() < skin_data.price
	$VBoxContainer/Control.visible = false

func hide_buy_button() -> void:
	$VBoxContainer/BuyButton.visible = false
	$VBoxContainer/Control.visible = true

func is_buy_visible() -> bool:
	return $VBoxContainer/BuyButton.visible

func _on_buy_pressed() -> void:
	buy_pressed.emit(skin_data)
