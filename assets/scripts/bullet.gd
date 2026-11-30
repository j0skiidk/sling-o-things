extends RigidBody2D
class_name Bullet

var max_speed = 1250
var rom : float

@export var dmg = 1.0

@onready var time_life = $lifetimeTimer
@onready var time_fade = $fadeTimer
@onready var sprite = $sprite
@onready var hit_box = $hitBox

var who : Player
var shot = false
var has_hit = false

var stats
var fx = []

var dust_pl = preload("res://assets/scenes/hit_particle.tscn")
var bu_pl = preload("res://assets/scenes/bullet.tscn")

var grav : bool
var is_bouncy : bool
var b_amt : int

var scaling = true
@onready var init_size = scale.x

func _ready() -> void:
	continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY
	freeze = true

func _physics_process(_delta: float) -> void:
	if who:
		if Game.plrs_dead.has(who.dti):
			set_collision_layer_value(2, false)
			modulate = Color("afafafc8")

	if not freeze:
		if not (hit_box.has_overlapping_areas() or hit_box.has_overlapping_bodies()):
			shot = true
			time_fade.stop()

	## SIZE
	if stats and stats["b"].has("b_size") and stats["b"]["b_size"] != 1.0:
		scale = Vector2(init_size * stats["b"]["b_size"], init_size * stats["b"]["b_size"])

	## ANIMATION
	if scaling:
		if sprite:
			sprite.scale.x = max(3, linear_velocity.length()/100)
			sprite.rotation = linear_velocity.angle()

	## FUNCTIONALITY
	if grav: gravity_scale = lerp(gravity_scale, 1.2, 0.1)
	rom = linear_velocity.angle()

func shoot(ang, spd):
	var d = Vector2 (cos(ang), sin(ang))
	rom = ang
	freeze = false

	if who: 
		stats = Game.players[who.dti]["stats"]

	if stats:
		grav = stats["b"]["gravity"]
		is_bouncy = stats["b"]["bouncy"]["is_bouncy"]
		b_amt = stats["b"]["bouncy"]["amt"]
		dmg = stats["p"]["dmg"]
		fx = stats
	else:
		grav = true
		is_bouncy = true
		b_amt = -1

	if grav:
		gravity_scale = spd - 1
	else:
		gravity_scale = 0.0

	if is_bouncy:
		physics_material_override.bounce = 0.75
	else:
		physics_material_override.bounce = 0.0

	apply_central_impulse(d * spd * max_speed)
	time_life.start()

func _on_lifetime_timeout() -> void:
	queue_free()

func destroy():
	var dust : CPUParticles2D
	dust = dust_pl.instantiate()
	get_tree().current_scene.add_child(dust)
	dust.global_position = global_position
	dust.direction = linear_velocity.normalized()
	dust.emitting = true
	queue_free()

func on_hb_body_entered(body: Node2D) -> void:
	# make sure the bullet is shot
	if shot:
		# check for enemies
		if body.is_in_group("enemy") and Game.plrs_alive.has(who.dti):
			# hit enemy
			# print(body.name + " was hit by player '" + who.dti + "'")
			body.hit_off = (global_position - body.global_position).normalized()
			body.on_hit(dmg, who)
			destroy()
		# check for enemies
		elif body.is_in_group("player") and body != who and Game.plrs_alive.has(body.dti) and Game.plrs_alive.has(who.dti):
			# hit player
			# print(body.dti + " was hit by player '" + who.dti + "'")
			body.add_effects(fx)
			if stats["b"]["amt"] > 1:
				body.on_hurt(ceilf(dmg / float(stats["b"]["amt"])))
			else:
				body.on_hurt(dmg)
			body.knockback(rom, snapped((linear_velocity.length() / max_speed), 0.1))
			destroy()
		# check for any floors or walls
		elif body.is_in_group("solid"):
			# bounce count down
			if is_bouncy and b_amt > -1:
				if b_amt == 0: is_bouncy = false
				elif b_amt > 0: b_amt -= 1
			if time_fade.is_stopped(): time_fade.start()


func on_hb_area_entered(area: Area2D) -> void:
	# make sure the bullet is shot
	if shot:
		# check for enemies
		if area.is_in_group("test_enemy"):
			# hit enemy
			area.on_hit()
			destroy()
		# check for buttons
		if area.is_in_group("bbtn"):
			# hit enemy
			destroy()
			area.on_hit(who.dti)


func _on_fade_timer_timeout() -> void:
	shot = false
	sprite.modulate = Color(0.252, 0.252, 0.252, 1.0)
