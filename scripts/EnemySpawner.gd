class_name EnemySpawner
extends Node2D

@export var factions: Array[Faction] = []
@export var health_increase_per_minute: float = 0.4
@export var endgame_health_increase_per_minute: float = 0.6
@export var base_spawn_frequency: float = 1.5
@export var spawn_frequency_per_minute: float = 0.5
@export var max_spawn_frequency: float = 15.0

var player: Node2D
var elapsed_time: float = 0.0
var spawn_accumulator: float = 0.0
var health_multiplier: float = 1.0

var current_faction_index: int = 0
var current_phase_index: int = 0
var phase_timer: float = 0.0

func setup(p_player: Node2D) -> void:
	player = p_player

func _process(delta: float) -> void:
	if player == null or factions.is_empty():
		return
	
	elapsed_time += delta
	update_health_multiplier()
	
	advance_phase(delta)
	
	var phase = get_current_phase()
	if phase == null:
		return
	
	spawn_accumulator += get_current_spawn_frequency() * delta
	while spawn_accumulator >= 1.0:
		spawn_accumulator -= 1.0
		spawn_enemy(phase)

func update_health_multiplier() -> void:
	var minutes = elapsed_time / 60.0
	
	if minutes <= 15.0:
		health_multiplier = 1.0 + (minutes * health_increase_per_minute)
	else:
		var base = 1.0 + (15.0 * health_increase_per_minute)
		var extra_minutes = minutes - 15.0
		health_multiplier = base + (extra_minutes * endgame_health_increase_per_minute)

func advance_phase(delta: float) -> void:
	phase_timer += delta
	var phase = get_current_phase()
	if phase == null:
		return
	
	if phase_timer >= phase.duration:
		phase_timer = 0.0
		current_phase_index += 1
		
		if current_phase_index >= get_current_faction().phases.size():
			current_phase_index = 0
			current_faction_index = (current_faction_index + 1) % factions.size()

func get_current_faction() -> Faction:
	return factions[current_faction_index]

func get_current_phase() -> SpawnPhase:
	var faction = get_current_faction()
	if faction.phases.is_empty():
		return null
	if current_phase_index >= faction.phases.size():
		return null
	return faction.phases[current_phase_index]

func get_current_spawn_frequency() -> float:
	var minutes = elapsed_time / 60.0
	var frequency = base_spawn_frequency + (minutes * spawn_frequency_per_minute)
	return min(frequency, max_spawn_frequency)

func spawn_enemy(phase: SpawnPhase) -> void:
	if phase.spawn_entries.is_empty():
		return
	var entry = pick_weighted(phase.spawn_entries)
	var group_size = entry.enemy_data.spawn_group_size
	var base_position = get_spawn_position()
	
	for i in group_size:
		var enemy = entry.enemy_scene.instantiate()
		enemy.global_position = base_position + get_group_offset(group_size)
		get_parent().get_node("Enemies").add_child(enemy)
		enemy.setup(entry.enemy_data, player, health_multiplier)

func get_group_offset(group_size: int) -> Vector2:
	if group_size <= 1:
		return Vector2.ZERO
	var spread = 40.0
	return Vector2(randf_range(-spread, spread), randf_range(-spread, spread))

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
