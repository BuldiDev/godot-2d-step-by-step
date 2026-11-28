extends CharacterBody2D

const SPEED = 350.0
const HALF_WIDTH = 27.0

@export var juice_squash = true

@onready var sprite = $Sprite2D


func _physics_process(_delta):
	var direction = Input.get_axis("move_left", "move_right")
	velocity = Vector2(direction * SPEED, 0)
	move_and_slide()


func squash():
	if not juice_squash:
		return
	# Flatten the paddle for an instant, then let it wobble back.
	sprite.scale = Vector2(1.15, 0.6)
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
