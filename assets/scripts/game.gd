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

var boon_list = {
	"spd" : {"type": "p", "stat": "run_mult", "val": 0.25}, # +1 run
	"dmg" : {"type": "p", "stat": "dmg", "val": 0.5}, # +1 dmg
	"hvy" : {"type": "p", "stat": "grav_mult", "val": 0.25, "conf": "lgt", "max": 3}, # -1 grav
	"lgt" : {"type": "p", "stat": "grav_mult", "val": -0.25, "conf": "hvy", "max": 3}, # +1 grav
	"rcl" : {"type": "p", "stat": "recoil", "val": 1.0} # +1 recoil
}

var def_stats = {
	"p" : {
		"dmg" = 1,
		"run_mult" = 1,
		"jump_mult" = 1,
		"grav_mult" = 1,
		"time_charge" = 0.5,
		"time_death" = 1.0,
		"recoil" = 1.0,
	},
	"b" : {
		"gravity" = true,
		"bouncy" = {
			"is_bouncy" = true,
			"amt" = -1
		}
	},
	"a" : {
		"l" = "none",
		"r" = "none"
	}
}

var scene

func _process(delta: float) -> void:
	if plrs_alive.size() <= 1 and plrs_dead.size() > 0 and state == "playing":
		end_round()
	
	scene = get_tree().current_scene
	
	if plrs_dead.size() == 0 and state == "picking":
		new_scene("match")

func end_round():
	state = "ending"
	timer_end = Timer.new()
	scene.add_child(timer_end)
	timer_end.name = "endTimer"
	timer_end.one_shot = true
	timer_end.wait_time = 3
	timer_end.start()
	timer_end.timeout.connect(new_scene.bind("picker"))
	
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
	if e.has("conf"):
		# print(boon + " has conflict (" + e["conf"] + ")")
		for i in players[dti]["boons"]:
			if i == e["conf"]:
				if e["val"] is int or e["val"] is float:
					players[dti]["stats"][boon_list[e["conf"]]["type"]][boon_list[e["conf"]]["stat"]] -= boon_list[e["conf"]]["val"]
				players[dti]["boons"].erase(i)
				print(players[dti]["boons"])
				return
	if e["val"] is int or e["val"] is float:
		players[dti]["stats"][e["type"]][e["stat"]] += e["val"]
	players[dti]["boons"].append(boon)
	print(players[dti]["boons"])

func new_scene(n: String):
	if n == "match":
		get_tree().change_scene_to_file("res://assets/scenes/world.tscn")
	elif n == "picker":
		get_tree().change_scene_to_file("res://assets/scenes/item_picker.tscn")
