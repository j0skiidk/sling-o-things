extends CharacterBody2D
class_name Player

@export_category("Components")
@export var profile = ""
@export var dti = ""
@export var plr_int = 0

var dt : String
var di : int

const WALK_SPEED = 350.0
const JUMP_HEIGHT = -400.0
const GRAVITY = 15.0
const WALK_DRAG = 0.15
const IDLE_DRAG = 0.25

var can_move = true
var walk_check: float
var jump_check: bool
var aim_check: bool

var dir = 1
var move_drag = 0.15

var dmg_per: int = 0
var dmg_tick = {}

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
var time_death : Timer
@onready var model = $model
@onready var anim_plr : AnimationPlayer = $animPlayer
@onready var animTree : AnimationTree = $animTree
var cam : Camera2D
@onready var inp_delay = $inputDelay

var ss_pl = preload("res://assets/scenes/slingshot.tscn")
var ss : Node2D

var bu_pl = preload("res://assets/scenes/bullet.tscn")
var bu : Node2D

var dp_pl = preload("res://assets/scenes/death_particle.tscn")
var dp : CPUParticles2D

var ar_pl = preload("res://assets/scenes/arrow.tscn")
var ar : Node2D

var ph_pl = preload("res://assets/scenes/p_hud.tscn")
var ph : Node2D

var scene : Node

var stats
var items = []
var fx = []

var leg_states = {}

var in_arena = true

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
		"x" : aim_node.get_node("x"),
		"mline" : null,
		"mx" : null,
	}
	
	# make a slingshot
	ss = ss_pl.instantiate()
	ss.plr_int = plr_int
	add_child(ss)
	
	# make an arrow
	ar = ar_pl.instantiate()
	ar.dti = dti
	ar.plr_int = plr_int
	ar.plr = self
	get_tree().current_scene.add_child(ar)
	
	# make the HUD
	ph = ph_pl.instantiate()
	ph.dti = dti
	ph.plr_int = plr_int
	add_child(ph)
	
	# set color
	if model:
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://assets/shaders/player.gdshader").duplicate()
		model.material = mat
		model.material.set_shader_parameter("shift_amount", Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)].h * 360)
	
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
	
	# canvas layer
	for i in scene.get_children():
		if i is Cam2D:
			cam = i

