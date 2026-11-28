extends Area2D

signal collected

const MARGIN = 32

@export var effects_enabled = true

var is_collected = false

@onready var sprite = $AnimatedSprite2D
@onready var particles = $CPUParticles2D
@onready var collect_sound = $CollectSound


func _ready():
	pop_in()


func pop_in():
	if not effects_enabled:
		sprite.scale = Vector2.ONE
		return
	# Grow from nothing to full size, with a small overshoot.
	sprite.scale = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func respawn():
	# Jump to a random place inside the yard, away from the walls.
	var screen_size = get_viewport_rect().size
	position.x = randf_range(MARGIN, screen_size.x - MARGIN)
	position.y = randf_range(MARGIN, screen_size.y - MARGIN)
	is_collected = false
	pop_in()


func _on_body_entered(_body):
	if is_collected:
		return
	is_collected = true
	collected.emit()
	collect_sound.pitch_scale = randf_range(0.9, 1.3)
	collect_sound.play()
	if effects_enabled:
		particles.restart()
		# Shrink away, then respawn.
		var tween = create_tween()
		tween.tween_property(sprite, "scale", Vector2.ZERO, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_callback(respawn)
	else:
		respawn()
