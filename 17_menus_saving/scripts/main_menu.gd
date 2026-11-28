extends Control

@export var animate = true

@onready var menu = $Menu
@onready var logo = $Menu/Logo
@onready var best_label = $Menu/BestRow/BestLabel
@onready var play_button = $Menu/PlayButton
@onready var quit_button = $Menu/QuitButton


func _ready():
	best_label.text = "Best: " + str(Game.best_score)
	# A web page cannot be closed by the game, so we hide Quit there
	if OS.has_feature("web"):
		quit_button.hide()
	play_button.grab_focus()
	if animate:
		play_entrance()


func play_entrance():
	# The whole menu rises and fades in
	menu.modulate.a = 0.0
	menu.position.y += 16
	var tween = create_tween().set_parallel()
	tween.tween_property(menu, "modulate:a", 1.0, 0.4)
	tween.tween_property(menu, "position:y", menu.position.y - 16, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# The logo breathes forever
	logo.pivot_offset_ratio = Vector2(0.5, 0.5)
	var breath = create_tween().set_loops()
	breath.tween_property(logo, "scale", Vector2(1.06, 1.06), 0.8).set_trans(Tween.TRANS_SINE)
	breath.tween_property(logo, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_SINE)


func _on_play_button_pressed():
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_settings_button_pressed():
	get_tree().change_scene_to_file("res://scenes/settings.tscn")


func _on_quit_button_pressed():
	Game.stop_sounds()
	get_tree().quit()
