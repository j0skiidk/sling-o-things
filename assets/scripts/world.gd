extends Node2D

var bgs = [
	preload("res://assets/scenes/backgrounds/backyard.tscn"), 
	preload("res://assets/scenes/backgrounds/test_chamber_d.tscn"), 
	preload("res://assets/scenes/backgrounds/test_chamber_l.tscn"),
	]

func _ready() -> void:
	Game.scene = self
	Game.state = "playing"
	Music.stream = load("res://assets/sounds/sot_battle-music.mp3")
	Music.play()

	# set the stage
	var bg = bgs[randi_range(0, bgs.size() - 1)].instantiate()
	add_child(bg)
	bg.z_index = -1

	# spawn players
	for i in Global.devices:
		Global.new_player(i)

func _process(_delta: float) -> void:
	if Game.state == "ending": Music.pitch_scale = lerp(Music.pitch_scale, 0.0, 0.025)
