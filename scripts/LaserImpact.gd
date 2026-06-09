extends GPUParticles2D

func _ready() -> void:
	finished.connect(_on_finished)
	emitting = true

func _on_finished() -> void:
	queue_free()
