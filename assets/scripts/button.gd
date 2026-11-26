extends Area2D

@export var function : String
@export var txt : String

func _ready() -> void:
	var col = $collision
	var new_col = CollisionShape2D.new()
	var sh = RectangleShape2D.new()
	sh.size = $MeshInstance2D.mesh.size
	new_col.shape = sh
	
	col.queue_free()
	add_child(new_col)

func _process(_delta: float) -> void:
	# print(name, " ", monitorable, " ", collision_layer, " ", $collision.disabled, " ", $collision.shape)
	
	if txt: $MeshInstance2D/RichTextLabel.text = txt
	
	# print(get_overlapping_areas())

func trigger(n: String):
	if n == "test": print("hello world")
	elif n == "play":
		var kids = get_tree().current_scene.get_children()
		for i in range(kids.size()):
			if kids[i].is_in_group("cursor"):
				kids[i].queue_free()
		get_tree().change_scene_to_file("res://assets/scenes/lobby.tscn")
	elif n == "start":
		get_tree().change_scene_to_file("res://assets/scenes/world.tscn")
	elif n == "unpause":
		Game.unpause(Game.paused_by)
