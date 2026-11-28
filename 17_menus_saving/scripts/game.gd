extends Node

# Global data and services, available everywhere as "Game"

const SAVE_PATH = "user://save.cfg"

var last_score = 0
var best_score = 0
var volume = 0.8

var click_player
var confirm_player
var back_player


func _ready():
	# Keep working while the game is paused, so menu sounds still play
	process_mode = Node.PROCESS_MODE_ALWAYS
	click_player = add_sound(preload("res://assets/sounds/click_001.ogg"))
	confirm_player = add_sound(preload("res://assets/sounds/confirmation_001.ogg"))
	back_player = add_sound(preload("res://assets/sounds/back_001.ogg"))
	load_game()
	apply_volume()


func add_sound(stream):
	# Create an AudioStreamPlayer from code and keep it as a child
	var player = AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	return player


func submit_score(score):
	# Returns true when the score is a new record
	last_score = score
	if score > best_score:
		best_score = score
		save_game()
		return true
	return false


func reset_best_score():
	best_score = 0
	save_game()


func set_volume(value):
	volume = value
	apply_volume()


func apply_volume():
	var bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(volume))
	AudioServer.set_bus_mute(bus, volume <= 0.0)


func play_click(pitch = 1.0):
	click_player.pitch_scale = pitch * randf_range(0.95, 1.05)
	click_player.play()


func play_confirm():
	confirm_player.play()


func play_back():
	back_player.play()


func stop_sounds():
	# A sound still playing when the game closes is reported as a leak
	click_player.stop()
	confirm_player.stop()
	back_player.stop()


func save_game():
	var config = ConfigFile.new()
	config.set_value("scores", "best_score", best_score)
	config.set_value("audio", "volume", volume)
	config.save(SAVE_PATH)


func load_game():
	var config = ConfigFile.new()
	var error = config.load(SAVE_PATH)
	if error != OK:
		return  # first launch: there is no file yet
	best_score = config.get_value("scores", "best_score", 0)
	volume = config.get_value("audio", "volume", 0.8)
