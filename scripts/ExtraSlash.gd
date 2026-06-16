class_name ExtraSlash
extends Node2D

@onready var pivot = $Pivot
@onready var hit_area = $Pivot/HitArea

var damage: float = 10.0
var spin_duration: float = 0.5
var spin_count: int = 1
var slash_size: float = 0.6
var hit_enemies: Array = []

func setup(p_damage: float, p_spin_duration: float, p_spin_count: int, p_size: float) -> void:
	damage = p_damage
	spin_duration = p_spin_duration
	spin_count = p_spin_count
	slash_size = p_size

func _ready() -> void:
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	pivot.scale = Vector2(slash_size, slash_size)
	start_spin()

func start_spin() -> void:
	pivot.rotation = 0.0
	var target_rotation = 0.0
	for i in spin_count:
		hit_enemies.clear()
		target_rotation += TAU
		var tween = create_tween()
		tween.tween_property(pivot, "rotation", target_rotation, spin_duration)
		await tween.finished
	queue_free()

func _on_hit_area_body_entered(body: Node2D) -> void:
	if body in hit_enemies:
		return
	if body.has_method("take_damage"):
		hit_enemies.append(body)
		body.take_damage(damage)
