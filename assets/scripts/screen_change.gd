extends Control

@export var dir = "enter"
@export var next = ""

var pl = {
	"lobby" : "res://assets/scenes/roots/lobby.tscn",
	"menu" : "res://assets/scenes/roots/main.tscn",
	"match" : "res://assets/scenes/roots/world.tscn",
	"picker" : "res://assets/scenes/roots/item_picker.tscn",
}

func _ready() -> void:
	if dir == "enter": global_position = get_viewport().get_visible_rect().size * Vector2(-.5, .5)
	elif dir == "exit": global_position = get_viewport().get_visible_rect().size/2

func _process(delta: float) -> void:
	
	if dir == "enter": 
		global_position.x += 1500 * delta
		if global_position.x > get_viewport().get_visible_rect().size.x/2:
			if next and pl.has(next):
				get_tree().change_scene_to_file(pl[next])
	elif dir == "exit": 
		global_position.x += 2500 * delta
		if global_position.x > get_viewport().get_visible_rect().size.x * 1.5:
			queue_free()
