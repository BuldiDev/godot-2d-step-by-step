extends CharacterBody2D

const ACCELERATION = 750.0
const SQUASH_SPEED = 14.0
const SQUASH_AMOUNT = 0.1

@export var speed = 100.0
@export var smooth_movement = true
@export var squash_enabled = true

var squash_time = 0.0

@onready var sprite = $AnimatedSprite2D


func _physics_process(delta):
	# A vector from the four move actions, never longer than 1.
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if smooth_movement:
		# Reach the target velocity gradually: no instant starts and stops.
		velocity = velocity.move_toward(direction * speed, ACCELERATION * delta)
	else:
		velocity = direction * speed
	move_and_slide()
	update_animation(direction)
	if squash_enabled:
		animate_sprite(direction, delta)


func update_animation(direction):
	if direction == Vector2.ZERO:
		sprite.play("idle")
	else:
		sprite.play("walk")
	# Face left or right, but keep the last side when moving straight up or down.
	if direction.x != 0.0:
		sprite.flip_h = direction.x < 0.0


func animate_sprite(direction, delta):
	if direction != Vector2.ZERO:
		# Wobble between wide and tall while walking.
		squash_time += SQUASH_SPEED * delta
		var squash = sin(squash_time) * SQUASH_AMOUNT
		sprite.scale = Vector2(1.0 + squash, 1.0 - squash)
	else:
		# Standing still: ease back to the normal shape.
		squash_time = 0.0
		sprite.scale = sprite.scale.lerp(Vector2.ONE, 10.0 * delta)
