extends Node2D

@onready var t_wait : Timer = $waitTimer

var dti
var orbs = []

var vp_rect

func _ready() -> void:
	t_wait.timeout.connect(make_orbs)
	vp_rect = get_viewport().get_visible_rect()
	global_position = Vector2(vp_rect.size.x/2, (vp_rect.size.y * .75))

func _process(delta: float) -> void:
	
	vp_rect = get_viewport().get_visible_rect()
	var vp_size = vp_rect.size * Vector2(min(0.8, Game.players.size()/10.0), min(0.8, (Game.goal_pts + 1)/10.0))
	var center_pos = Vector2(vp_rect.size.x/2, (vp_rect.size.y/2) + vp_size.y/2)
	
	if Game.players.size() > 1:
		global_position = global_position.lerp(center_pos + Vector2(-vp_size.x/2 + (vp_size.x / (Game.players.size() - 1) * Game.find_player(dti).plr_int), 0.0), 0.25)
	else:
		global_position = global_position.lerp(center_pos, 0.25)
	
	for i in range(orbs.size()):
		orbs[i].global_position = orbs[i].global_position.lerp(global_position + Vector2(0, -(vp_size.y / Game.goal_pts * (i + 1))), 0.1)
		orbs[i].scale = orbs[i].scale.lerp(Vector2(3.0, 3.0), 0.1)

func make_orbs():
	var pts = Game.players[dti]["points"]
	
	for i in range(pts):
		var s = Sprite2D.new()
		if i == Game.goal_pts - 1:
			s.texture = load("res://assets/sprites/crown.png")
		else:
			s.texture = load("res://assets/sprites/pellet.png")
			s.modulate = Global.plr_colors[Game.find_player(dti).plr_int % (Global.plr_colors.size() - 1)]
		s.scale = Vector2.ZERO
		add_child(s)
		orbs.append(s)
