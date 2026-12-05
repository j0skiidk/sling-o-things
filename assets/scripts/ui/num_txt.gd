extends RichTextLabel

@export var val : String
var pf = "[font_size=24]"

func _process(delta: float) -> void:
	if val == "pts": text = pf + str(Game.goal_pts)
	elif val == "amt": text = pf + str(Game.b_amt)
	elif val == "pck": text = pf + str(Game.b_picks)
