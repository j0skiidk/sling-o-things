extends ColorRect

func _process(_delta: float) -> void:
	if Game.state == "endpts":
		color.a = lerp(color.a, 0.65, 0.05)
