extends Area2D
class_name PickupItem

@onready var sprite = $Sprite2D

const LIFETIME: float = 45.0
const BLINK_START: float = 7.5
const BLINK_RATE: float = 0.2

var player: Node2D = null
var time_left: float = 0.0
var blink_timer: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player
	time_left = LIFETIME

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	time_left -= delta
	
	# Titileo en los últimos segundos
	if time_left <= BLINK_START:
		blink_timer += delta
		if blink_timer >= BLINK_RATE:
			blink_timer = 0.0
			sprite.visible = not sprite.visible
	
	# Desaparece al terminar el tiempo
	if time_left <= 0.0:
		disappear()

func _on_body_entered(body: Node2D) -> void:
	if body == player:
		collect()

func collect() -> void:
	apply_effect()
	queue_free()

func disappear() -> void:
	queue_free()

func apply_effect() -> void:
	pass

func is_blinking() -> bool:
	return time_left <= BLINK_START
