extends Node2D

var b_pl = preload("res://assets/scenes/boon.tscn")
var boons = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.scene = self
	Game.state = "picking"
	Music.stream = load("res://assets/sounds/sot_menu.mp3")
	Music.play()
	
	var bgs = [load("res://assets/sprites/bg_doodles.png"), load("res://assets/sprites/bg_stripes.png")]
	$bgPLX/bg.texture = bgs[randi_range(0, bgs.size() - 1)]
	
	var p = 0
	if Game.winner:
		for i in Game.players:
			if i == Game.winner:
				$bgPLX/bg.modulate = Global.plr_colors[p % (Global.plr_colors.size() - 1)]
			p += 1
	
	for i in Game.plrs_dead:
		Global.new_cursor(i)
		# print("game added cursor \"" + i + "\"")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func make_boons():
	var amt = Game.b_amt
	
	for i in range(amt):
		var b : Boon = b_pl.instantiate()
		b.b_int = i
		add_child(b)
