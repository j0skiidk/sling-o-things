extends Area2D

@export var function : String
@export var txt : String

var t_list = {
	"test": func(): print("hello world"),
	"lobby": func(): get_tree().change_scene_to_file("res://assets/scenes/lobby.tscn"),
	"start": func(): get_tree().change_scene_to_file("res://assets/scenes/world.tscn"),
	"unpause": func(): Game.unpause(Game.paused_by),
	"quit": func(): get_tree().quit(),
}

func _ready() -> void:
	var col = $collision
	var new_col = CollisionShape2D.new()
	var sh = RectangleShape2D.new()
	sh.size = $control.size
	new_col.shape = sh
	
	col.queue_free()
	add_child(new_col)

func _process(_delta: float) -> void:
	# print(name, " ", monitorable, " ", collision_layer, " ", $collision.disabled, " ", $collision.shape)
	
	if txt: $control/label.text = txt
	
	# print(get_overlapping_areas())

func trigger(n: String):
	if t_list.has(function): t_list[function].call()

func to_lobby():
	var kids = get_tree().current_scene.get_children()
	for i in range(kids.size()):
		if kids[i].is_in_group("cursor"):
			kids[i].queue_free()
	get_tree().change_scene_to_file("res://assets/scenes/lobby.tscn")
