extends Node2D

const WIN_SCORE = 5
const SHAKE_DECAY = 16.0
const DIGIT_FRAME = 160

@export var effects_enabled = true
@export var shake_strength = 5.0

var left_score = 0
var right_score = 0
var serve_direction = 1.0
var shake = 0.0
var is_game_over = false

@onready var ball = $Ball
@onready var serve_timer = $ServeTimer
@onready var camera = $Camera2D
@onready var goal_sound = $GoalSound
@onready var left_score_digit = $HUD/LeftScoreDigit
@onready var right_score_digit = $HUD/RightScoreDigit
@onready var message_label = $HUD/MessageLabel


func _ready():
	update_score_digits()


func _process(delta):
	if shake > 0.0:
		# Move the camera to a random offset that gets smaller every frame.
		shake = move_toward(shake, 0.0, SHAKE_DECAY * delta)
		camera.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	if is_game_over and Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func update_score_digits():
	# The digits 0 to 9 are the frames 160 to 169 of the tile sheet.
	left_score_digit.frame = DIGIT_FRAME + left_score
	right_score_digit.frame = DIGIT_FRAME + right_score


func bump(digit):
	digit.scale = Vector2(1.5, 1.5)
	var tween = create_tween()
	tween.tween_property(digit, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func goal_scored(digit):
	update_score_digits()
	goal_sound.play()
	ball.reset()
	if effects_enabled:
		shake = shake_strength
		bump(digit)
	if left_score >= WIN_SCORE:
		end_game("Left player wins")
	elif right_score >= WIN_SCORE:
		end_game("Right player wins")
	else:
		serve_timer.start()


func end_game(text):
	is_game_over = true
	message_label.text = text + "\nPress Enter to restart"
	message_label.show()


func _on_serve_timer_timeout():
	ball.serve(serve_direction)


func _on_left_goal_zone_body_entered(_body):
	right_score += 1
	# The next serve goes towards the player who conceded the point.
	serve_direction = -1.0
	goal_scored(right_score_digit)


func _on_right_goal_zone_body_entered(_body):
	left_score += 1
	serve_direction = 1.0
	goal_scored(left_score_digit)
