extends Node2D

const ROWS = 5
const COLUMNS = 24
const BRICK_SIZE = Vector2(18, 18)
const GAP = 6
const TOP = 90
const ROW_TILES = [Vector2i(13, 0), Vector2i(9, 0), Vector2i(16, 0), Vector2i(6, 0), Vector2i(6, 1)]
const ROW_COLORS = [Color("#DD442C"), Color("#F4B41B"), Color("#2EB082"), Color("#CB815E"), Color("#9F5A52")]
const MAX_LIVES = 3
const SHAKE_DECAY = 30.0

@export var heart_full: Texture2D
@export var heart_empty: Texture2D
@export var juice_shake = true
@export var juice_hit_stop = true

var brick_scene = preload("res://scenes/brick.tscn")
var score = 0
var lives = MAX_LIVES
var bricks_left = 0
var game_over = false
var shake_strength = 0.0

@onready var bricks = $Bricks
@onready var ball = $Ball
@onready var camera = $Camera2D
@onready var score_label = $HUD/ScoreLabel
@onready var hearts = $HUD/Hearts
@onready var message_label = $HUD/MessageLabel
@onready var break_sound = $BreakSound
@onready var lose_sound = $LoseSound
@onready var win_sound = $WinSound


func _ready():
	create_bricks()
	update_labels()
	show_message("Press Space to launch")


func _process(delta):
	# Camera shake: a random offset that fades out over time.
	shake_strength = move_toward(shake_strength, 0.0, SHAKE_DECAY * delta)
	camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))

	if game_over and Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func create_bricks():
	# Center the grid horizontally on the screen.
	var grid_width = COLUMNS * BRICK_SIZE.x + (COLUMNS - 1) * GAP
	var left = (get_viewport_rect().size.x - grid_width) / 2 + BRICK_SIZE.x / 2

	for row in range(ROWS):
		for column in range(COLUMNS):
			var brick = brick_scene.instantiate()
			brick.position.x = left + column * (BRICK_SIZE.x + GAP)
			brick.position.y = TOP + row * (BRICK_SIZE.y + GAP)
			brick.tile = ROW_TILES[row]
			brick.color = ROW_COLORS[row]
			brick.points = (ROWS - row) * 10
			brick.destroyed.connect(_on_brick_destroyed)
			bricks.add_child(brick)
			bricks_left += 1


func update_labels():
	score_label.text = "Score: " + str(score)
	# One heart per life: full while the life is left, empty once it is lost.
	for i in range(hearts.get_child_count()):
		var heart = hearts.get_child(i)
		if i < lives:
			heart.texture = heart_full
		else:
			heart.texture = heart_empty


func show_message(text):
	message_label.text = text
	message_label.show()
	message_label.scale = Vector2(0.5, 0.5)
	var tween = create_tween()
	tween.tween_property(message_label, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func shake(strength):
	if juice_shake:
		shake_strength = strength


func hit_stop(duration):
	# Freeze the whole game for a split second, so the hit feels heavy.
	if not juice_hit_stop:
		return
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0


func pop(control):
	# A small bounce of a HUD element, so the eye notices the change.
	control.scale = Vector2(1.4, 1.4)
	var tween = create_tween()
	tween.tween_property(control, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func end_game(text):
	game_over = true
	ball.stop()
	show_message(text + "\nPress Enter to restart")


func _on_brick_destroyed(points):
	score += points
	bricks_left -= 1
	update_labels()
	break_sound.pitch_scale = randf_range(0.9, 1.2)
	break_sound.play()
	shake(2.5)
	hit_stop(0.04)
	pop(score_label)
	if bricks_left == 0:
		win_sound.play()
		end_game("You win")


func _on_ball_launched():
	message_label.hide()


func _on_death_zone_body_entered(_body):
	lives -= 1
	update_labels()
	pop(hearts.get_child(lives))
	lose_sound.play()
	shake(8.0)
	if lives == 0:
		end_game("Game over")
	else:
		ball.reset()
		show_message("Press Space to launch")
