extends Area2D

@export var n : String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_boon()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	get_node("MeshInstance2D/RichTextLabel").text = "[font_size=12][b][wave]" + n

func trigger(dti: String):
	var e = Game.boon_list[n]
	if e.has("max"):
		var b_cnt = 0
		for i in Game.players[dti]["boons"]:
			if i == n:
				b_cnt += 1
		if b_cnt + 1 > e["max"]:
			print("you can't go over " + str(e["max"]) + " \"" + n + "\"s")
			return
	Game.add_boon(dti, n)
	new_boon()
	var curs : Cursor
	for i in get_tree().current_scene.get_children():
		if i is Cursor:
			curs = i
	
	if curs.b_picks > 1:
		curs.b_picks -= 1
	else:
		Game.plrs_dead.erase(dti)
		curs.queue_free()
		# print("killed cursor " + n)

func new_boon():
	var b
	var boon_pick = randi_range(0, Game.boon_list.size() - 1)
	var x = 0
	for i in Game.boon_list:
		if x == boon_pick:
			b = i
		x += 1
		
		
	# print(b)
	n = b
