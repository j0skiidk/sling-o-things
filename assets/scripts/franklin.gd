extends RigidBody2D

## NOTES:
# franklin is a basic flying enemy
# he floats around you for a bit
# than charges at you bouncing into whatever

@onready var scene = get_tree().current_scene
@onready var sprite = $mesh # change when you get ACTUAL sprite

const MAX_SPEED = 75.0
const GRAVITY = 15.0

var spd = MAX_SPEED
var state = "hover"
var hover_amt = 16.0
var hover_off : Vector2
@onready var cast_move = $moveCast
@onready var time_dive = $diveTimer

var target : Node2D
var target_pos : Vector2
var attack_pos : Vector2
var hit_off : Vector2
var dir : float

var hp = 3.0

func _physics_process(_delta: float) -> void:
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
	# hovering
	var v = (target_pos - global_position)
	var v_d = v.length()
	var v_n = v.normalized()
	if state == "h":
		hover_off = Vector2(randf_range(-hover_amt, hover_amt), randf_range(-hover_amt, hover_amt))
		if v_d < 4:
			cast_move.target_position = position + hover_off
			if not cast_move.is_colliding(): target_pos = global_position + hover_off
	linear_velocity = lerp(linear_velocity, v_n * MAX_SPEED, 0.1)
	# charging
	if target:
		target_pos = target.global_position + hit_off
	if time_dive.time_left > time_dive.wait_time - 1:
		attack_pos = target_pos
	
	## ANIMATION
	sprite.rotation_degrees = lerp(sprite.rotation_degrees, (15.0 * v_n.x) + (15 * v_n.y * sign(v_n.x)), 0.015)
	
	## DEATH
	if hp <= 0:
		queue_free()

func on_hit(dmg, _who):
	if dmg: hp -= dmg
	if hit_off: linear_velocity *= -.5 


func _on_dive_timer_timeout() -> void:
	var v = (attack_pos - global_position)
	var v_n = v.normalized()
	apply_central_impulse(v_n * MAX_SPEED * 15)
