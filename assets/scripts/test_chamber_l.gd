extends Node2D

var hue = 0

func _process(delta: float) -> void:
	hue += 0.25
	if hue > 360: hue = 0
	
	var mat = ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/player.gdshader").duplicate()
	material = mat
	material.set_shader_parameter("shift_amount", hue)
