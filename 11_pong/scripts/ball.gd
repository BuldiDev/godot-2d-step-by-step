extends CharacterBody2D

const START_SPEED = 112.0
const SPEED_UP = 10.0
const MAX_SPEED = 275.0
const MAX_ANGLE_DEGREES = 60.0
const SERVE_ANGLE_DEGREES = 30.0
const HIT_STOP_TIME = 0.05

@export var effects_enabled = true

var speed = START_SPEED

@onready var sprite = $Sprite2D
@onready var trail = $CPUParticles2D
@onready var hit_sound = $HitSound
@onready var wall_sound = $WallSound


func _physics_process(delta):
	var collision = move_and_collide(velocity * delta)
	if collision:
		var other = collision.get_collider()
		if other.is_in_group("paddles"):
			bounce_off_paddle(other)
		else:
			velocity = velocity.bounce(collision.get_normal())
			play_with_random_pitch(wall_sound)
		squash()


func serve(direction_x):
	# Start towards the left (-1) or the right (1), with a random angle.
	speed = START_SPEED
	var angle = deg_to_rad(randf_range(-SERVE_ANGLE_DEGREES, SERVE_ANGLE_DEGREES))
	velocity = Vector2(direction_x * cos(angle), sin(angle)) * speed


func reset():
	# Back to the center, standing still.
	position = get_viewport_rect().size / 2
	velocity = Vector2.ZERO
	trail.restart()


func bounce_off_paddle(paddle):
	speed = min(speed + SPEED_UP, MAX_SPEED)
	# -1 at the top edge of the paddle, 0 at the center, 1 at the bottom edge.
	var offset = (position.y - paddle.position.y) / paddle.HALF_HEIGHT
	offset = clamp(offset, -1.0, 1.0)
	var angle = offset * deg_to_rad(MAX_ANGLE_DEGREES)
	# Go back the way we came, horizontally.
	var direction_x = -sign(velocity.x)
	velocity = Vector2(direction_x * cos(angle), sin(angle)) * speed
	paddle.hit()
	play_with_random_pitch(hit_sound)
	if effects_enabled:
		hit_stop()


func play_with_random_pitch(player):
	player.pitch_scale = randf_range(0.9, 1.1)
	player.play()


func squash():
	if not effects_enabled:
		return
	sprite.scale = Vector2(1.5, 0.6)
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hit_stop():
	# Freeze the game for a split second to make the hit feel heavy.
	Engine.time_scale = 0.05
	await get_tree().create_timer(HIT_STOP_TIME, true, false, true).timeout
	Engine.time_scale = 1.0
