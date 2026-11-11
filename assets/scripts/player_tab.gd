extends Control

@onready var plr_count = Global.devices.size()
var plr_int : int
var profile : String

@onready var cam = get_tree().get_first_node_in_group("camera")
var cam_length = 576.0
var length

func _ready() -> void:
	if cam:
		# var bl = Vector2(cam.get_target_position().x - 288, cam.get_target_position().y + 162)
		global_position = Vector2(-cam_length/2.0, 162.0)

func _physics_process(_delta: float) -> void:
	## TEXT
	if profile and profile != "default":
		$RichTextLabel.text = "[font_size=8][b]   " + profile
	
	# getting # of players
	plr_count = Global.devices.size()
	
	## POSITIONING
	# length
	if plr_count:
		length = cam_length / plr_count
		global_position.x = lerp(global_position.x, (cam.get_target_position().x - cam_length/2) + plr_int * length, 0.25)
		size.x = lerp(size.x, length, 0.25)
		$NinePatchRect.size.x = size.x
		$RichTextLabel.size.x = size.x
	# y
	global_position.y = lerp(global_position.y, cam.get_target_position().y + 162 - size.y, 0.25)

	## COLOR
	var c = Global.plr_colors[plr_int]
	$NinePatchRect.modulate = c
	# if the bg is light...
	if c.get_luminance() > .6: 
		# make the text dark
		$RichTextLabel.modulate = c.darkened(0.5)
	# if the text is dark...
	else: 
		# make the text light
		$RichTextLabel.modulate = c.lightened(0.7)
