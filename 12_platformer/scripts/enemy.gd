extends CharacterBody2D

const SPEED = 25.0
const GRAVITY = 600.0
const RAY_OFFSET = 8.0

var direction = -1

@onready var ray_cast = $RayCast2D


func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Turn around at a wall, or when there is no ground ahead.
	if is_on_floor() and (is_on_wall() or not ray_cast.is_colliding()):
		direction = -direction

	velocity.x = direction * SPEED
	move_and_slide()

	# Keep the ray in front of the enemy, on the side it is walking towards.
	ray_cast.position.x = RAY_OFFSET * direction
	ray_cast.force_raycast_update()


func _on_damage_zone_body_entered(body):
	body.die()
