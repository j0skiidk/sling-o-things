extends Area2D

@export var n : String
var spr : Sprite2D
var b_int = 0
var time = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_boon()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time += delta
	$mesh/label.text = "[font_size=12][b][wave]" + n
	
	if spr:
		spr.global_position = global_position + Vector2(0, get_sine(3, 10))
		spr.rotation_degrees = get_sine(2, 10)
		$mesh.visible = false
		$mesh/label.visible = false
	else:
		$mesh.visible = true
		$mesh/label.visible = true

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
	
	if spr: spr.queue_free()
	if Game.boon_list[b].has("img"):
		spr = Sprite2D.new()
		spr.texture = load(Game.boon_list[b]["img"])
		add_child(spr)
		spr.scale = Vector2(6, 6)
	# print(b)
	n = b

func get_sine(f := 1.0, a := 1.0):
	return sin(time * f) * a
