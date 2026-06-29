class_name HealthDrop
extends Area2D

const PICKUP_SOUND = preload("res://assets/audio/sfx/Curación.mp3")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if body.has_node("HealthComponent"):
			body.get_node("HealthComponent").heal(1)
		AudioManager.play_sfx(PICKUP_SOUND, -10.0)
		queue_free()
