extends CanvasLayer

@onready var base = $Base
@onready var stick = $Stick

var max_radius: float = 72.0
var touch_index: int = -1
var direction: Vector2 = Vector2.ZERO
var is_active: bool = false

func _ready() -> void:
	base.visible = false
	stick.visible = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not is_active:
			activate(event.position, event.index)
		elif not event.pressed and event.index == touch_index:
			deactivate()
	elif event is InputEventScreenDrag and event.index == touch_index:
		update_stick(event.position)

func activate(pos: Vector2, index: int) -> void:
	is_active = true
	touch_index = index
	base.global_position = pos
	stick.global_position = pos
	base.visible = true
	stick.visible = true

func deactivate() -> void:
	is_active = false
	touch_index = -1
	direction = Vector2.ZERO
	base.visible = false
	stick.visible = false

func update_stick(pos: Vector2) -> void:
	var offset = pos - base.global_position
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius
	stick.global_position = base.global_position + offset
	direction = offset / max_radius

func get_direction() -> Vector2:
	return direction

func reset() -> void:
	deactivate()
