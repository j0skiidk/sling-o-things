extends Node2D

func _ready() -> void:
	Game.state = "main"
	Music.stream = load("res://assets/sounds/sot_menu.mp3")
	Music.play()
