extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.state = "picking"
	for i in Game.plrs_dead:
		Global.new_cursor(i)
		# print("game added cursor \"" + i + "\"")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
