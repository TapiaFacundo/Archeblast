class_name HUD
extends CanvasLayer

@export var full_heart_texture: Texture2D
@export var empty_heart_texture: Texture2D

func setup(max_health: int, max_xp: int) -> void:
	var xp_bar = $XpBar
	xp_bar.max_value = max_xp
	xp_bar.value = 0
	update_hearts(max_health, max_health)
	$XpBar/LevelLabel.text = "Lvl 01"

func update_hearts(current_health: int, max_health: int) -> void:
	for child in $HeartContainer.get_children():
		child.queue_free()
	for i in max_health:
		var heart = TextureRect.new()
		if i < current_health:
			heart.texture = full_heart_texture
		else:
			heart.texture = empty_heart_texture
		heart.custom_minimum_size = Vector2(32, 32)
		$HeartContainer.add_child(heart)

func update_xp(current_xp: int, max_xp: int, current_level: int) -> void:
	$XpBar.max_value = max_xp
	$XpBar.value = current_xp
	$XpBar/LevelLabel.text = "Lvl %02d" % current_level

var elapsed_time: float = 0.0

func _process(delta: float) -> void:
	elapsed_time += delta
	var total_seconds = int(elapsed_time)
	@warning_ignore("integer_division")
	var minutes = total_seconds / 60
	var seconds = total_seconds % 60
	$TimeLabel.text = "%02d:%02d" % [minutes, seconds]
