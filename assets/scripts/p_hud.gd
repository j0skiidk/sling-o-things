extends Node2D

@onready var spr = $sprite

var dti : String
var plr_int : int = 0

var boons = []

func _ready() -> void:
	if spr and plr_int:
		var mat = ShaderMaterial.new()
		mat.shader = load("res://assets/shaders/player.gdshader").duplicate()
		spr.material = mat
		spr.material.set_shader_parameter("shift_amount", Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)].h * 360)
	
	for i in Game.players[dti]["boons"]:
		if Game.boon_list[i].has("img"):
			var s = Sprite2D.new()
			s.texture = load(Game.boon_list[i]["img"])
			s.scale = spr.scale*.5
			add_child(s)
			boons.append(s)

func _process(delta: float) -> void:
	var canv : CanvasLayer
	for i in get_tree().current_scene.get_children():
		if i is CanvasLayer:
			canv = i

	if canv and canv != get_node(".."): reparent(canv)

	var vp_rect = get_viewport().get_visible_rect()
	global_position = Vector2((vp_rect.size.x * .025) + (20 * plr_int) * spr.scale.x, vp_rect.size.y * .95)
	
	for i in range(boons.size()):
		boons[i].global_position = global_position - Vector2((vp_rect.size.x * .01) - ((vp_rect.size.x * .02)*(i % 2)), vp_rect.size.y * .075 + (vp_rect.size.y * .035 * (i - (i % 2) - (i/2))))
	
