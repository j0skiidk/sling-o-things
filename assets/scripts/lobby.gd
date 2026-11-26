extends Node2D

func _ready() -> void:
	Game.state = "lobby"
	for i in Global.devices:
		Global.new_player(i)
