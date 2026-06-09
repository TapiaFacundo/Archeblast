extends Sprite2D

const SLASH_TEXTURES = [
	preload("res://assets/sprites/weapons/CortesKatana_01.png"),
	preload("res://assets/sprites/weapons/CortesKatana_02.png"),
	preload("res://assets/sprites/weapons/CortesKatana_03.png"),
	preload("res://assets/sprites/weapons/CortesKatana_04.png")
]

func _ready() -> void:
	texture = SLASH_TEXTURES[randi() % SLASH_TEXTURES.size()]
	rotation = randf_range(0, TAU)
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	queue_free()
