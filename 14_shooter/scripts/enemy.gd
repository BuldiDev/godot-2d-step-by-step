extends Area2D

signal destroyed(enemy_position)

# The small planes of ships_packed.png (4 columns, 6 rows).
const PLANE_FRAMES = [5, 6, 7, 9, 10, 11]

@export var min_speed = 40.0
@export var max_speed = 70.0
@export var max_drift = 12.0
@export var health = 2
@export var hit_flash_enabled = true

var speed = 0.0
var drift = 0.0

@onready var sprite = $Sprite2D


func _ready():
	# Every enemy picks its own plane, speed and drift, so the wave feels less robotic.
	sprite.frame = PLANE_FRAMES.pick_random()
	speed = randf_range(min_speed, max_speed)
	drift = randf_range(-max_drift, max_drift)
	# Turn the nose towards the direction of flight.
	sprite.rotation = Vector2(drift, speed).angle() - PI / 2

	# Pop in: grow from nothing with a small overshoot.
	sprite.scale = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(delta):
	position += Vector2(drift, speed) * delta


func take_hit():
	health -= 1
	if health <= 0:
		explode()
	elif hit_flash_enabled:
		flash()


func flash():
	# Values above 1 make the sprite brighter than its texture: a white flash.
	sprite.modulate = Color(4, 4, 4)
	sprite.scale = Vector2(1.3, 0.7)
	# A small knockback: the bullet pushes the enemy up a little.
	position.y -= 3
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.12)
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func explode():
	# Two bullets can hit in the same frame: explode only once.
	if is_queued_for_deletion():
		return
	destroyed.emit(global_position)
	queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
