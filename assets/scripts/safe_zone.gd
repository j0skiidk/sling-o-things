extends Area2D

@onready var world = get_tree().current_scene

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	var col = get_overlapping_bodies()
	
	for i : Player in Game.get_players():
		i.in_arena = col.has(i)
