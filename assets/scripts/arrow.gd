extends Node2D

@onready var spr = $sprite

var plr : Player
var dti : String
var plr_int : int

func _ready() -> void:
	if spr and plr_int:
		var mat = ShaderMaterial.new()
		mat.shader = load("res://assets/shaders/player.gdshader").duplicate()
		spr.material = mat
		spr.material.set_shader_parameter("shift_amount", Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)].h * 360)

func _process(delta: float) -> void:
	var c : Cam2D
	for i in get_tree().current_scene.get_children():
		if i is Cam2D:
			c = i
	
	if dti:
		rotation = global_position.angle_to_point(Game.find_player(dti).global_position)
		var on_scr : VisibleOnScreenNotifier2D = plr.get_node("onScreen")
		if on_scr: 
			visible = !on_scr.is_on_screen()
			if c:
				var vp_rect = get_viewport().get_visible_rect()
				global_position = Game.find_player(dti).global_position.clamp(c.get_screen_center_position() - vp_rect.size/1.75, c.get_screen_center_position() + vp_rect.size/1.75)
