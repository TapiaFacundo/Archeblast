extends Node2D

const ITEM_SCENES = [
	preload("res://scenes/Magnet.tscn"),
	preload("res://scenes/Shield.tscn")
]

@onready var spawn_timer = $SpawnTimer

const SPAWN_INTERVAL: float = 60.0
const MAP_MIN = Vector2(40, 40)
const MAP_MAX = Vector2(2360, 1160)

var player: Node2D = null
var current_item: Node2D = null
var arrow: Node2D = null
var arrow_blink_timer: float = 0.0

func setup(p_player: Node2D, p_arrow: Node2D) -> void:
	player = p_player
	arrow = p_arrow
	spawn_timer.wait_time = SPAWN_INTERVAL
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()
	arrow.visible = false

func _process(_delta: float) -> void:
	if current_item == null or not is_instance_valid(current_item):
		arrow.visible = false
		return
	
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var half_w = visible_size.x / 2.0
	var half_h = visible_size.y / 2.0
	
	var item_pos = current_item.global_position
	
	var on_screen = abs(item_pos.x - cam_center.x) <= half_w and abs(item_pos.y - cam_center.y) <= half_h
	
	if on_screen:
		arrow.visible = false
		return
	
	update_arrow(item_pos)

func update_arrow(item_pos: Vector2) -> void:
	var screen_size = get_viewport_rect().size
	var screen_center = screen_size / 2.0
	
	var direction = (item_pos - player.global_position).normalized()
	arrow.rotation = direction.angle()
	
	var margin = 60.0
	var max_x = (screen_size.x / 2.0) - margin
	var max_y = (screen_size.y / 2.0) - margin
	
	var arrow_offset = direction * 1000.0
	arrow_offset.x = clamp(arrow_offset.x, -max_x, max_x)
	arrow_offset.y = clamp(arrow_offset.y, -max_y, max_y)
	
	arrow.position = screen_center + arrow_offset
	
	if current_item.has_method("is_blinking") and current_item.is_blinking():
		arrow_blink_timer += get_process_delta_time()
		if arrow_blink_timer >= 0.2:
			arrow_blink_timer = 0.0
			arrow.visible = not arrow.visible
	else:
		arrow.visible = true

func _on_spawn_timer_timeout() -> void:
	if current_item == null or not is_instance_valid(current_item):
		spawn_item()

func spawn_item() -> void:
	if ITEM_SCENES.is_empty():
		return
	
	var item_scene = ITEM_SCENES[randi() % ITEM_SCENES.size()]
	var item = item_scene.instantiate()
	get_tree().current_scene.add_child(item)
	item.global_position = get_spawn_position()
	item.setup(player)
	current_item = item

func get_spawn_position() -> Vector2:
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var half_w = visible_size.x / 2.0
	var half_h = visible_size.y / 2.0
	
	for attempt in 30:
		var x = pick_edge_biased(MAP_MIN.x, MAP_MAX.x)
		var y = pick_edge_biased(MAP_MIN.y, MAP_MAX.y)
		var pos = Vector2(x, y)
		
		var off_screen = abs(pos.x - cam_center.x) > half_w or abs(pos.y - cam_center.y) > half_h
		if off_screen:
			return pos
	
	return Vector2(MAP_MIN.x + 50, MAP_MIN.y + 50)

func pick_edge_biased(min_val: float, max_val: float) -> float:
	
	var t = randf()
	
	if randf() < 0.5:
		t = t * t  
	else:
		t = 1.0 - (1.0 - t) * (1.0 - t) 
	return lerp(min_val, max_val, t)
