extends Area2D

@onready var init_scale = scale

var tex_norm = preload("res://assets/sprites/btn-icons/n_bbtn.png")
var tex_press = preload("res://assets/sprites/btn-icons/p_bbtn.png")

var pressed = false
@export var toggle = false
@export var trigger : String = "test"

var last_hit = ""

var trig_list = {
	"test" : func(): print("ouch... " + last_hit + " hit me :("),
	"ready" : func():
		if Game.state == "lobby":
			var lobby : Lobby = get_tree().current_scene
			if lobby.rdy_list.has(last_hit):
				lobby.rdy_list.erase(last_hit)
			else:
				lobby.rdy_list.append(last_hit),
	"m_set": {"func": func(): print("hi")},
	"ba+": func(): if Game.b_amt < 10: Game.b_amt += 1,
	"ba-": func(): if Game.b_amt > 2: Game.b_amt -= 1,
	"bp+": func(): Game.b_picks += 1,
	"bp-": func(): if Game.b_picks > 1: Game.b_picks -= 1,
	"gp+": func(): Game.goal_pts += 1,
	"gp-": func(): if Game.goal_pts > 2: Game.goal_pts -= 1,
}

func _process(_delta: float) -> void:
	if pressed: $sprite.texture = tex_press
	else: $sprite.texture = tex_norm
	
	scale = scale.lerp(init_scale, 0.25)

func on_hit(dti: String):
	last_hit = dti
	if toggle:
		pressed = !pressed
		scale *= 0.8
		if trigger and trig_list.has(trigger):
			trig_list[trigger].call()
	else:
		if !pressed:
			pressed = true
			scale *= 0.8
			if trigger and trig_list.has(trigger):
				trig_list[trigger].call()
			var t = Timer.new()
			t.one_shot = true
			t.wait_time = 0.5
			add_child(t)
			t.start()
			t.timeout.connect(func(): pressed = false)
