extends Control
class_name PlayerTab

@onready var plr_count = Global.devices.size()
var plr_int : int
var profile : String

@onready var cam = get_tree().get_first_node_in_group("camera")
@onready var cam_size = get_viewport().get_visible_rect().size
var length

func _ready() -> void:
	if cam:
		# var bl = Vector2(cam.get_target_position().x - 288, cam.get_target_position().y + 162)
		global_position = Vector2(-cam_size.x/2.0, cam_size.y/2 - size.y)

func _physics_process(_delta: float) -> void:
	## TEXT
	if profile:
		if profile != "default":
			$RichTextLabel.text = "[font_size=24][b]   " + profile
		else:
			$RichTextLabel.text = "[font_size=24][b]   P" + str(plr_int + 1)
	
	
	# getting # of players
	plr_count = Global.devices.size()
	
	## POSITIONING
	# length
	if plr_count:
		length = cam_size.x / plr_count
		global_position.x = lerp(global_position.x, (cam.get_target_position().x - cam_size.x/2) + plr_int * length, 0.25)
		size.x = lerp(size.x, length, 0.25)
		$NinePatchRect.size.x = size.x
		$RichTextLabel.size.x = size.x
	# y
	global_position.y = lerp(global_position.y, cam.get_target_position().y + cam_size.y/2 - size.y, 0.25)

	## COLOR
	var c = Global.plr_colors[plr_int % (Global.plr_colors.size() - 1)]
	$NinePatchRect.modulate = c
	# if the bg is light...
	if c.get_luminance() > .6: 
		# make the text dark
		$RichTextLabel.modulate = c.darkened(0.5)
	# if the text is dark...
	else: 
		# make the text light
		$RichTextLabel.modulate = c.lightened(0.7)
