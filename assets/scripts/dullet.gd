extends Node2D

@export var max_speed = 100
var gravity = 300

var aom : float
var rom : float
var spd : float
var dir : Vector2
var velocity : Vector2

var cast_v : RayCast2D
var cast_h : RayCast2D
var cast_d : RayCast2D
var sprite : Sprite2D

var shot = false

var bouncy = true
var scaling = false

func  _ready() -> void:
	spd = max_speed
	cast_v = $castV
	cast_h = $castH
	cast_d = $castD
	sprite = $sprite

func _physics_process(delta: float) -> void:
	# if not aom and not rom:
		# dir = Vector2(1,0)
	# elif aom:
		# dir.x = cos(aom * PI/180)
		# dir.y = sin(aom * PI/180)
	# elif rom:
		# dir.x = cos(rom)
		# dir.y = sin(rom)

	# shoot(dir, spd)
	
	if shot: # and not cast_v.is_colliding():
		velocity.y += gravity/25.0 * delta

	if velocity.length() > 1:
		cast_v.target_position = Vector2(0, velocity.y)
		cast_h.target_position = Vector2(velocity.x, 0)
	else:
		cast_v.target_position = Vector2(0, sign(velocity.y) * 4)
		cast_h.target_position = Vector2(sign(velocity.x) * 4, 0)
	cast_d.target_position = Vector2(cos(rom), sin(rom)) * velocity.length()

	if cast_v.is_colliding(): # it hit the ground / ceiling
		if bouncy: 
			velocity.y *= -1
		if cast_v.get_collision_normal().y < cast_v.get_collision_point().y:
			position.y = cast_v.get_collision_normal().y
	if cast_h.is_colliding(): # it hit a wall
		if bouncy: 
			velocity.x *= -1

	if scaling:
		if sprite:
			if velocity.length() > 1:
				sprite.scale.x = velocity.length()
			else:
				sprite.scale.x = 1
			sprite.rotation = velocity.angle()

	velocity -= velocity/100

	position += velocity

func shoot(a, s):
	var d = Vector2 (cos(a), sin(a))
	rom = a
	if not shot:
		velocity = d * s/10
		shot = true


func _on_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("solid"):
		if cast_v.is_colliding():
			pass
