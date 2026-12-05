extends Node

## NOTES:
# you wanted to call this "the sling of things"

var ch_pl = preload("res://assets/scenes/player.tscn")
var cu_pl = preload("res://assets/scenes/cursor.tscn")
var pt_pl = preload("res://assets/scenes/player_tab.tscn")
var dev

var devices = {}

var profile_list = {
	"default" : {
		"kb_con" : {
			"mjump" : KEY_SPACE, 
			"mleft" : KEY_A, 
			"mright" : KEY_D,
			"mab1" : KEY_Q,
			"mab2" : KEY_E,
			"mabswtich" : KEY_F,
			},
		"joy_con" : {
			"mjump" : JOY_BUTTON_A, 
			"mleft" : JOY_AXIS_LEFT_X, 
			"mright" : JOY_AXIS_RIGHT_X,
			"mab1" : JOY_AXIS_TRIGGER_LEFT,
			"mab2" : JOY_AXIS_TRIGGER_RIGHT,
			"mabswtich" : JOY_BUTTON_Y,
			}
	},
	"ui" : {
		"kb" : {
			"accept" : [KEY_ENTER, KEY_SPACE],
			"back" : KEY_BACKSPACE,
			"pause" : KEY_ESCAPE
		},
		"joy" : {
			"accept" : JOY_BUTTON_A,
			"back" : JOY_BUTTON_B,
			"pause" : JOY_BUTTON_START
		}
	}
}

#Color.from_hsv(0.0, 0.75, 1.0, 1.0) [color is DARK]
#Color.from_hsv(0.0, 0.75, 0.50, 1.0) [change the V]
#Color.from_hsv(0.0, 0.25, 1.0, 1.0) [change the S]

var plr_colors = [
	Color("ff4040ff"),
	Color("4070ffff"),
	Color("30bf78ff"),
	Color("ffff40ff"),
	Color("ff9f40ff"),
	Color("9f40ffff"),
	Color("40ffffff"),
	Color("ff40ffff")
]

var enemy_types = {
	"r" : preload("res://assets/scenes/richard.tscn"),
	"f" : preload("res://assets/scenes/franklin.tscn")
}

@onready var scene = get_tree().current_scene

var add_list = {
	"cursor" : ["main"],
	"player" : ["lobby"],
	"tab" : ["main"],
}

func _input(event: InputEvent) -> void:
	var new_dev = Input.get_joy_name(event.device)
	var di = event.device
	var dt
	var dti
	
	var new_check = false
	if event is InputEventJoypadButton: 
		if profile_list["ui"]["joy"]["accept"] is Array: new_check = profile_list["ui"]["joy"]["accept"].has(event.button_index)
		else: new_check = profile_list["ui"]["joy"]["accept"] == event.button_index
	elif event is InputEventKey: 
		if profile_list["ui"]["kb"]["accept"] is Array: new_check = profile_list["ui"]["kb"]["accept"].has(event.keycode)
		else: new_check = profile_list["ui"]["kb"]["accept"] == event.keycode
	
	if "Key" in str(event):
		dt = "kb"
	elif "Joy" in str(event):
		dt = "joy"
		
	if dt: 
		dti = dt + "_" + str(di)
	
	if dti not in devices and dt and get_tree().current_scene.is_in_group("add_player") and new_check:
		var dev_dict = {"profile" : "default", "plr_int": devices.size()}
		devices[dti] = dev_dict
		Game.add_player(dti)
		if add_list["cursor"].has(Game.state):
			new_cursor(dti)
		if add_list["player"].has(Game.state):
			new_player(dti)
		if add_list["tab"].has(Game.state):
			new_plr_tab(dti)
	
	if new_dev != dev:
		dev = new_dev

# seperate this function into one that spawns *characters* and one the creates *cursors* like smash/roa/etc.
func new_cursor(ti):
	# print(ti)
	# print(devices[ti])
	var cu = cu_pl.instantiate()
	cu.dti = ti
	cu.profile = devices[ti]["profile"]
	cu.plr_int = devices[ti]["plr_int"]
	get_tree().current_scene.add_child(cu)
	cu.position = get_tree().current_scene.position
	cu.z_index = 1

func new_player(ti):
	var ch = ch_pl.instantiate()
	ch.dti = ti
	ch.profile = devices[ti]["profile"]
	ch.plr_int = devices[ti]["plr_int"]
	get_tree().current_scene.add_child(ch)
	ch.position = get_tree().current_scene.get_node("spawn").position

func new_plr_tab(p):
	var pt = pt_pl.instantiate()
	get_tree().current_scene.add_child(pt)
	if p is String:
		var n = 0
		for i in devices:
			if i == p:
				pt.plr_int = n
			n += 1
	elif p is int: pt.plr_int = p
	pt.profile = "default"

func remove_player(i:int):
	devices.erase(i)
