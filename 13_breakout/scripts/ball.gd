extends CharacterBody2D

signal launched

const START_SPEED = 220.0
const MAX_SPEED = 450.0
const SPEED_UP = 6.0
const MAX_BOUNCE_ANGLE = 60.0

@export var paddle: Node2D
@export var juice_trail = true

var speed = START_SPEED
var is_launched = false

@onready var trail_particles = $TrailParticles
@onready var bounce_sound = $BounceSound


func _physics_process(delta):
	if not is_launched:
		# Wait on top of the paddle until the player launches the ball.
		position = paddle.position + Vector2(0, -16)
		if Input.is_action_just_pressed("launch"):
			launch()
		return

	var collision = move_and_collide(velocity * delta)
	if collision:
		bounce(collision)


func launch():
	is_launched = true
	speed = START_SPEED
	# Start upwards, with a small random tilt to the left or right.
	velocity = Vector2(randf_range(-0.5, 0.5), -1).normalized() * speed
	trail_particles.emitting = juice_trail
	launched.emit()


func bounce(collision):
	var collider = collision.get_collider()
	if collider.is_in_group("paddles"):
		bounce_off_paddle(collider)
		collider.squash()
	else:
		# Walls and bricks: reflect the velocity like a mirror.
		velocity = velocity.bounce(collision.get_normal())
	if collider.is_in_group("bricks"):
		collider.hit()
		speed = min(speed + SPEED_UP, MAX_SPEED)
		velocity = velocity.normalized() * speed
	bounce_sound.pitch_scale = randf_range(0.9, 1.15)
	bounce_sound.play()


func bounce_off_paddle(paddle_body):
	# -1 on the left end of the paddle, 0 in the middle, 1 on the right end.
	var hit_point = (position.x - paddle_body.position.x) / paddle_body.HALF_WIDTH
	hit_point = clamp(hit_point, -1.0, 1.0)
	var angle = deg_to_rad(hit_point * MAX_BOUNCE_ANGLE)
	velocity = Vector2(sin(angle), -cos(angle)) * speed


func reset():
	# Back on the paddle, waiting for a new launch.
	is_launched = false
	velocity = Vector2.ZERO
	trail_particles.emitting = false


func stop():
	reset()
	hide()
	set_physics_process(false)
