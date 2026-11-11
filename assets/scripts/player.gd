extends CharacterBody2D
class_name Player

@export_category("Components")
@export var profile = ""
@export var dti = ""
@export var plr_int = 0

var dt : String
var di : int

const WALK_SPEED = 350.0
const JUMP_HEIGHT = -300.0
const GRAVITY = 15.0
const WALK_DRAG = 0.15
const IDLE_DRAG = 0.25

var walk_check: float
var jump_check: bool
var aim_check: bool

var dir = 1
var move_drag = 0.15

var dmg_per = 0

var is_aiming = false
var pull_dist = 48
var vis_dist = 32
var aim_drag = 0.5
var aim_dist : float
var aim_ang : float

@onready var aim_node = $aimNode
var vis_aim
@onready var mrk_hold = $hold 
var hold_off : Vector2
var turn_off : Vector2
var mrk_aim : Marker2D
@onready var time_charge = $chargeTimer
var chrg_mult : float
@onready var ui_nam = $model/ui/name
@onready var ui_per = $model/ui/percent
@onready var scr_notif = $onScreenNotif2D
var time_death : Timer
@onready var model = $model
@onready var anim_plr : AnimationPlayer = $animPlayer
@onready var animTree : AnimationTree = $animTree

var ss_pl = preload("res://assets/scenes/slingshot.tscn")
var ss : Node2D

var bu_pl = preload("res://assets/scenes/bullet.tscn")
var bu : Node2D

var dp_pl = preload("res://assets/scenes/death_particle.tscn")
var dp : CPUParticles2D

var scene : Node

var stats
var items = []

var leg_states = {}

var in_arena = true

signal on_death

func _ready() -> void:
	# get current scene
	scene = get_tree().current_scene
	
	# live player
	Game.live_player(dti)
	
	# set the device type + index
	dt = dti.split("_")[0]
	di = int(dti.split("_")[1])
	# print("d: " + dti)
	# print("t: " + dt)
	# print("i: " + str(di))
	
	# stats
	
	# set aim visual aid nodes
	vis_aim = {
		"line" : aim_node.get_node("line"),
		"cast" : aim_node.get_node("aimCast"),
		"x" : aim_node.get_node("x")
	}
	
	# make a slingshot
	ss = ss_pl.instantiate()
	ss.plr_int = plr_int
	add_child(ss)
	
	# set color
	if model:
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://assets/shaders/player.gdshader").duplicate()
		model.material = mat
		model.material.set_shader_parameter("shift_amount", Global.plr_colors[plr_int].h * 360)
	
	# leg states
	leg_states = {
		"l": {
			"is_planted": true,
			"plant_pos": global_position + Vector2(-100, 32)
		},
		"r": {
			"is_planted": true,
			"plant_pos": global_position + Vector2(100, 32)
		},
	}
	
	# signals

