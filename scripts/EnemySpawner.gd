class_name EnemySpawner
extends Node2D

@export var factions: Array[Faction] = []
@export var faction_duration: float = 180.0
@export var health_increase_per_faction: float = 0.2

var player: Node2D
var elapsed_time: float = 0.0
var spawn_accumulator: float = 0.0
var current_faction_index: int = 0
var health_multiplier: float = 1.0
var faction_timer: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player

func _process(delta: float) -> void:
	if player == null or factions.is_empty():
		return
	
	elapsed_time += delta
	faction_timer += delta
	
	if faction_timer >= faction_duration:
		faction_timer = 0.0
		advance_faction()
	
	spawn_accumulator += get_current_frequency() * delta
	while spawn_accumulator >= 1.0:
		spawn_accumulator -= 1.0
		spawn_enemy()

func advance_faction() -> void:
	current_faction_index = (current_faction_index + 1) % factions.size()
	health_multiplier += health_increase_per_faction

func get_current_frequency() -> float:
	var minutes = elapsed_time / 60.0
	return 0.75 + (minutes * 0.25)

func get_current_faction() -> Faction:
	return factions[current_faction_index]

func get_available_entries() -> Array:
	var available = []
	for entry in get_current_faction().spawn_entries:
		if faction_timer >= entry.unlock_time:
			available.append(entry)
	return available

func pick_weighted(entries: Array) -> EnemySpawnEntry:
	var total = 0.0
	for e in entries:
		total += e.spawn_weight
	var r = randf() * total
	var cumulative = 0.0
	for e in entries:
		cumulative += e.spawn_weight
		if r <= cumulative:
			return e
	return entries[0]

func spawn_enemy() -> void:
	var available = get_available_entries()
	if available.is_empty():
		return
	var entry = pick_weighted(available)
	var enemy = entry.enemy_scene.instantiate()
	enemy.global_position = get_spawn_position()
	get_parent().get_node("Enemies").add_child(enemy)
	enemy.setup(entry.enemy_data, player, health_multiplier)

func get_spawn_position() -> Vector2:
	var camera = player.get_node("Camera2D")
	var cam_center = camera.get_screen_center_position()
	var visible_size = get_viewport_rect().size / camera.zoom
	var half_w = visible_size.x / 2.0
	var half_h = visible_size.y / 2.0
	var margin = 80.0
	
	var side = randi() % 4
	match side:
		0: return Vector2(cam_center.x + randf_range(-half_w, half_w), cam_center.y - half_h - margin)
		1: return Vector2(cam_center.x + randf_range(-half_w, half_w), cam_center.y + half_h + margin)
		2: return Vector2(cam_center.x - half_w - margin, cam_center.y + randf_range(-half_h, half_h))
		3: return Vector2(cam_center.x + half_w + margin, cam_center.y + randf_range(-half_h, half_h))
	
	return Vector2.ZERO
