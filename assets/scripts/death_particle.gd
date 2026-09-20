extends CPUParticles2D

var cam : Camera2D

func _ready() -> void:
	for i in get_tree().current_scene.get_children():
		if i is Camera2D:
			cam = i

func splodey():
	if cam:
		if global_position.x > (cam.global_position.x + (576.0/2.0)):
			global_position.x = cam.global_position.x + (576.0/2.0)
		elif global_position.x < (cam.global_position.x - (576.0/2.0)):
			global_position.x = cam.global_position.x - (576.0/2.0)
		
		if global_position.y > (cam.global_position.y + (324.0/2.0)):
			global_position.y = cam.global_position.y + (324.0/2.0)
		elif global_position.y < (cam.global_position.y - (324.0/2.0)):
			global_position.y = cam.global_position.y - (324.0/2.0)
		
		direction = (cam.global_position - global_position).normalized()
		

	emitting = true

func _on_finished() -> void:
	queue_free()
