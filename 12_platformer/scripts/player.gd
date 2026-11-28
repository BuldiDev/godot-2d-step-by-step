extends CharacterBody2D

signal died

const SPEED = 100.0
const ACCELERATION = 700.0
const JUMP_VELOCITY = -260.0
const GRAVITY = 600.0
const COYOTE_TIME = 0.1
const SHAKE_DECAY = 15.0

@export var juice_squash = true
@export var juice_dust = true
@export var juice_shake = true
@export var juice_hit_stop = true

var coyote_timer = 0.0
var was_on_floor = true
var start_position = Vector2.ZERO
var shake_strength = 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var camera = $Camera2D
@onready var dust_particles = $DustParticles
@onready var death_particles = $DeathParticles
@onready var respawn_timer = $RespawnTimer
@onready var jump_sound = $JumpSound
@onready var land_sound = $LandSound
@onready var hit_sound = $HitSound


func _ready():
	# Remember where the level starts, so we can respawn here.
	start_position = global_position


func _physics_process(delta):
	# Gravity pulls the player down while in the air.
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Coyote time: a short grace period after leaving a ledge.
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta

	if Input.is_action_just_pressed("jump") and coyote_timer > 0:
		jump()

	# Run left and right, speeding up and slowing down smoothly.
	var direction = Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)

	move_and_slide()

	# The frame we touch the ground again.
	if is_on_floor() and not was_on_floor:
		land()
	was_on_floor = is_on_floor()

	update_animation(direction)


func _process(delta):
	# Camera shake: a random offset that fades out over time.
	shake_strength = move_toward(shake_strength, 0.0, SHAKE_DECAY * delta)
	camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))


func jump():
	velocity.y = JUMP_VELOCITY
	coyote_timer = 0.0
	jump_sound.pitch_scale = randf_range(0.9, 1.1)
	jump_sound.play()
	if juice_squash:
		squash(Vector2(0.7, 1.35))


func land():
	land_sound.play()
	if juice_dust:
		dust_particles.restart()
	if juice_squash:
		squash(Vector2(1.35, 0.7))


func squash(start_scale):
	# Deform the sprite at once, then let it spring back to normal.
	animated_sprite.scale = start_scale
	var tween = create_tween()
	tween.tween_property(animated_sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func update_animation(direction):
	# Face the direction we are moving in.
	if direction != 0:
		animated_sprite.flip_h = direction < 0

	if not is_on_floor():
		animated_sprite.play("jump")
	elif direction != 0:
		animated_sprite.play("walk")
	else:
		animated_sprite.play("idle")


func die():
	# Ignore any hit while the player is frozen: waiting to respawn, or the game is over.
	if not is_physics_processing():
		return
	set_physics_process(false)
	animated_sprite.hide()
	death_particles.restart()
	hit_sound.play()
	if juice_shake:
		shake_strength = 4.0
	if juice_hit_stop:
		hit_stop(0.1)
	respawn_timer.start()
	died.emit()


func hit_stop(duration):
	# Freeze the whole game for a split second, so the hit feels heavy.
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0


func stop():
	# Called by Main when the game ends: no more input, no more respawn.
	set_physics_process(false)
	respawn_timer.stop()
	animated_sprite.play("idle")


func _on_respawn_timer_timeout():
	global_position = start_position
	velocity = Vector2.ZERO
	camera.reset_smoothing()
	animated_sprite.show()
	set_physics_process(true)
