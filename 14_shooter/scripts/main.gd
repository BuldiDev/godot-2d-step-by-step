extends Node2D

const SPAWN_MARGIN = 16
const SPAWN_Y = -16
const SHAKE_DECAY = 20.0

@export var bullet_scene: PackedScene
@export var enemy_scene: PackedScene
@export var explosion_scene: PackedScene
@export var screen_shake_enabled = true
@export var hit_stop_enabled = true

var score = 0
var lives = 3
var game_over = false
var shake_strength = 0.0

@onready var player = $Player
@onready var camera = $Camera2D
@onready var bullets = $Bullets
@onready var enemies = $Enemies
@onready var spawn_timer = $SpawnTimer
@onready var hit_stop_timer = $HitStopTimer
@onready var explosion_sound = $ExplosionSound
@onready var hit_sound = $HitSound
@onready var score_label = $HUD/ScoreLabel
@onready var lives_label = $HUD/LivesLabel
@onready var message_label = $HUD/MessageLabel


func _ready():
	# A hit-stop could still be active when the scene restarts.
	Engine.time_scale = 1.0
	message_label.hide()
	update_hud()


func _process(delta):
	# Screen shake: move the camera by a random amount that fades to zero.
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
	shake_strength = move_toward(shake_strength, 0.0, SHAKE_DECAY * delta)

	if game_over and Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func update_hud():
	score_label.text = str(score)
	lives_label.text = "x" + str(lives)


func pop(label):
	# Make a label bigger for an instant, then ease it back to normal size.
	label.scale = Vector2(1.3, 1.3)
	var tween = create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func shake(strength):
	if screen_shake_enabled:
		shake_strength = max(shake_strength, strength)


func hit_stop():
	if hit_stop_enabled:
		# Almost freeze the game; HitStopTimer ignores the time scale.
		Engine.time_scale = 0.05
		hit_stop_timer.start()


func spawn_explosion(where):
	var explosion = explosion_scene.instantiate()
	explosion.position = where
	add_child(explosion)


func end_game():
	game_over = true
	spawn_timer.stop()
	spawn_explosion(player.global_position)
	player.queue_free()
	message_label.show()
	pop(message_label)


func _on_player_shot(bullet_position):
	var bullet = bullet_scene.instantiate()
	bullet.position = bullet_position
	bullets.add_child(bullet)


func _on_spawn_timer_timeout():
	var enemy = enemy_scene.instantiate()
	var screen_width = get_viewport_rect().size.x
	enemy.position = Vector2(randf_range(SPAWN_MARGIN, screen_width - SPAWN_MARGIN), SPAWN_Y)
	enemy.destroyed.connect(_on_enemy_destroyed)
	enemies.add_child(enemy)
	# A little faster every time, but never faster than 0.35 s.
	spawn_timer.wait_time = max(0.35, spawn_timer.wait_time - 0.01)


func _on_enemy_destroyed(enemy_position):
	score += 10
	update_hud()
	pop(score_label)
	spawn_explosion(enemy_position)
	explosion_sound.pitch_scale = randf_range(0.85, 1.15)
	explosion_sound.play()
	shake(2.0)


func _on_player_hit():
	lives -= 1
	update_hud()
	pop(lives_label)
	hit_sound.play()
	shake(5.0)
	hit_stop()
	if lives <= 0:
		end_game()


func _on_hit_stop_timer_timeout():
	Engine.time_scale = 1.0
