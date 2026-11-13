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
				# },
				# "a" = ["left", "right"], # abilities
			# }
		# }
	# }

var plrs_alive = []
var plrs_dead = []
var timer_end : Timer
var state = "menu"

var boon_list = {
	"p-spd" : {"type": "p", "stat": "run_mult", "val": 0.25}, # +1 run
	"p-dmg" : {"type": "p", "stat": "dmg", "val": 0.5}, # +1 dmg
	"p-hvy" : {"type": "p", "stat": "grav_mult", "val": 0.25, "conf": ["p-lgt"], "max": 3}, # -1 grav
	"p-lgt" : {"type": "p", "stat": "grav_mult", "val": -0.25, "conf": ["p-hvy"], "max": 3}, # +1 grav
	"p-rcl" : {"type": "p", "stat": "recoil", "val": 1.0}, # +1 recoil
	"b-grv" : {"type" : "b", "stat" : "gravity", "val" : false, "conf" : ["b-grv"]}, # *(-1) bullet gravity
	"a-kck" : {"type" : "a", "stat" : "list", "val" : "kick", "max" : 1}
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
		"list" : [],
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
	# make sure the boon and player exist
	if !players.has(dti) or !boon_list.has(boon):
		push_warning("bad boon: %s for %s" % [boon, dti])
		return
	
	var e = boon_list[boon] # specific boon directory 
	var p_stat = players[dti]["stats"][e["type"]][e["stat"]] # player stat address based on boon
	print("player " + dti + " just got boon \"" + boon + "\". " + e["stat"] + " = " + str(p_stat))
	
	# check for boon conflicts
	if e.has("conf"):
		# print(boon + " has conflict (" + e["conf"] + ")")
		for i in players[dti]["boons"]:
			if e["conf"].has(i):
				if e["val"] is int or e["val"] is float:
					players[dti]["stats"][e["type"]][e["stat"]] -= boon_list[i]["val"]
				elif e["val"] is bool:
					if e["val"] == false:
						players[dti]["stats"][e["type"]][e["stat"]] = !players[dti]["stats"][e["type"]][e["stat"]]
						# print(boon + " is now " + str(p_stat))
				players[dti]["boons"].erase(i)
				print(players[dti]["boons"])
				print("player " + dti + " [" + e["stat"] + "] = " + str(p_stat))
				return
	
	# check what type of boon is being added + change the value
	if e["val"] is int or e["val"] is float:
		# p_stat += e["val"]
		players[dti]["stats"][e["type"]][e["stat"]] += e["val"]
	elif e["val"] is bool:
		if e["val"] == false:
			players[dti]["stats"][e["type"]][e["stat"]] = !players[dti]["stats"][e["type"]][e["stat"]]
		else:
			players[dti]["stats"][e["type"]][e["stat"]] = true
	elif e["val"] is Array:
		for i in e["val"]:
			players[dti]["stats"][e["type"]][e["stat"]].append(i)
	
	# add the boon
	players[dti]["boons"].append(boon)
	# print(players[dti]["boons"])
	print("player " + dti + " [" + e["stat"] + "] = " + str(p_stat))

func new_scene(n: String):
	if n == "match":
		get_tree().change_scene_to_file("res://assets/scenes/world.tscn")
	elif n == "picker":
		get_tree().change_scene_to_file("res://assets/scenes/item_picker.tscn")
