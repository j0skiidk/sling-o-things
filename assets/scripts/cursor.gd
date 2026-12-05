extends Node2D
class_name Cursor

@onready var cl_time = $clickDelay
var anim_p : AnimationPlayer

var ar_pl = preload("res://assets/scenes/player/arrow.tscn")
var ar
var ph_pl = preload("res://assets/scenes/player/p_hud.tscn")
var ph

var profile : String
var dti : String
var dt : String
var di : int
var plr_int : int

var move_check : Vector2
var acc_check : bool
var back_check : bool
var cl = false 

var spd = 500
var b_picks

func _ready() -> void:
	anim_p = $animPlayer
	
	dt = dti.split("_")[0]
	di = int(dti.split("_")[1])
	
	if Game.state == "picking":
		b_picks = Game.b_picks
		
		# make the HUD
		ph = ph_pl.instantiate()
		ph.dti = dti
		ph.plr_int = plr_int
		add_child(ph)
	
	# print($area.can_process(), " ", $area/collision.can_process())

func _process(delta: float) -> void:
	# print($area.monitoring, " ", $area.collision_mask, " ", $area.get_overlapping_areas().size())
	
	## PAUSE
	if cl_time.is_stopped():
		if dt == "joy":
			if Input.is_joy_button_pressed(di, Global.profile_list["ui"]["joy"]["pause"]):
				Game.unpause(dti)
		elif dt == "kb":
			if Input.is_key_pressed(Global.profile_list["ui"]["kb"]["pause"]):
				Game.unpause(dti)
	
	## TEXT
	$mesh/RichTextLabel.text = "[font_size=8][b]" + "p" + str(plr_int + 1)
	
	## COLOR
	var c = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
	$mesh/shape.modulate = c
	# if the bg is light...
	if c.get_luminance() > .6: 
		# make the text dark
		$mesh/RichTextLabel.modulate = c.darkened(0.5)
	# if the text is dark...
	else: 
		# make the text light
		$mesh/RichTextLabel.modulate = c.lightened(0.7)
	
	if dt == "joy":
		var joy_lax = Vector2(Input.get_joy_axis(di, JOY_AXIS_LEFT_X), Input.get_joy_axis(di, JOY_AXIS_LEFT_Y))
		if joy_lax.length() > 0.5: move_check = lerp(move_check, joy_lax, 0.25)
		else: move_check = lerp(move_check, Vector2(0.0, 0.0), 0.25)

		if Global.profile_list["ui"]["joy"]["accept"] is Array: 
			var any_hit = false
			for i in Global.profile_list["ui"]["joy"]["accept"]:
				any_hit = Input.is_joy_button_pressed(di, i)
			acc_check = any_hit
		else: acc_check = Input.is_joy_button_pressed(di, Global.profile_list["ui"]["joy"]["accept"])

		if Global.profile_list["ui"]["joy"]["back"] is Array: 
			var any_hit = false
			for i in Global.profile_list["ui"]["joy"]["back"]:
				any_hit = Input.is_joy_button_pressed(di, i)
			back_check = any_hit
		else: back_check = Input.is_joy_button_pressed(di, Global.profile_list["ui"]["joy"]["back"])

	elif dt == "kb":
		if Input.is_key_pressed(KEY_W): move_check.y = lerp(move_check.y, -1.0, 0.5)
		elif Input.is_key_pressed(KEY_S): move_check.y = lerp(move_check.y, 1.0, 0.5)
		else: move_check.y = lerp(move_check.y, 0.0, 0.25)
		
		if Input.is_key_pressed(KEY_A):move_check.x = lerp(move_check.x, -1.0, 0.5)
		elif Input.is_key_pressed(KEY_D):move_check.x = lerp(move_check.x, 1.0, 0.5)
		else: move_check.x = lerp(move_check.x, 0.0, 0.25)
		
		# accept button pressed
		if Global.profile_list["ui"]["kb"]["accept"] is Array: 
			var any_hit = false
			for i in Global.profile_list["ui"]["kb"]["accept"]:
				any_hit = Input.is_key_pressed(i)
			acc_check = any_hit
		else: acc_check = Input.is_key_pressed(Global.profile_list["ui"]["kb"]["accept"])

		# back button pressed
		if Global.profile_list["ui"]["kb"]["back"] is Array: 
			var any_hit = false
			for i in Global.profile_list["ui"]["kb"]["back"]:
				any_hit = Input.is_key_pressed(i)
			back_check = any_hit
		else: back_check = Input.is_key_pressed(Global.profile_list["ui"]["kb"]["back"])

	if (acc_check or back_check) and not cl and cl_time.is_stopped():
		if not cl:
			cl = true
		if acc_check:
			var hovered: Area2D = null
			for b in get_tree().get_nodes_in_group("button"):
				var shape: CollisionShape2D
				for i in b.get_children():
					if i is CollisionShape2D:
						shape = i
						break
				if shape == null:
					continue
				var rect := shape.shape.get_rect()
				var local_pos: Vector2 = shape.global_transform.affine_inverse() * $area.global_position
				if rect.has_point(local_pos):
					hovered = b
					break
			if hovered:
				if !hovered.is_in_group("boon"):
					SFX.play_sound("res://assets/sounds/Pickup18.wav")
					hovered.trigger(dti)
				else:
					SFX.play_sound("res://assets/sounds/blip.wav")
					hovered.trigger(dti)
							# print(dti + " used boon")
			
			# animation
			anim_p.stop()
			anim_p.play("select")
		elif back_check:
			if Game.state == "menu": Game.remove_cursor(dti)
	elif not (acc_check or back_check):
		cl = false

	position += move_check * spd * delta
