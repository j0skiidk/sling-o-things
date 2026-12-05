extends Area2D

@export var function : String
@export var txt : String
var last_trig : String

var t_list = {
	"test": func(): print("hello world"),
	"lobby": func(): 
		Game.reset_game()
		Game.new_scene("lobby"),
	"start": func(): Game.new_scene("match"),
	"menu": func(): 
		Game.reset_game()
		Game.new_scene("menu"),
	"unpause": func(): Game.unpause(Game.paused_by),
	"quit": func(): get_tree().quit(),
	"byebye" : func(): 
		for i in Game.get_cursors():
			if i.dti == last_trig:
				i.queue_free(),
	"ba+": func(): if Game.b_amt < 10: Game.b_amt += 1,
	"ba-": func(): if Game.b_amt > 2: Game.b_amt -= 1,
	"bp+": func(): Game.b_picks += 1,
	"bp-": func(): if Game.b_picks > 1: Game.b_picks -= 1,
	"gp+": func(): Game.goal_pts += 1,
	"gp-": func(): if Game.goal_pts > 2: Game.goal_pts -= 1,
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
	last_trig = n
	if get_tree().paused: get_tree().paused = false
	if t_list.has(function): t_list[function].call()

func to_lobby():
	var kids = get_tree().current_scene.get_children()
	for i in range(kids.size()):
		if kids[i].is_in_group("cursor"):
			kids[i].queue_free()
	get_tree().change_scene_to_file("res://assets/scenes/lobby.tscn")
