extends Area2D

@export var type : String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_boon()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	get_node("MeshInstance2D/RichTextLabel").text = "[font_size=12][b][wave]" + type

func trigger(n: String):
	Game.add_boon(n, type)
	new_boon()
	Game.plrs_dead.erase(n)
	for i in get_tree().current_scene.get_children():
		if i is Cursor:
			if i.dti == n: i.queue_free()
			print("killed cursor " + n)

func new_boon():
	var b
	var boon_pick = randi_range(0, Game.boon_list.size() - 1)
	var x = 0
	for i in Game.boon_list:
		if x == boon_pick:
			b = i
		x += 1
		
		
	# print(b)
	type = b
