extends CharacterBody2D

const HALF_HEIGHT = 18.0
const CPU_DEADZONE = 4.0
const FLASH_COLOR = Color(4, 4, 4)

@export var up_action = "p1_up"
@export var down_action = "p1_down"
@export var speed = 150.0
@export var is_cpu = false
@export var cpu_skill = 0.75
@export var ball: Node2D
@export var effects_enabled = true

@onready var sprite = $Sprite2D


func _physics_process(_delta):
	var direction = 0.0
	if is_cpu:
		direction = cpu_direction()
	else:
		# -1 when "up" is held, 1 when "down" is held, 0 otherwise.
		direction = Input.get_axis(up_action, down_action)
	velocity = Vector2(0, direction * speed)
	move_and_slide()


func cpu_direction():
	# Follow the ball, a little slower than a human could.
	if ball == null:
		return 0.0
	var difference = ball.position.y - position.y
	if abs(difference) < CPU_DEADZONE:
		return 0.0
	return sign(difference) * cpu_skill


func hit():
	if not effects_enabled:
		return
	# Flash white and squash, then go back to normal.
	sprite.modulate = FLASH_COLOR
	sprite.scale = Vector2(1.6, 0.9)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.25)
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
