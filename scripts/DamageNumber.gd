extends Node2D

@onready var label = $Label

var float_speed: float = 40.0
var lifetime: float = 0.6

func setup(amount: float) -> void:
	label.text = str(int(round(amount)))

func _ready() -> void:
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _process(delta: float) -> void:
	position.y -= float_speed * delta
	modulate.a -= (1.0 / lifetime) * delta
