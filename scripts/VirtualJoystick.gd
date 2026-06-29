extends CanvasLayer

@onready var base = $Base
@onready var stick = $Stick

var max_radius: float = 40.0
var touch_index: int = -1
var direction: Vector2 = Vector2.ZERO
var is_active: bool = false

var is_fixed: bool = false
var is_right_side: bool = false
var fixed_position_left: Vector2 = Vector2(130, 420)
var fixed_position_right: Vector2 = Vector2(830, 420)
var fixed_position: Vector2 = Vector2.ZERO
var activation_radius: float = 100.0

func _ready() -> void:
	add_to_group("joystick")
	load_joystick_mode()
	if is_fixed:
		setup_fixed_mode()
	else:
		base.visible = false
		stick.visible = false

func load_joystick_mode() -> void:
	is_fixed = SaveManager.get_joystick_fixed()
	is_right_side = SaveManager.get_joystick_right_side()

func setup_fixed_mode() -> void:
	# Elige la posición según el lado
	if is_right_side:
		fixed_position = fixed_position_right
	else:
		fixed_position = fixed_position_left
	
	base.global_position = fixed_position
	stick.global_position = fixed_position
	base.visible = true
	stick.visible = true

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not is_active:
			if is_fixed:
				# En modo fijo, solo activa si tocás cerca de la base
				if event.position.distance_to(fixed_position) <= activation_radius:
					activate(event.position, event.index)
			else:
				activate(event.position, event.index)
		elif not event.pressed and event.index == touch_index:
			deactivate()
	elif event is InputEventScreenDrag and event.index == touch_index:
		update_stick(event.position)

func activate(pos: Vector2, index: int) -> void:
	is_active = true
	touch_index = index
	if not is_fixed:
		# En dinámico, la base aparece donde tocás
		base.global_position = pos
		stick.global_position = pos
		base.visible = true
		stick.visible = true
	# En fijo, la base ya está en su posición (no se mueve)

func deactivate() -> void:
	is_active = false
	touch_index = -1
	direction = Vector2.ZERO
	if is_fixed:
		# En fijo, la base queda visible y el stick vuelve al centro
		stick.global_position = fixed_position
	else:
		base.visible = false
		stick.visible = false

func update_stick(pos: Vector2) -> void:
	var stick_offset = pos - base.global_position
	if stick_offset.length() > max_radius:
		stick_offset = stick_offset.normalized() * max_radius
	stick.global_position = base.global_position + stick_offset
	direction = stick_offset.normalized()

func get_direction() -> Vector2:
	return direction

func reset() -> void:
	deactivate()

func reload_config() -> void:
	load_joystick_mode()
	if is_fixed:
		setup_fixed_mode()
	else:
		# Volver a dinámico: ocultar y resetear
		deactivate()
