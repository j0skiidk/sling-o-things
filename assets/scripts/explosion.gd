extends Area2D

@onready var spr = $sprite
@onready var par = $cpuParticles

var who : Player

var mult : float

var hit_list = []

@onready var stats = Game.players[who.dti]["stats"]

func _ready() -> void:
	if who: mult = stats["e"]["explosion"]
	
	var col = $collision
	var new_col = CollisionShape2D.new()
	var sh = CircleShape2D.new()
	sh.radius = (mult + 1) * 16
	new_col.shape = sh
	
	col.queue_free()
	add_child.call_deferred(new_col)
	
	par.emitting = true
	spr.rotation_degrees = randf_range(-180.0, 180.0)
	spr.scale = Vector2(1, 1) * (mult + 2)
	spr.animation_finished.connect(func(): queue_free())

	SFX.play_sound(
		"res://assets/sounds/deltarune-explosion.mp3", 
		randf_range(0.75, 1.25), 
		false,
		-7.5)

func _process(delta: float) -> void:
	for i : Node2D in get_overlapping_bodies():
		if i is Player and !hit_list.has(i) and Game.plrs_alive.has(who.dti) and Game.plrs_alive.has(i.dti):
			hit_list.append(i)
			i.on_hurt(2 * mult / stats["b"]["amt"])
			i.knockback(global_position.angle_to_point(i.global_position), 1 + (.25 * (mult - 1)))
