extends Node2D

var spawnE = false

@export var enemy_types = [
	"r", "f"
]

var e_spawns = {
	"r" : [Vector2(-280.0, 112.0), Vector2(280.0, 112.0)],
	"f" : [Vector2(-280.0, -152.0), Vector2(280.0, 112.0)]
}

var bgs = [
	preload("res://assets/scenes/backgrounds/backyard.tscn"), 
	preload("res://assets/scenes/backgrounds/test_chamber_d.tscn"), 
	preload("res://assets/scenes/backgrounds/test_chamber_l.tscn"),
	]

var alive_plrs = []
var dead_plrs = []

func _ready() -> void:
	Game.state = "playing"
	var bg = bgs[randi_range(0, bgs.size() - 1)].instantiate()
	add_child(bg)
	bg.z_index = -1
	for i in Global.devices:
		Global.new_player(i)

func _physics_process(_delta: float) -> void:
	var e = get_tree().get_nodes_in_group("enemy")
	if not e and spawnE:
		spawn_enemy()

func spawn_enemy():
	var e = enemy_types[randi() % enemy_types.size()]
	var new_e = Global.enemy_types[e].instantiate()
	
	add_child(new_e)
	new_e.global_position = Vector2(randf_range(e_spawns[e][0].x, e_spawns[e][1].x), randf_range(e_spawns[e][0].y, e_spawns[e][1].y))
