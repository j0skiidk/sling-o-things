extends Node

var players = {}
# how this should be formatted                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
	# players {
		# "dti" = {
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
var state = "main"
var is_paused = false
var paused_by : String
var pause_delay : Timer
var pm_pl = preload("res://assets/scenes/ui/pause_menu.tscn")
var pm
var pv_pl = preload("res://assets/scenes/ui/points_view.tscn")
var cu_pl = preload("res://assets/scenes/player/cursor.tscn")
var cur
var sc_pl = preload("res://assets/scenes/ui/screen_change.tscn")

var winner : String
var goal_pts = 5
var b_amt = 3
var b_picks = 2

var boon_list = {
	"p-wng" : { # +1 run
		"name" : "winged boots",
		"desc": "\"wanna see me run to that mountain and back? wanna see me do it again?\"",
		"stats": {
			"run_mult": {"type": "p", "val": 1/0.85, "op": "*"},
			"jump_mult": {"type": "p", "val": 1/0.85, "op": "*"},
			},
		"img" : "res://assets/sprites/boon-icons/b_boot.png",
		},
	"p-dmg" : { # +1 dmg
		"name" : "spikes??",
		"desc": "who even put these here?",
		"stats": {
			"dmg": {"type": "p", "val": .5, "op": "+"},
			"b_size": {"type": "b", "val": .1, "op": "+"},
			},
		"img" : "res://assets/sprites/boon-icons/b_spikes.png",
		}, 
	"p-hvy" : { # /.75 grav
		"name" : "weights",
		"stats": {"grav_mult": {"type": "p", "val": 1/.75, "op": "*"},}, 
		"img" : "res://assets/sprites/boon-icons/b_weight.png",
		"conf": ["p-lgt"],
		}, 
	"p-lgt" : { # *.75 grav
		"name" : "moon chunk",
		"desc": "we're going to steal... THE MOOOOON!!",
		"stats": {"grav_mult": {"type": "p", "val": .75, "op": "*"},}, 
		"img" : "res://assets/sprites/boon-icons/b_moon-chunk.png",
		"conf": ["p-hvy"],
		},
	"p-rcl" : { # +1 recoil
		"name" : "spring",
		"desc": "give your slingshot an extra kick!",
		"stats": {"recoil": {"type": "p", "val": 1.0, "op": "+"},},
		"img" : "res://assets/sprites/boon-icons/b_spring.png",
		},
	"p-tnk" : { # +1 bullet amount
		"name" : "anchor-less arms",
		"desc": "who gave this sponge muscles? and why is it sweaty??",
		"stats": {
			"p_size": {"type": "p", "val": 1/.85, "op": "*"},
			"dmg": {"type": "p", "val": .5, "op": "+"},
			"run_mult": {"type": "p", "val": .8, "op": "*"},},
		"img" : "res://assets/sprites/boon-icons/b_tank-bob.png",
		"conf": ["p-bby"],
		},
	"p-bby" : { # +1 bullet amount
		"name" : "mama's milk",
		"desc": "mmm... mommy milkies~ :3",
		"stats": {
			"p_size": {"type": "p", "val": .85, "op": "*"},
			"run_mult": {"type": "p", "val": 1/.8, "op": "*"},},
		"img" : "res://assets/sprites/boon-icons/b_baby-bottle.png",
		"conf": ["p-tnk"],
		},
	"b-grv" : { # ! (tog) bullet gravity
		"name" : "newton's bruised apple?",
		"desc": "wait... wasn't this supposed to fall down?",
		"stats": {"gravity": {"type": "b", "val": false, "op": "!"},}, 
		"conf": ["b-grv"],
		"img" : "res://assets/sprites/boon-icons/b_apple.png",
		},
	"b-amt" : { # +1 bullet amount
		"name" : "split shot",
		"stats": {
			"amt": {"type": "b", "val": 1, "op": "+"},
			"dmg": {"type": "p", "val": .5, "op": "+"},
			"time_charge": {"type": "b", "val": 1/.9, "op": "*"},
			},
		"img" : "res://assets/sprites/boon-icons/b_shot-split.png",
		},
	"b-spr" : { # *.5 bullet spread
		"name" : "laser pointer",
		"desc": "so i haveth this laser pointere...",
		"stats": {
			"spread": {"type": "b", "val": .5, "op": "*"},
			"time_charge": {"type": "b", "val": .9, "op": "*"},},
		"img" : "res://assets/sprites/boon-icons/b_laser.png",
		},
	"e-poi" : { # poison fx
		"name" : "poison",
		"desc": "for legal reasons, this isn't real",
		"stats": {
			"poison": {"type": "e", "val": 1.0, "op": "+"},
			"amt": {"type": "b", "val": 1, "op": "="},},
		"img": "res://assets/sprites/boon-icons/b_poison.png",
		"conf": ["b-amt"],
		},
	"e-tnt" : { # poison fx
		"name" : "kaboom",
		"desc": "yes rico, kaboom.",
		"stats": {
			"explosion": {"type": "e", "val": 1, "op": "+"},
			"spread": {"type": "b", "val": 5, "op": "+"},
			"bouncy": {"type": "b", "val": false, "op": "="},
			"time_charge": {"type": "b", "val": 1/.8, "op": "*"},},
		"img": "res://assets/sprites/boon-icons/b_tnt.png",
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
		"p_size" = 1.0,
	},
	"b" : {
		"gravity" = true,
		"bouncy" = true,
		"amt" = 1,
		"spread" = 15,
		"time_charge" = 0.5,
		"b_size" = 1.0,
	},
	"e" : {
		"poison" = 0.0,
		"explosion" = 0,
	}
}

