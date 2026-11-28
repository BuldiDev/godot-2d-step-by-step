extends Node2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var particles = $Particles


func _ready():
	# Start the flipbook and the burst as soon as the explosion enters the scene.
	animated_sprite.play("explode")
	particles.emitting = true


func _on_animated_sprite_2d_animation_finished():
	# The last frame has been shown: hide the flipbook.
	animated_sprite.hide()


func _on_particles_finished():
	# The particles are gone too: remove the whole explosion.
	queue_free()
