extends Node

var curr_sounds = {}
var looped = {}

func play_sound(s: String, pitch: float = 1.0, loop: bool = false, volume: float = 0.0, n: String = ""):
	var sfx = AudioStreamPlayer.new()
	if !loop:
		if n == "": n = "sfx" + str(curr_sounds.size())
		curr_sounds[n] = sfx
	else:
		if n == "": n = "sfx" + str(looped.size())
		looped[n] = sfx
		
	sfx.stream = load(s)
	sfx.volume_db = volume
	add_child(sfx)
	sfx.play()
	sfx.finished.connect(func():
		if !loop:
			curr_sounds.erase(sfx)
			sfx.queue_free()
		)

func stop_sound(n: String):
	if curr_sounds.has(n):
		var sfx : AudioStreamPlayer = curr_sounds[n]
		curr_sounds.erase(n)
		sfx.queue_free()
	elif looped.has(n):
		var sfx : AudioStreamPlayer = looped[n]
		looped.erase(n)
		sfx.queue_free()
