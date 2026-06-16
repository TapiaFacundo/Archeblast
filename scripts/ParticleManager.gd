extends Node

func spawn(particle_scene: PackedScene, position: Vector2) -> void:
	if particle_scene == null:
		return
	var particles = particle_scene.instantiate()
	get_tree().current_scene.add_child(particles)
	particles.global_position = position
