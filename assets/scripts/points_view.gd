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
	var center_pos = Vector2(vp_rect.size.x/2, (vp_rect.size.y * .75))
	
	global_position = global_position.lerp(center_pos + Vector2(-(vp_rect.size.x * .05 * Game.players.size() / 2) + (vp_rect.size.x * .1 * Game.find_player(dti).plr_int), 0.0), 0.25)
	
	for i in range(orbs.size()):
		orbs[i].global_position = orbs[i].global_position.lerp(global_position + Vector2(0, -(vp_rect.size.y * .5)/(Game.goal_pts) * (i + 1)), 0.1)
		orbs[i].scale = orbs[i].scale.lerp(Vector2(3.0, 3.0), 0.1)

func make_orbs():
	var pts = Game.players[dti]["points"]
	
	for i in range(pts):
		var s = Sprite2D.new()
		if i == Game.goal_pts - 1:
			s.texture = load("res://assets/sprites/crown.png")
		else:
			s.texture = load("res://assets/sprites/pellet.png")
			s.modulate = Global.plr_colors[Game.find_player(dti).plr_int]
		s.scale = Vector2.ZERO
		add_child(s)
		orbs.append(s)
