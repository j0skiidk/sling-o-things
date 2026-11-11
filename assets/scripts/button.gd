extends Area2D

@export var function : String
@export var txt : String

func _process(_delta: float) -> void:
	if txt: $MeshInstance2D/RichTextLabel.text = txt

func trigger(n: String):
	if n == "start":
		var kids = get_tree().current_scene.get_children()
		for i in range(kids.size()):
			if kids[i].is_in_group("cursor"):
				kids[i].queue_free()
		get_tree().change_scene_to_file("res://assets/scenes/world.tscn")
