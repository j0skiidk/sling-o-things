extends Area2D

@onready var scene: Lobby = get_tree().current_scene
var plrs_inside

func _process(delta: float) -> void:
	plrs_inside = []
	for i in get_overlapping_bodies():
		if Game.get_players().has(i): plrs_inside.append(i)
		
	
	if scene.plrs_rdy != plrs_inside.size(): scene.plrs_rdy = plrs_inside.size()
