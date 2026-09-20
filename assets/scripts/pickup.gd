extends Area2D

var type : String # the name of the pickup

var plrs = []

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	# check if there are any players touching
	if plrs.size() > 0: modulate = Color(0.717, 0.653, 0.355, 1.0)
	else: modulate = Color(1.0, 1.0, 1.0, 1.0)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"): plrs.append(body)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"): plrs.erase(body)