var scene : 
	set(n):
		var sc = sc_pl.instantiate()
		sc.dir = "exit"

		var c : CanvasLayer = null
		for i in get_tree().current_scene.get_children():
			if i is CanvasLayer:
				c = i

		if c == null:
			c = CanvasLayer.new()
			get_tree().current_scene.add_child(c)
		
		if c:
			c.add_child(sc)
		
		get_tree().paused = false
		
		Music.pitch_scale = 1.0
		
		if SFX.looped.size() > 0:
			for i in SFX.looped:
				SFX.stop_sound(i)

func _process(_delta: float) -> void:
	
	if !pause_delay:
		pause_delay = Timer.new()
		get_tree().current_scene.add_child(pause_delay)
		pause_delay.wait_time = 1
		pause_delay.one_shot = true
		pause_delay.process_mode = Node.PROCESS_MODE_ALWAYS
	
	if plrs_alive.size() <= 1 and plrs_dead.size() > 0 and state == "playing":
		if players.size() > 1:
			for i : Player in get_players():
				if plrs_alive.has(i.dti):
					winner = i.dti
		else:
			for i : Player in get_players():
				if plrs_dead.has(i.dti):
					winner = i.dti
		
		players[winner]["points"] += 1
		end_round()
	
	if plrs_dead.size() == 0 and state == "picking":
		new_scene("match")

func end_round():
	state = "ending"
	timer_end = Timer.new()
	get_tree().current_scene.add_child(timer_end)
	timer_end.name = "endTimer"
	timer_end.one_shot = true
	timer_end.wait_time = 3
	timer_end.start()
	timer_end.timeout.connect(show_points)
	
	# print("a: " + str(plrs_alive))
	# print("c: " + str(c_plrs))
	# print("d: " + str(plrs_dead))

func show_points():
	state = "endpts"
	
	# find the canvas layer
	var c : CanvasLayer
	for i in get_tree().current_scene.get_children():
		if i is CanvasLayer:
			c = i
	
	# make the point trackers
	for i in players:
		var pv = pv_pl.instantiate()
		pv.dti = i
		c.add_child(pv)
	
	# make the timer to end the game
	var t_pts = Timer.new()
	t_pts.name = "pointTimer"
	t_pts.one_shot = true
	t_pts.wait_time = 5
	get_tree().current_scene.add_child(t_pts)
	t_pts.start()
	t_pts.timeout.connect(func():
		var win = false
		for i in players:
			if players[i]["points"] >= goal_pts: win = true
			
		if win:
			reset_game()
			new_scene("lobby")
		else:
			new_scene("picker")
		)

