extends Node2D
class_name Cursor

var anim_p : AnimationPlayer

var profile : String
var dti : String
var dt : String
var di : int
var plr_int : int

var move_check : Vector2
var acc_check : bool
var back_check : bool
var cl = false

var spd = 2

func _ready() -> void:
	anim_p = $animPlayer
	
	dt = dti.split("_")[0]
	di = int(dti.split("_")[1])

func _process(_delta: float) -> void:
	## TEXT
	$mesh/RichTextLabel.text = "[font_size=8][b]" + "p" + str(plr_int + 1)
	
	## COLOR
	var c = Global.plr_colors[plr_int]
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
	elif dt == "kb":
		if Input.is_key_pressed(KEY_W): move_check.y = lerp(move_check.y, -1.0, 0.5)
		elif Input.is_key_pressed(KEY_S): move_check.y = lerp(move_check.y, 1.0, 0.5)
		else: move_check.y = lerp(move_check.y, 0.0, 0.25)
		
		if Input.is_key_pressed(KEY_A):move_check.x = lerp(move_check.x, -1.0, 0.5)
		elif Input.is_key_pressed(KEY_D):move_check.x = lerp(move_check.x, 1.0, 0.5)
		else: move_check.x = lerp(move_check.x, 0.0, 0.25)
		
	if Global.profile_list["ui"][dt]["accept"] is not Array:
		acc_check = Input.is_key_pressed(Global.profile_list["ui"][dt]["accept"])
	if Global.profile_list["ui"][dt]["back"] is not Array:
		back_check = Input.is_key_pressed(Global.profile_list["ui"][dt]["back"])

	if (acc_check or back_check) and not cl:
		if not cl:
			cl = true
		if acc_check:
			# button check
			var btn : Area2D
			var touching : Array
			touching = $area.get_overlapping_areas()
			for i in touching.size():
				if touching[i] is Area2D:
					btn = touching[i]
					if btn:
						if btn.is_in_group("button"):
							btn.trigger(btn.function)
						elif btn.is_in_group("boon"):
							btn.trigger(dti)
							print(dti + " used boon")
			
			# animation
			anim_p.stop()
			anim_p.play("select")
		elif back_check:
			pass
	elif not (acc_check or back_check):
		cl = false

	position += move_check * spd

func _input(event: InputEvent) -> void:
	var k
	var acc = Global.profile_list["ui"][dt]["accept"]
	if (event is InputEventKey and dt == "kb") or (event is InputEventJoypadButton and dt == "joy"): 
		if acc is Array:
			if acc.has(event.keycode): 
				k = event
			elif acc.has(event.button_index): 
				k = event
		elif acc is JoyButton or acc is Key:
			if acc == (event.keycode): 
				k = event
			elif acc == (event.button_index): 
				k = event
	
	if k: acc_check = Input.is_key_pressed(event.keycode)
