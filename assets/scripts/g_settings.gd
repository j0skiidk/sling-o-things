extends Node2D

@onready var a_num = $amtNum
@onready var p_num = $picksNum
@onready var w_num = $winNum

var pf = "[font_size=24][b]"

func _process(delta: float) -> void:
	a_num.text = pf + str(Game.b_amt)
	p_num.text = pf + str(Game.b_picks)
	w_num.text = pf + str(Game.goal_pts)
