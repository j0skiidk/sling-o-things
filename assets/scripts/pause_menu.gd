extends Node2D

@onready var anim_plr = $AnimationPlayer

func bye_bye():
	anim_plr.play("disappear")

func _qf():
	queue_free()
