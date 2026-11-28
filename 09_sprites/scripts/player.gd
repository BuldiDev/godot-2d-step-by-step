extends Node2D

# Walking speed, in pixels per second of our 320 x 180 world.
const SPEED = 60.0
# How many pixels the sprite rises during a hop.
const HOP_HEIGHT = 6

var is_hopping = false

@onready var animated_sprite = $AnimatedSprite2D


func _physics_process(delta):
	# -1 when moving left, 1 when moving right, 0 when standing still.
	var direction = Input.get_axis("move_left", "move_right")
	position.x += direction * SPEED * delta
	# Keep the character inside the screen.
	var half_width = 10
	position.x = clamp(position.x, half_width, get_viewport_rect().size.x - half_width)

	# The artwork looks to the left: flip it when walking right.
	if direction > 0:
		animated_sprite.flip_h = true
	elif direction < 0:
		animated_sprite.flip_h = false

	# While hopping, let the one-shot animation finish first.
	if is_hopping:
		return

	if Input.is_action_just_pressed("jump"):
		is_hopping = true
		animated_sprite.offset.y = -HOP_HEIGHT
		animated_sprite.play("hop")
	elif direction != 0:
		animated_sprite.play("walk")
	else:
		animated_sprite.play("idle")


func _on_animated_sprite_2d_animation_finished():
	# "hop" does not loop, so this runs once when it ends.
	if animated_sprite.animation == "hop":
		is_hopping = false
		animated_sprite.offset.y = 0
