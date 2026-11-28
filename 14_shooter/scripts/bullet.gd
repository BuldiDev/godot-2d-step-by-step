extends Area2D

@export var speed = 240.0


func _physics_process(delta):
	# Bullets fly straight up: y decreases going up.
	position.y -= speed * delta


func _on_area_entered(area):
	if area.is_in_group("enemies"):
		area.take_hit()
		queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
