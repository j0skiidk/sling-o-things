extends Camera2D
class_name Cam2D

@onready var scene = get_tree().current_scene

var on_state = ["playing", "lobby"]

var plrs = []
var alv_pos = Vector2(0, -192)
var avg_pos = Vector2(0, -192)

func _ready() -> void:
	global_position = avg_pos

func _process(_delta: float) -> void:
	if on_state.has(Game.state) and Game.plrs_alive.size() > 0:
		plrs = Game.get_players()
		
		if avg_pos:
			global_position.x = lerp(global_position.x, avg_pos.x, 0.05)
	
	if Game.state == "ending":
		zoom = lerp(zoom, Vector2(2, 2), 0.1)
		
		if alv_pos and plrs.size() > 1:
			global_position = lerp(global_position, alv_pos + Vector2(0, -32), 0.1)
		elif avg_pos and plrs.size() == 1:
			global_position = lerp(global_position, avg_pos + Vector2(0, -32), 0.1)
	
	if plrs.size() > 0:
		var all := Vector2.ZERO
		var alv := Vector2.ZERO
		for i : Player in plrs:
			all += i.global_position
			if Game.plrs_alive.has(i.dti):
				alv += i.global_position
			
		avg_pos = all/plrs.size()
		alv_pos = alv/Game.plrs_alive.size()