func _physics_process(_delta: float) -> void:
	## PAUSE
	if Input.is_action_just_pressed("pause"):
		get_tree().paused = !get_tree().paused
	
	stats = Game.players[dti]["stats"]["p"]
	
	## GRAVITY
	if not is_on_floor():
		velocity.y += GRAVITY * stats["grav_mult"]

	## INPUTS
	# controller
	if dt == "joy":
		walk_check = Input.get_joy_axis(di, JOY_AXIS_LEFT_X)
		jump_check = Input.is_joy_button_pressed(di, Global.profile_list[profile]["joy_con"]["mjump"])
		var joy_rax = Vector2(Input.get_joy_axis(di, JOY_AXIS_RIGHT_X), Input.get_joy_axis(di, JOY_AXIS_RIGHT_Y))
		var joy_rdist = joy_rax.length()
		aim_check = joy_rdist > 0.5 and joy_rdist * (pull_dist * 1.35) >= hold_off.length()
	# keyboard
	elif dt == "kb":
		if Input.is_key_pressed(Global.profile_list[profile]["kb_con"]["mleft"]):
			walk_check = -1.0
		elif Input.is_key_pressed(Global.profile_list[profile]["kb_con"]["mright"]):
			walk_check = 1.0
		else:
			walk_check = 0.0
		jump_check = Input.is_key_pressed(Global.profile_list[profile]["kb_con"]["mjump"])
		aim_check = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

	## MOVEMENT
	# jumping
	if jump_check and is_on_floor():
		velocity.y = JUMP_HEIGHT
 	# walking
	
	if abs(walk_check) > 0.175: 
		if abs(velocity.x) < WALK_SPEED * stats["run_mult"]:
			if is_on_floor():
				velocity.x = lerpf(velocity.x, WALK_SPEED * sign(walk_check) * stats["run_mult"], move_drag)
			else:
				velocity.x = lerpf(velocity.x, WALK_SPEED * sign(walk_check) * stats["run_mult"], 0.05)
		else:
			velocity.x = lerpf(velocity.x, WALK_SPEED * sign(walk_check) * stats["run_mult"], 0.025)
		dir = sign(walk_check)
	else:
		if abs(velocity.x) < WALK_SPEED:
			if is_on_floor():
				velocity.x = lerpf(velocity.x, 0.0, move_drag)
			else:
				velocity.x = lerpf(velocity.x, 0.0, 0.05)
		else:
			velocity.x = lerpf(velocity.x, 0.0, 0.025)

	## SLINGSHOT
	# position
	if ss:
		ss.position = lerp(ss.position, hold_off, 0.5)
	# aiming
	if aim_check:
		# make the visual aid visible
		aim_node.visible = true
		# create a bullet
		if not bu:
			bu = bu_pl.instantiate()
			scene.add_child(bu)
			bu.global_position = global_position - hold_off
		# place bullet opposite of slingshot
		bu.global_position = lerp(bu.global_position, global_position - hold_off, 0.9)
		# start charge timer
		if time_charge.is_stopped() and chrg_mult < 1.0: time_charge.start(stats["time_charge"])
		# set charge %
		
		if (time_charge.wait_time - time_charge.time_left)/time_charge.wait_time > chrg_mult: 
			chrg_mult = (time_charge.wait_time - time_charge.time_left)/time_charge.wait_time
		# controller pull back
		if dt == "joy":
			if not is_aiming: is_aiming = true
			if not mrk_aim:
				mrk_aim = Marker2D.new()
				add_child(mrk_aim)
			var joy_ax = Vector2(Input.get_joy_axis(di, JOY_AXIS_RIGHT_X), Input.get_joy_axis(di, JOY_AXIS_RIGHT_Y))
			hold_off = lerp(hold_off, Vector2.LEFT.rotated(joy_ax.angle()) * pull_dist, aim_drag)
			if hold_off.length() > aim_dist: aim_dist = hold_off.length()
			aim_ang = lerp(aim_ang, hold_off.angle(), aim_drag)
		# keyboard pull back
		elif dt == "kb":
			if not mrk_aim:
				mrk_aim = Marker2D.new()
				get_tree().current_scene.add_child(mrk_aim)
				mrk_aim.global_position = get_global_mouse_position()
				if not is_aiming: is_aiming = true
			else:
				var dist = (mrk_aim.global_position - get_global_mouse_position())
				if dist.length() < pull_dist:
					hold_off = lerp(hold_off, dist, aim_drag)
				else:
					hold_off = lerp(hold_off, Vector2.RIGHT.rotated(dist.angle()) * pull_dist, aim_drag)
				aim_dist = hold_off.length()
				aim_ang = hold_off.angle()
		vis_aim["cast"].target_position = lerp(vis_aim["cast"].target_position, hold_off * 50, aim_drag)
	else:
		if mrk_aim:
			mrk_aim.queue_free()
			hold_off = Vector2(0,0)
		if is_aiming and aim_dist > 4 and chrg_mult > 0.25:
			shoot(aim_ang, aim_dist/pull_dist * chrg_mult)
			velocity += Vector2.LEFT.rotated(aim_ang) * aim_dist/pull_dist * chrg_mult * Game.players[dti]["stats"]["p"]["recoil"] * 100
			aim_ang = 0.0
			aim_dist = 0.0
			is_aiming = false
		else:
			if bu:
				bu.queue_free()
		aim_node.visible = false
		if not time_charge.is_stopped(): time_charge.stop()
		chrg_mult = 0.0

	# visual aid
	if not vis_aim["cast"].is_colliding():
		vis_aim["x"].position = hold_off * 3 * chrg_mult
		vis_aim["line"].set_point_position(1, hold_off * 3 * chrg_mult)
	else:
		vis_aim["x"].position = hold_off * 3 * chrg_mult
		vis_aim["line"].set_point_position(1, hold_off * 3 * chrg_mult)

	## ARENA
	# print(in_arena)
	if in_arena and time_death != null:
		arena_return()
		# print("player " + dti + " has retured to the arena")
	elif !in_arena and time_death == null:
		arena_fallout()
		# print("player " + dti + " is outside the arena")

	## PLAYER UI
	# set name
	if profile == "default":
		ui_nam.text = "[font_size=8]P" + str(plr_int + 1)
	else:
		ui_nam.text = "[font_size=8]" + profile
	ui_nam.modulate = Global.plr_colors[plr_int]

	#set damage%
	var p_pf : String
	if dmg_per < 25: 
		ui_per.modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif dmg_per < 50: 
		ui_per.modulate = Color(0.85, 0.425, 0.425, 1.0)
		p_pf = "[i]"
	elif dmg_per < 100: 
		ui_per.modulate = Color(0.85, 0.213, 0.213, 1.0)
		p_pf = "[wave]"
	elif dmg_per < 150: 
		ui_per.modulate = Color(0.5, 0.075, 0.075, 1.0)
		p_pf = "[b][shake]"
	else: 
		ui_per.modulate = Color(0.35, 0.052, 0.052, 1.0)
		p_pf = "[i][b][shake]"
	ui_per.text = "[font_size=12]" + p_pf + str(dmg_per) + "%"

	## ANIMATIONS
	# blend tree
	if animTree:
		var run_blend = animTree["parameters/run_blend/blend_amount"]
		var run_dir = animTree["parameters/run_dir/blend_position"]
		var jump_dir = animTree["parameters/jump_blend/jump_dir/blend_position"]
		var anim_speed = animTree["parameters/anim_speed/scale"]
		var is_jumping = false
		var jump_blend = animTree["parameters/jump_blend/blend_position"]
		
		if is_on_floor():
			animTree.set("parameters/jump_shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
			if is_jumping:
				is_jumping = false
			
			if abs(walk_check) >= .1: 
				animTree.set("parameters/run_blend/blend_amount", lerp(run_blend, 1.0, .25))
				animTree.set("parameters/anim_speed/scale", 1.5)
			else:
				animTree.set("parameters/run_blend/blend_amount", lerp(run_blend, 0.0, .25))
				animTree.set("parameters/anim_speed/scale", 1.0)
		else:
			if !is_jumping:
				animTree.set("parameters/jump_blend/blend_position", 0.0)
				animTree.set("parameters/jump_shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
				is_jumping = true
		
		if is_jumping:
			animTree.set("parameters/jump_blend/jump_dir/blend_position", lerp(jump_dir, walk_check, 0.5))
			animTree.set("parameters/jump_blend/blend_position", lerp(jump_blend, velocity.normalized().y, .25))
		
		if run_blend >= .1:
			animTree.set("parameters/run_dir/blend_position", lerp(run_dir, walk_check, 0.5))

	# face
	var face = $model/head/face
	if face:
		if is_aiming:
			face.position = lerp(face.position, (Vector2.RIGHT.rotated(hold_off.angle()) * 2) + Vector2(0,6), 0.25)
		else:
			face.position = lerp(face.position, (Vector2.RIGHT.rotated(velocity.angle()) * 2) + Vector2(0,6), 0.25)

	# slingshot
	if !is_aiming:
		hold_off.x = lerp(hold_off.x, walk_check * 24, 0.15)

	move_and_slide()

func shoot(ang, dist):
	bu.who = get_node(".")
	bu.shoot(ang, dist)
	bu = null

func on_hurt(dmg, mult):
	dmg_per += roundi(dmg * mult)

func knockback(ang, spd):
	var dir_vec = Vector2(cos(ang), sin(ang))
	var mult = dmg_per * 10 * spd
	velocity += dir_vec * mult / (stats["grav_mult"] * 2)

func arena_fallout():
	# print("P" + str(plr_int + 1) + ": \"im ded\"")
	time_death = Timer.new()
	add_child(time_death)
	time_death.name = "deathTimer"
	time_death.wait_time = stats["time_death"]
	time_death.one_shot = true
	time_death.start()
	time_death.timeout.connect(died)

func arena_return():
	for i in get_children():
		if i is Timer and i.name == "deathTimer": 
			i.paused = true
			i.queue_free()
			time_death = null
			# print("timer stopped?")

func died():
	# print("im really ded")

	# kill player
	Game.kill_player(dti)
	
	set_collision_layer_value(1, false) # make it so you can't get hitad
	modulate = Color("afafafc8") # dim the player so they know their done
	ui_per.visible = false # hide the % bc it doesn't matter anymore
