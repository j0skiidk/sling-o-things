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
var is_paused = false
var paused_by : String
var pause_delay : Timer
var pm_pl = preload("res://assets/scenes/pause_menu.tscn")
var pm
var cur

var boon_list = {
	"p-spd" : { # +1 run
		"type": "p", 
		"stats": {"run_mult": {"val": 0.25, "op": "+"},},
		},
	"p-dmg" : { # +1 dmg
		"type": "p", 
		"stats": {"dmg": {"val": 0.5, "op": "+"},},
		}, 
	"p-hvy" : { # /.75 grav
		"type": "p", 
		"stats": {"grav_mult": {"val": 1/0.75, "op": "*"},}, 
		"conf": ["p-lgt"],
		}, 
	"p-lgt" : { # *.75 grav
		"type": "p", 
		"stats": {"grav_mult": {"val": 0.75, "op": "*"},}, 
		"conf": ["p-hvy"],
		},
	"p-rcl" : { # +1 recoil
		"type": "p", 
		"stats": {"recoil": {"val": 1.0, "op": "+"},},
		},
	"b-grv" : { # ! (tog) bullet gravity
		"type": "b", 
		"stats": {"gravity": {"val": false},}, 
		"conf": ["b-grv"]
		},
	"b-amt" : { # +1 bullet amount
		"type": "b",
		"stats": {
			"amt": {"val": 1, "op": "+"},
			"time_charge": {"val": 1.125, "op": "*"},},
		},
	"b-spr" : { # *.5 bullet spread
		"type": "b",
		"stats": {
			"spread": {"val": .5, "op": "*"},},
		},
}

var def_stats = {
	"p" : {
		"dmg" = 2,
		"run_mult" = 1,
		"jump_mult" = 1,
		"grav_mult" = 1,
		"time_death" = 1.0,
		"recoil" = 1.0,
		"picks" = 3,
	},
	"b" : {
		"gravity" = true,
		"bouncy" = {
			"is_bouncy" = true,
			"amt" = -1
		},
		"amt" = 1,
		"spread" = 20,
		"time_charge" = 0.5,
	},
}

var scene

func _process(_delta: float) -> void:
	scene = get_tree().current_scene
	
	if !pause_delay:
		pause_delay = Timer.new()
		pause_delay.wait_time = 1
		pause_delay.one_shot = true
		pause_delay.process_mode = Node.PROCESS_MODE_ALWAYS
		scene.add_child(pause_delay)
	
	if plrs_alive.size() <= 1 and plrs_dead.size() > 0 and state == "playing":
		end_round()
	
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

func find_player(dti: String):
	for i : Player in get_players():
		if i.dti == dti:
			return i
	print("no player " + dti + " was found.")
	return false

func find_cursor(dti: String):
	for i : Cursor in get_cursors():
		if i.dti == dti:
			return i
	print("no cursor " + dti + " was found.")
	return false

func add_player(dti : String):
	if !players.has(dti):
		players[dti] = {
			state = "none",
			points = 0,
			stats = def_stats.duplicate(true),
			boons = [],
		}

func remove_player(_dti : String):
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
	# print("player " + dti + " just got boon \"" + boon + "\". " + e["stat"] + " = " + str(p_stat))
	
	for i in e["stats"]:
		var p_stats = players[dti]["stats"][e["type"]][i] # player stat address based on boon
		# check for boon conflicts
		if e.has("conf"):
			# print(boon + " has conflict (" + e["conf"] + ")")
			for j in players[dti]["boons"]:
				if e["conf"].has(j):
					if e["stats"][i]["val"] is int or e["stats"][i]["val"] is float:
						if e["stats"][i]["op"] == "+":
							players[dti]["stats"][e["type"]][i] -= boon_list[j]["stats"][i]["val"]
						if e["stats"][i]["op"] == "*":
							players[dti]["stats"][e["type"]][i] /= boon_list[j]["stats"][i]["val"]
					elif e["stats"][i]["val"] is bool:
						if e["stats"][i]["val"] == false:
							players[dti]["stats"][e["type"]][i] = !players[dti]["stats"][e["type"]][i]
							print(boon + " is now " + str(p_stats))
					players[dti]["boons"].erase(i)
					# print(players[dti]["boons"])
					print("player " + dti + " [" + i + "] = " + str(players[dti]["stats"][e["type"]][i]) + " <- (" + str(p_stats) + ")")
					return
		
		# check what type of boon is being added + change the value
		if e["stats"][i]["val"] is int or e["stats"][i]["val"] is float:
			# p_stat += e["val"]
			if e["stats"][i]["op"] == "+":
				players[dti]["stats"][e["type"]][i] += e["stats"][i]["val"]
			elif e["stats"][i]["op"] == "*":
				players[dti]["stats"][e["type"]][i] *= e["stats"][i]["val"]
			elif e["stats"][i]["op"] == "=":
				players[dti]["stats"][e["type"]][i] = e["stats"][i]["val"]
		elif e["stats"][i]["val"] is bool:
			if e["stats"][i]["val"] == false:
				players[dti]["stats"][e["type"]][i] = !players[dti]["stats"][e["type"]][i]
			else:
				players[dti]["stats"][e["type"]][i] = true
		elif e["val"] is Array:
			for j in e["stats"][i]["val"]:
				players[dti]["stats"][e["type"]][i].append(j)
		print("player " + dti + " [" + i + "] = " + str(players[dti]["stats"][e["type"]][i]) + " <- (" + str(p_stats) + ")")
	
	# add the boon
	players[dti]["boons"].append(boon)
	# print(players[dti]["boons"])

func new_scene(n: String):
	if n == "match":
		get_tree().change_scene_to_file("res://assets/scenes/world.tscn")
	elif n == "picker":
		get_tree().change_scene_to_file("res://assets/scenes/item_picker.tscn")

func pause(dti: String):
	var canv : CanvasLayer
	for i in scene.get_children():
		if i.is_in_group("canvas"):
			canv = i
	
	if pause_delay.is_stopped():
		pause_delay.start()
		is_paused = true
		paused_by = dti
		Global.new_cursor(dti)
		cur = find_cursor(dti)
		cur.global_position = get_viewport().get_visible_rect().size/2
		cur.reparent(canv, false)
		pm = pm_pl.instantiate()
		canv.add_child(pm)
		get_tree().paused = true

func unpause(dti: String):
	if pause_delay.is_stopped():
		if paused_by == dti:
			pause_delay.start()
			is_paused = false
			if cur:
				cur.queue_free()
			if pm:
				pm.bye_bye()
			get_tree().paused = false
			paused_by = ""

func tog_pause(dti: String):
	if pause_delay.is_stopped():
		if !is_paused:
			pause_delay.start()
			is_paused = true
			paused_by = dti
			get_tree().paused = true
			Global.new_cursor(dti)
			
			for i in get_tree().current_scene.get_children():
				if i is Cam2D:
					find_cursor(dti).global_position = i.global_position
		else:
			if paused_by == dti:
				pause_delay.start()
				is_paused = false
				if find_cursor(dti):
					find_cursor(dti).queue_free()
				get_tree().paused = false
				paused_by = ""