func _physics_process(_delta: float) -> void:
	## PAUSE
	if Game.state == "playing":
		if dt == "joy":
			if Input.is_joy_button_pressed(di, Global.profile_list["ui"]["joy"]["pause"]):
				Game.pause(dti)
		elif dt == "kb":
			if Input.is_key_pressed(Global.profile_list["ui"]["kb"]["pause"]):
				Game.pause(dti)
	
	if Game.state == "lobby":
		if dt == "joy" and Input.is_joy_button_pressed(di, Global.profile_list["ui"]["joy"]["back"]):
			Game.remove_player(dti)
	
	stats = Game.players[dti]["stats"]["p"]
	
	## SIZE
	if stats.has("p_size") and stats["p_size"] != 1.0:
		scale = Vector2(stats["p_size"], stats["p_size"])

	## GRAVITY
	if not is_on_floor():
		velocity.y += GRAVITY * stats["grav_mult"]
	
	if can_move and !Game.find_cursor(dti):
		if inp_delay.is_stopped():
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
				velocity.y = JUMP_HEIGHT * stats["jump_mult"]

				SFX.play_sound(
					"res://assets/sounds/whoosh-jump.mp3", 
					randf_range(0.75, 1.25) / stats["p_size"], 
					false)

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
	else:
		velocity.x = lerpf(velocity.x, 0.0, move_drag)
		walk_check = 0.0
		inp_delay.stop()
		inp_delay.start()

	## SLINGSHOT
	# position
	if ss:
		ss.position = lerp(ss.position, hold_off, 0.5)
	# aiming
	
	
	if aim_check:
		# start sound
		if !SFX.looped.has("str_" + dti):
			SFX.play_sound(
				"res://assets/sounds/stretching-rubber.mp3", 
				randf_range(0.75, 1.25) / stats["p_size"], 
				true,
				0.0,
				"str_" + dti)
		
		# make the visual aid visible
		aim_node.visible = true
		# create a bullet
		if not bu:
			bu = bu_pl.instantiate()
			scene.add_child(bu)
			bu.global_position = global_position - hold_off
			bu.who = get_node(".")
		# place bullet opposite of slingshot
		bu.global_position = lerp(bu.global_position, global_position - hold_off, 0.9)
		# start charge timer
		if time_charge.is_stopped() and chrg_mult < 1.0: time_charge.start(Game.players[dti]["stats"]["b"]["time_charge"])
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
				cam.add_child(mrk_aim)
				mrk_aim.global_position = get_global_mouse_position()
				vis_aim["mx"] = vis_aim["x"].duplicate()
				vis_aim["mline"] = vis_aim["line"].duplicate()
				scene.add_child(vis_aim["mx"])
				scene.add_child(vis_aim["mline"])
				vis_aim["mx"].global_position = mrk_aim.global_position
				vis_aim["mline"].set_point_position(0, mrk_aim.global_position)
				vis_aim["mx"].modulate = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
				vis_aim["mline"].modulate = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
				if not is_aiming: is_aiming = true
			else:
				var dist = (mrk_aim.global_position - get_global_mouse_position())/5
				if dist.length() < pull_dist:
					hold_off = lerp(hold_off, dist, aim_drag)
				else:
					hold_off = lerp(hold_off, Vector2.RIGHT.rotated(dist.angle()) * pull_dist, aim_drag)
				aim_dist = hold_off.length()
				aim_ang = hold_off.angle()
		vis_aim["cast"].target_position = lerp(vis_aim["cast"].target_position, hold_off * 50, aim_drag)
	else:
		SFX.stop_sound("str_" + dti)
		if mrk_aim:
			mrk_aim.queue_free()
			mrk_aim = null
			hold_off = Vector2(0,0)
		if is_aiming and aim_dist > 32 and chrg_mult > 0.85:
			# make sound
			SFX.play_sound(
				"res://assets/sounds/roblox-slingshot.mp3", 
				randf_range(0.75, 1.25) / stats["p_size"], 
				false)
			
			shoot(aim_ang, aim_dist/pull_dist * chrg_mult)
			velocity += Vector2.LEFT.rotated(aim_ang) * aim_dist/pull_dist * chrg_mult * Game.players[dti]["stats"]["p"]["recoil"] * Game.players[dti]["stats"]["b"]["amt"] * 50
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
	
	if chrg_mult > 0.85 and aim_dist > 32:
		vis_aim["x"].modulate = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
		vis_aim["line"].modulate = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
	else:
		vis_aim["x"].modulate = Color("ffffffff")
		vis_aim["line"].modulate = Color("ffffffff")

	if dt == "kb":
		if aim_check:
			if mrk_aim: 
				vis_aim["mx"].global_position = mrk_aim.global_position
				vis_aim["mline"].set_point_position(0, mrk_aim.global_position)
			vis_aim["mline"].set_point_position(1, get_global_mouse_position())
		else:
			if vis_aim["mx"] != null: vis_aim["mx"].queue_free()
			if vis_aim["mline"] != null: vis_aim["mline"].queue_free()

	## TICK DAMAGE
	if dmg_tick.size() > 0:
		for i in dmg_tick:
			if dmg_tick[i]["amt"] > 0:
				var t: Timer = null # tick timer
				var amt = dmg_tick[i]["amt"]
				for j in get_children():
					if j is Timer and j.name == i + "Tick":
						t = j
				if t == null: 
					# print("making " + i + "Tick...")
					t = Timer.new()
					t.name = i + "Tick"
					t.wait_time = 1.0
					add_child(t)
				else:
					if t.is_stopped(): 
						# print("found a stopped " + t.name)
						t.start() 
					t.timeout.connect(func():
						if dmg_tick[i]["amt"] == amt:
							dmg_tick[i]["amt"] -= 1
							# print(str(dmg_tick[i]["amt"]) + " <- (" + str(amt) + ")")
							on_hurt(dmg_tick[i]["dmg"])
							knockback(deg_to_rad(randi_range(0, 360)), .5)
							if dmg_tick[i]["amt"] == 0:
								t.queue_free()
						)
			else:
				dmg_tick.erase(i)

	## LOBBY
	if Game.state == "lobby":
		ui_per.visible = false
		dmg_per = 25
		var back_check = false
		if dt == "joy": back_check = Input.is_joy_button_pressed(di, Global.profile_list["ui"]["joy"]["back"])
		elif dt == "kb": back_check = Input.is_key_pressed(Global.profile_list["ui"]["kb"]["back"])
		if back_check and !Game.find_cursor(dti):
			Game.remove_player(dti)

	## ARENA
	# print(in_arena)
	if in_arena and time_death != null:
		arena_return()
		# print("player " + dti + " has retured to the arena")
	elif !in_arena and time_death == null:
		arena_fallout()
		# print("player " + dti + " is outside the arena")

	## PLAYER UI
	var plr_col = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
	var plr_cold = plr_col.lerp(Color("000000ff"), 0.75)
	var n_pf = "[b][font_size=24][color=\"" + plr_col.to_html() + "\"][outline_color=\"" + plr_cold.to_html() + "\"][outline_size=6]"
	
	# set name(
	if profile == "default":
		ui_nam.text = n_pf + "P" + str(plr_int + 1)
	else:
		ui_nam.text = n_pf + profile

	var txt_color : Color
	var out_color : Color
	var txt_fx : String

	#set damage%
	var p_pf : String
	if dmg_per < 25: 
		txt_color = Color("ffffffff")
		out_color = Color("black")
	elif dmg_per < 50: 
		txt_color = Color("d96c6cff")
		out_color = Color("d93636ff")
		txt_fx = "[i]"
	elif dmg_per < 100: 
		txt_color = Color("d93636ff")
		out_color = Color("801313ff")
		txt_fx = "[wave]"
	elif dmg_per < 150: 
		txt_color = Color("801313ff")
		out_color = Color("ffffffff")
		txt_fx = "[b][shake]"
	else: 
		txt_color = Color("590d0dff")
		out_color = Color("ffffffff")
		txt_fx = "[i][b][shake][wave]"
	
	if dmg_tick.has("poison"):
		txt_color = txt_color.lerp(Color("5f8322ff"), 0.8)
		out_color = out_color.lerp(Color("5f8322ff"), 0.8)
		if "[shake]" not in txt_fx: txt_fx += "[shake]"
	
	p_pf = txt_fx + "[color=\"" + txt_color.to_html() + "\"][outline_color=\"" + out_color.to_html() + "\"][outline_size=6]"
	ui_per.text = "[font_size=48]" + p_pf + str(dmg_per) + "%"

	## ANIMATIONS
	# blend tree
	if animTree:
		var run_blend = animTree["parameters/run_blend/blend_amount"]
		var run_dir = animTree["parameters/run_dir/blend_position"]
		var jump_dir = animTree["parameters/jump_blend/jump_dir/blend_position"]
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
	var b_att = Game.players[dti]["stats"]["b"]
	var amt = b_att["amt"]
	var spr = b_att["spread"]

	if amt <= 1:
		var b = bu
		bu = null
		b.global_position = global_position - hold_off
		
		var s = deg_to_rad(randf_range(-spr, spr))
		b.shoot(ang + s, dist)
	else:
		var bu_array = []
		bu_array.append(bu)
		bu = null
		for i in range(amt - 1):
			var b = bu_pl.instantiate()
			scene.add_child(b)
			b.global_position = global_position - hold_off
			b.who = get_node(".")
			bu_array.append(b) 
		for i in range(bu_array.size()):
			bu_array[i].global_position = global_position - hold_off
			
			var s = deg_to_rad(randf_range(-spr, spr))
			var off = deg_to_rad(-(spr * (amt - 1))/2 + (spr * i))
			bu_array[i].shoot(ang + off + s, dist)

