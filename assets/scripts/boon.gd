extends Area2D
class_name Boon

@export var n : String
var spr : Sprite2D
var b_int = 0
var time = 0.0
var tt_pl = preload("res://assets/scenes/tooltip.tscn")
var tt : Control
var is_touching = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_boon()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time += delta
	$mesh/label.text = "[font_size=12][b][wave]" + n
	
	if spr:
		spr.global_position = global_position + Vector2(0, get_sine(3 + (b_int * 0.5), 10))
		spr.rotation_degrees = get_sine(2 + (b_int * 0.5), 10)
		$mesh.visible = false
		$mesh/label.visible = false
	else:
		$mesh.visible = true
		$mesh/label.visible = true
	
	var vp_rect = get_viewport().get_visible_rect()
	var vp_size = vp_rect.size * min(((Game.b_amt + 1)/10.0), 0.8)
	if b_int != null: 
		global_position.x = lerp(global_position.x, -vp_size.x/2 + (vp_size.x / (Game.b_amt - 1) * b_int), 0.35)
	
	is_touching = false
	for i in get_overlapping_areas():
		if i.get_node("..") is Cursor:
			is_touching = true
	
	if is_touching and !tt:
		tt = tt_pl.instantiate()
		
		get_tree().current_scene.add_child(tt)
		tt.global_position = global_position
		
		if tt:
			var e = Game.boon_list[n]
			print(e)
			if Game.boon_list[n].has("name"): tt.t_txt = Game.boon_list[n]["name"]
			if Game.boon_list[n].has("desc"): tt.d_txt = Game.boon_list[n]["desc"]
			tt.st = e["stats"]
	elif !is_touching and tt:
		tt.modulate.a = lerp(tt.modulate.a, 0.0, 0.1)
		if tt.modulate.a < 1:
			tt.queue_free()
	
	if tt:
		tt.global_position.y = lerp(tt.global_position.y, global_position.y + 88, 0.35)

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
	
	if tt: tt.queue_free()
	if spr: spr.queue_free()
	if Game.boon_list[b].has("img"):
		spr = Sprite2D.new()
		spr.texture = load(Game.boon_list[b]["img"])
		add_child(spr)
		spr.scale = Vector2(6, 6)
		
		var mat = ShaderMaterial.new()
		mat.shader = load("res://assets/shaders/outline.gdshader").duplicate()
		spr.material = mat
	# print(b)
	n = b

func get_sine(f := 1.0, a := 1.0):
	return sin(time * f) * a
