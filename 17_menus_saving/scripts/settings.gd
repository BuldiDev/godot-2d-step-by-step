extends Control

@onready var volume_label = $Panel/Menu/VolumeLabel
@onready var volume_slider = $Panel/Menu/VolumeSlider
@onready var best_label = $Panel/Menu/BestLabel


func _ready():
	# set_value_no_signal() changes the slider without emitting value_changed
	volume_slider.set_value_no_signal(Game.volume)
	update_labels()
	volume_slider.grab_focus()


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		Game.play_back()
		go_back()


func update_labels():
	volume_label.text = "Volume: " + str(roundi(Game.volume * 100)) + "%"
	best_label.text = "Best: " + str(Game.best_score)


func go_back():
	Game.save_game()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_volume_slider_value_changed(value):
	Game.set_volume(value)
	update_labels()
	Game.play_click()


func _on_reset_button_pressed():
	Game.reset_best_score()
	update_labels()


func _on_back_button_pressed():
	go_back()
