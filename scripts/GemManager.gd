extends Node

const MAX_GEMS: int = 120
const XP_GEM_SCENE = preload("res://scenes/XpGem.tscn")

func spawn_gem(gem_data: XpGemData, position: Vector2) -> void:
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
