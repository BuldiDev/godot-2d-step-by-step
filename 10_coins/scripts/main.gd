extends Node2D

@export var effects_enabled = true

var score = 0
var is_game_over = false

@onready var player = $Player
@onready var game_timer = $GameTimer
@onready var time_up_sound = $TimeUpSound
@onready var score_label = $HUD/ScoreLabel
@onready var time_label = $HUD/TimeLabel
@onready var message_label = $HUD/MessageLabel


func _ready():
	# Listen to the "collected" signal of every coin.
	for coin in get_tree().get_nodes_in_group("coins"):
		coin.collected.connect(_on_coin_collected)
	update_score_label()


func _process(_delta):
	time_label.text = "Time: " + str(ceili(game_timer.time_left))
	if is_game_over and Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func update_score_label():
	score_label.text = "Score: " + str(score)


func bump_score_label():
	# Grow from the middle of the left edge, so the text stays in place.
	score_label.pivot_offset = Vector2(0, score_label.size.y / 2)
	score_label.scale = Vector2(1.4, 1.4)
	var tween = create_tween()
	tween.tween_property(score_label, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func show_message(text):
	message_label.text = text
	message_label.show()
	if effects_enabled:
		# Pop the message in from the center of the screen.
		message_label.pivot_offset = message_label.size / 2
		message_label.scale = Vector2(0.5, 0.5)
		var tween = create_tween()
		tween.tween_property(message_label, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_coin_collected():
	score += 1
	update_score_label()
	if effects_enabled:
		bump_score_label()


func _on_game_timer_timeout():
	is_game_over = true
	player.set_physics_process(false)
	get_tree().call_group("coins", "hide")
	time_up_sound.play()
	show_message("Time's up!\nScore: " + str(score) + "\nPress Enter to restart")
