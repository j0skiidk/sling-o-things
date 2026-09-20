extends Node

var players = {}
# how this should be formatted                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
	# players {
		# "plr_dni" = {
			# stats = {
				# "p" = { # player stats
					# "dmg" = 1,
					# "run_mult" = 1
					# ...
				# },
				# "b" = { # bullet stats
					# "bouncy" = true
					# ...
				# }
			# }
		# }
	# }

var plrs_alive = []
var plrs_dead = []
var timer_end : Timer
var state = "menu"

var boon_names = ["spd", "dmg", "hvy"]
var boon_list = {
	"spd" : {"stat": "run_mult", "type" : "p", "val": 0.1}, # +1 run
	"dmg" : {"stat": "dmg", "type" : "p", "val": 0.5}, # +1 dmg
	"hvy" : {"stat": "grav_mult", "type" : "p", "val": 0.25, "cntr" : "lgt"}, # +1 grav
	"lgt" : {"stat": "grav_mult", "type" : "p", "val": -0.25, "cntr" : "hvy"}, # +1 grav
	"sct" : {"stat": "time_charge", "type" : "p", "val": -0.1}, #shorter charge time
}

var def_stats = {
	"p" : {
		"dmg" = 1,
		"run_mult" = 1,
		"jump_mult" = 1,
		"grav_mult" = 1,
		"time_charge" = 0.5,
		"time_death" = 2.0,
	},
	"b" : {
		"gravity" = true,
		"bouncy" = {
			"is_bouncy" = true,
			"amt" = -1
		}
	}
}

var scene

func _process(delta: float) -> void:
	if plrs_alive.size() <= 1 and plrs_dead.size() > 0 and state == "playing":
		get_tree().change_scene_to_file("res://assets/scenes/item_picker.tscn")
	
	scene = get_tree().current_scene
	
	if plrs_dead.size() == 0 and state == "picking":
		get_tree().change_scene_to_file("res://assets/scenes/world.tscn")

func end_round():
	pass
	
	# print("a: " + str(plrs_alive))
	# print("c: " + str(c_plrs))
	# print("d: " + str(plrs_dead))

func get_players():
	var p_list = []
	for i in scene.get_children():
		if i is Player:
			p_list.append(i)
	
	return p_list

func get_cursors():
	var c_list = []
	for i in scene.get_children():
		if i is Cursor:
			c_list.append(i)
	
	return c_list

func add_player(dti : String):
	if !players.has(dti):
		players[dti] = {
			state = "none",
			points = 0,
			stats = def_stats.duplicate(true),
			boons = [],
		}

func remove_player(dti : String):
	pass

func reset_living():
	for i in players:
		live_player(i)

func live_player(dti: String):
	if !plrs_alive.has(dti):
		plrs_alive.append(dti)
	if plrs_dead.has(dti):
		plrs_dead.erase(dti)

func kill_player(dti: String):
	if plrs_alive.has(dti):
		plrs_dead.append(dti)
		plrs_alive.erase(dti)

func add_boon(dti, boon):
	if !players.has(dti) or !boon_list.has(boon):
		push_warning("bad boon: %s for %s" % [boon, dti])
		return
	var e = boon_list[boon]
	players[dti]["stats"][e["type"]][e["stat"]] += e["val"]
	players[dti]["boons"].append(boon)
