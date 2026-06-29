extends AnimatedSprite2D

const EXPLOSION_SOUND = preload("res://assets/audio/sfx/Cañon.mp3")

func _ready() -> void:
	play("explode")
	AudioManager.play_sfx(EXPLOSION_SOUND, -12.0)
	await animation_finished
	queue_free()
