extends CharacterBody2D

## NOTES:
# richard is a basic running enemy
# works kinda like them moles from mario
# very slippery but very fast

@onready var scene = get_tree().current_scene

const MAX_SPEED = 300.0
const GRAVITY = 15.0
var acceleration = 50.0

var target : Node2D
var hit_off : Vector2
var dir : float

var hp = 3.0

func _physics_process(_delta: float) -> void:
	## GRAVITY
	if not is_on_floor():
		velocity.y += GRAVITY
	
	## MOVEMENT
	# search for target
	var players = get_tree().get_nodes_in_group("player")
	# no players, no target
	if players.is_empty():
		target = null
		return
	# find closest player
	var closest_dist := INF
	var closest_plr : Node2D
	for i in players:
		var d = (i.global_position - global_position).length()
		if d < closest_dist:
			closest_dist = d
			closest_plr = i
		# set target
		target = closest_plr
	
	# running
	if target:
		var d = sign(target.global_position.x - global_position.x)
		if d != 0:
			dir = d
			velocity.x = lerp(velocity.x, MAX_SPEED * dir, 0.05)
		else:
			velocity.x = lerp(velocity.x, 0.0, 0.05)
	
	# death
	if hp <= 0:
		queue_free()
	
	move_and_slide()

func on_hit(dmg, _who):
	if dmg: hp -= dmg
	if hit_off: velocity = Vector2(velocity.x * -.5, -100)