func get_players():
	var p_list = []
	for i in get_tree().current_scene.get_children():
		if i is Player:
			p_list.append(i)
	
	return p_list

func get_cursors():
	var c_list = []
	for i in get_tree().current_scene.get_children():
		if i is Cursor:
			c_list.append(i)
	
	return c_list

func find_player(dti: String):
	for i : Player in get_players():
		if i.dti == dti:
			return i
	# print("no player " + dti + " was found.")
	return false

func find_cursor(dti: String):
	for i : Cursor in get_cursors():
		if i.dti == dti:
			return i
	# print("no cursor " + dti + " was found.")
	return false

func add_player(dti : String):
	if !players.has(dti):
		players[dti] = {
			state = "none",
			points = 0,
			stats = def_stats.duplicate(true),
			boons = [],
		}

func remove_player(dti : String):
	if players.has("dti"):
		find_player(dti).queue_free()
		players.erase(dti)
	if plrs_alive.has("dti"):
		plrs_alive.erase(dti)
	if plrs_dead.has("dti"):
		plrs_dead.erase(dti)

func remove_cursor(dti : String):
	if players.has("dti"):
		find_cursor(dti).queue_free()
		players.erase(dti)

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

	var p = players[dti]
	var new_conf = boon_list[boon].get("conf", [])

	# keep only the boons that don't conflict (checked in both directions)
	var kept = []
	for old in p["boons"]:
		if new_conf.has(old) or boon_list[old].get("conf", []).has(boon):
			# print("player %s lost boon %s (conflicts with %s)" % [dti, old, boon])
			return
		else:
			kept.append(old)

	kept.append(boon)
	p["boons"] = kept
	rebuild_stats(dti)

func rebuild_stats(dti):
	var p = players[dti]
	p["stats"] = def_stats.duplicate(true)

	for b in p["boons"]:
		for stat_name in boon_list[b]["stats"]:
			apply_stat(p["stats"], stat_name, boon_list[b]["stats"][stat_name])

	# print("player %s stats: %s" % [dti, p["stats"]])

func apply_stat(stats, stat_name, data):
	var type = data["type"]
	var val = data["val"]

	if val is int or val is float:
		match data["op"]:
			"+":
				if round(stats[type][stat_name] + val) >= 0:
					stats[type][stat_name] += val
			"*":
				stats[type][stat_name] *= snappedf(val, 0.01)
			"=":
				stats[type][stat_name] = val
	elif val is bool:
		match data["op"]:
			"=":
				stats[type][stat_name] = val
			"!":
				stats[type][stat_name] = !stats[type][stat_name]
	elif val is Array:
		stats[type][stat_name].append_array(val)

func new_scene(n: String):
	get_tree().paused = true
	
	var sc = sc_pl.instantiate()
	sc.dir = "enter"
	sc.next = n

	var c : CanvasLayer = null
	for i in get_tree().current_scene.get_children():
		if i is CanvasLayer:
			c = i

	if c == null:
		c = CanvasLayer.new()
		get_tree().current_scene.add_child(c)
	
	if c:
		c.add_child(sc)

func pause(dti: String):
	var c : CanvasLayer
	for i in get_tree().current_scene.get_children():
		if i is CanvasLayer:
			c = i
	
	if pause_delay and pause_delay.is_stopped():
		pause_delay.start()
		is_paused = true
		paused_by = dti
		cur = cu_pl.instantiate()
		cur.global_position = get_viewport().get_visible_rect().size/2
		cur.dti = dti
		cur.profile = Global.devices[dti]["profile"]
		cur.plr_int = Global.devices[dti]["plr_int"]
		c.add_child(cur)
		pm = pm_pl.instantiate()
		c.add_child(pm)
		pm.global_position = get_viewport().get_visible_rect().size/2
		get_tree().paused = true

func unpause(dti: String):
	if pause_delay and pause_delay.is_stopped():
		if paused_by == dti:
			pause_delay.start()
			is_paused = false
			if cur:
				cur.queue_free()
			if pm:
				pm.bye_bye()
			get_tree().paused = false
			paused_by = ""

func reset_game():
	for i in players:
		players[i] = {
			state = "none",
			points = 0,
			stats = def_stats.duplicate(true),
			boons = [],
		}
