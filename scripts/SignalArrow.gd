extends Sprite2D

var speed: float = 800.0

func _physics_process(delta: float) -> void:
	global_position.y -= speed * delta

	var camera = get_viewport().get_camera_2d()
	if camera:
		var cam_center = camera.get_screen_center_position()
		var visible_size = get_viewport_rect().size / camera.zoom
		if global_position.y < cam_center.y - visible_size.y / 2.0 - 50:
			queue_free()
