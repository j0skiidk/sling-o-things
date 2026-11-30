extends Area2D

@export var trigger: String
var hit_dti : String

var t_list = {
	"play": {
		"img": "res://assets/sprites/btn-icons/btn_play.png",
		"func": func(): get_tree().change_scene_to_file("res://assets/scenes/world.tscn")
	},
	"settings": {
		
	}
}
func _ready() -> void:
	var col = $collision
	var new_col = CollisionShape2D.new()
	var sh = RectangleShape2D.new()
	sh.size = $control.size
	new_col.shape = sh
	
	col.queue_free()
	add_child(new_col)

func _process(delta: float) -> void:
	if trigger and t_list.has(trigger):
		if t_list[trigger].has("img") and t_list[trigger]["img"] != "":
			$control/sprite.texture = load(t_list[trigger]["img"])

func on_hit(dti: String):
	hit_dti = dti
	if t_list.has(trigger) and t_list[trigger].has("func"):
		t_list[trigger]["func"].call()