func on_hurt(dmg):
	dmg_per += roundi(dmg)
	
	SFX.play_sound(
		"res://assets/sounds/weapon-ball-dagger-hit-sound-effect.mp3", 
		stats["p_size"], 
		false)

func knockback(ang, spd):
	var dir_vec = Vector2(cos(ang), sin(ang))
	var mult = dmg_per * 20 * spd
	var vert : Vector2
	if is_on_floor(): vert = Vector2(0, -100)
	velocity += (dir_vec * mult / (stats["grav_mult"] * 2)) + vert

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
	if (Game.plrs_alive.size() > 1 and Game.players.size() > 1) or Game.players.size() == 1: # make sure you're not the last player
		Game.kill_player(dti) # kill player
		
		set_collision_layer_value(1, false) # make it so you can't get hitad
		modulate = Color("afafafc8") # dim the player so they know their done
		ui_per.visible = false # hide the % bc it doesn't matter anymore

func add_effects(n: Dictionary):
	for i in n:
		if i == "poison" and n[i] > 0.0:
			# this SHOULD make sure the player gets hit three seperate times
			if !dmg_tick.has("poison"):
				dmg_tick["poison"] = {"amt": 2, "dmg": n[i]}
			else:
				dmg_tick["poison"]["amt"] = 2
