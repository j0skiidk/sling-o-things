extends Area2D

func on_hit():
	position = Vector2(randf_range(-280, 280), randf_range(-152, 112))
