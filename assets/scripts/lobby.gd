extends Node2D
class_name Lobby

@onready var prc_txt = $ui/plrRCount
@export var plr_amt : int
@export var plrs_rdy : int

var rdy_list = []

var start_time : Timer = null

func _ready() -> void:
	Game.scene = self
	if Game.state == "playing" or "end" in Game.state:
		Music.stream = load("res://assets/sounds/sot_menu.mp3")
		Music.play()
	Game.state = "lobby"
	for i in Global.devices:
		Global.new_player(i)

func _process(_delta: float) -> void:
	# ready up area
	plr_amt = Game.get_players().size()
	prc_txt.text = "[font_size=18]" + str(plrs_rdy) + " / " + str(plr_amt) + " players ready"
	
	# start when ready
	if plrs_rdy == plr_amt:
		if start_time and start_time.is_stopped():
			start_time.start()
		elif !start_time:
			start_time = Timer.new()
			start_time.wait_time = 3.0
			start_time.one_shot = true
			add_child(start_time)
			start_time.timeout.connect(func():
				for i in Game.players:
					Game.kill_player(i)
				Game.new_scene("picker"))
	else:
		if start_time and !start_time.is_stopped():
			start_time.stop()
			
		
