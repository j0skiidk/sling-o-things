extends Node2D

@onready var spr = $sprite

var plr_int : int

func _ready() -> void:
	if spr and plr_int:
		var mat = ShaderMaterial.new()
		mat.shader = load("res://assets/shaders/player.gdshader").duplicate()
		spr.material = mat
		spr.material.set_shader_parameter("shift_amount", Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)].h * 360)
