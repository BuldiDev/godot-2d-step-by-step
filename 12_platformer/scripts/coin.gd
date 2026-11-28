extends Area2D

signal collected

@export var juice_pop = true

@onready var animated_sprite = $AnimatedSprite2D
@onready var sparkle_particles = $SparkleParticles


func _on_body_entered(_body):
	collected.emit()
	# Stop detecting bodies, so the coin cannot be collected twice.
	set_deferred("monitoring", false)
	sparkle_particles.restart()

	if not juice_pop:
		animated_sprite.hide()
		get_tree().create_timer(0.6).timeout.connect(queue_free)
		return

	# Coin pop: jump up, grow and fade out, then disappear.
	animated_sprite.z_index = 1
	var tween = create_tween().set_parallel(true)
	tween.tween_property(animated_sprite, "position:y", -16.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(animated_sprite, "scale", Vector2(1.8, 1.8), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(animated_sprite, "modulate:a", 0.0, 0.35)
	tween.chain().tween_interval(0.3)
	tween.chain().tween_callback(queue_free)
