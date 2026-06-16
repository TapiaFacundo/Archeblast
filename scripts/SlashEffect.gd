extends Sprite2D

const SLASH_TEXTURES = [
	preload("res://assets/sprites/weapons/CortesKatana_01.png"),
	preload("res://assets/sprites/weapons/CortesKatana_02.png"),
	preload("res://assets/sprites/weapons/CortesKatana_03.png"),
	preload("res://assets/sprites/weapons/CortesKatana_04.png")
]

const SLASH_TEXTURES_INSTAKILL = [
	preload("res://assets/sprites/weapons/CortesKatanaRojo_01.png"),
	preload("res://assets/sprites/weapons/CortesKatanaRojo_02.png"),
	preload("res://assets/sprites/weapons/CortesKatanaRojo_03.png"),
	preload("res://assets/sprites/weapons/CortesKatanaRojo_04.png")
]

var is_instakill: bool = false

func _ready() -> void:
	var textures = SLASH_TEXTURES_INSTAKILL if is_instakill else SLASH_TEXTURES
	texture = textures[randi() % textures.size()]
	rotation = randf_range(0, TAU)
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	queue_free()
