extends Area2D

@onready var scene: Lobby = get_tree().current_scene
@onready var set_box = scene.get_node("gSettings")
var plrs_inside

func _process(delta: float) -> void:
	plrs_inside = []
	for i in get_overlapping_bodies():
		if Game.get_players().has(i) and i.velocity.y < -5: 
			plrs_inside.append(i)
			if !Game.find_cursor(i.dti): 
				Global.new_cursor(i.dti)
				Game.find_cursor(i.dti).global_position = set_box.global_position
	
	if plrs_inside.size() > 0 or Game.get_cursors().size() > 0:
		set_box.modulate.a = lerp(set_box.modulate.a, 1.0, 0.25)
	else:
		set_box.modulate.a = lerp(set_box.modulate.a, 0.0, 0.25)
