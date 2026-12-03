extends Node2D

func _ready() -> void:
	if Game: Game.state = "main"
	Music.stream = load("res://assets/sounds/sot_menu.mp3")
	Music.play()
