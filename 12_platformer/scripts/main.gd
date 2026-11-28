extends Node2D

const MAX_LIVES = 3

@export var heart_full: Texture2D
@export var heart_empty: Texture2D

var coins_collected = 0
var coins_total = 0
var lives = MAX_LIVES
var game_ended = false

@onready var player = $Player
@onready var coins_label = $HUD/CoinsLabel
@onready var hearts = $HUD/Hearts
@onready var message_label = $HUD/MessageLabel
@onready var coin_sound = $CoinSound
@onready var win_sound = $WinSound
@onready var game_over_sound = $GameOverSound


func _ready():
	# Find every coin in the level and listen to its "collected" signal.
	var coins = get_tree().get_nodes_in_group("coins")
	coins_total = coins.size()
	for coin in coins:
		coin.collected.connect(_on_coin_collected)
	update_coins_label()
	update_hearts()


func _process(_delta):
	if game_ended and Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func update_coins_label():
	coins_label.text = "Coins: " + str(coins_collected) + " / " + str(coins_total)


func update_hearts():
	# One heart per life: full while the life is left, empty once it is lost.
	for i in range(hearts.get_child_count()):
		var heart = hearts.get_child(i)
		if i < lives:
			heart.texture = heart_full
		else:
			heart.texture = heart_empty


func end_game(text):
	game_ended = true
	player.stop()
	message_label.text = text + "\nPress Enter to restart"
	message_label.show()
	message_label.scale = Vector2(0.5, 0.5)
	var tween = create_tween()
	tween.tween_property(message_label, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_coin_collected():
	coins_collected += 1
	update_coins_label()
	coin_sound.pitch_scale = randf_range(0.95, 1.1)
	coin_sound.play()
	# A small bounce of the label, so the eye notices the change.
	coins_label.scale = Vector2(1.3, 1.3)
	var tween = create_tween()
	tween.tween_property(coins_label, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_player_died():
	lives -= 1
	update_hearts()
	# The heart we just lost jumps and settles, so the eye notices it.
	var lost_heart = hearts.get_child(lives)
	lost_heart.scale = Vector2(1.6, 1.6)
	var tween = create_tween()
	tween.tween_property(lost_heart, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if lives == 0:
		game_over_sound.play()
		end_game("Game over")


func _on_flag_body_entered(_body):
	if game_ended:
		return
	win_sound.play()
	end_game("Level complete")


func _on_death_zone_body_entered(body):
	body.die()
