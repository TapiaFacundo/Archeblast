extends Node

const MAX_GEMS: int = 150
const HEALTH_DROP_CHANCE: float = 0.003
const XP_GEM_SCENE = preload("res://scenes/XpGem.tscn")
const HEALTH_DROP_SCENE = preload("res://scenes/HealthDrop.tscn")
const MAP_MIN = Vector2(0, 0)
const MAP_MAX = Vector2(2400, 1200)

func spawn_gem(gem_data: XpGemData, position: Vector2) -> void:
	# Asegura que la gema esté dentro de los límites del mapa
	position.x = clamp(position.x, MAP_MIN.x, MAP_MAX.x)
	position.y = clamp(position.y, MAP_MIN.y, MAP_MAX.y)
	
	var gems = get_tree().get_nodes_in_group("xp_gems")
	
	if gems.size() < MAX_GEMS:
		_create_gem_deferred.call_deferred(gem_data, position)
	else:
		var nearest = find_nearest_gem(gems, position)
		if nearest != null:
			nearest.add_value(gem_data.xp_value)

func _create_gem_deferred(gem_data: XpGemData, position: Vector2) -> void:
	var gem = XP_GEM_SCENE.instantiate()
	get_tree().current_scene.add_child(gem)
	gem.global_position = position
	gem.setup(gem_data)

func find_nearest_gem(gems: Array, position: Vector2) -> Node:
	var nearest = null
	var min_dist = INF
	for gem in gems:
		var dist = position.distance_to(gem.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = gem
	return nearest

func try_spawn_health(position: Vector2) -> void:
	if randf() < HEALTH_DROP_CHANCE:
		position.x = clamp(position.x, MAP_MIN.x, MAP_MAX.x)
		position.y = clamp(position.y, MAP_MIN.y, MAP_MAX.y)
		_create_health_deferred.call_deferred(position)

func _create_health_deferred(position: Vector2) -> void:
	var drop = HEALTH_DROP_SCENE.instantiate()
	get_tree().current_scene.add_child(drop)
	drop.global_position = position
