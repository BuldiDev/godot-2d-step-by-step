extends Area2D

signal shot(bullet_position)
signal hit

const EDGE_MARGIN = Vector2(14, 16)

@export var speed = 110.0
@export var tilt = 0.2
@export var blink_count = 6
@export var muzzle_flash_enabled = true
@export var recoil_enabled = true

var invulnerable = false

@onready var sprite = $Sprite2D
@onready var shoot_point = $ShootPoint
@onready var muzzle_flash = $ShootPoint/MuzzleFlash
@onready var shoot_timer = $ShootTimer
@onready var shoot_sound = $ShootSound


func _physics_process(delta):
	# Read the four movement actions as one direction vector.
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += direction * speed * delta

	# Keep the ship inside the screen.
	var screen_size = get_viewport_rect().size
	position = position.clamp(EDGE_MARGIN, screen_size - EDGE_MARGIN)

	# Lean a little towards the side we are moving to.
	sprite.rotation = lerp(sprite.rotation, direction.x * tilt, 10.0 * delta)

	# Hold the shoot key to fire, but only when the cooldown is over.
	if Input.is_action_pressed("shoot") and shoot_timer.is_stopped():
		shoot()


func shoot():
	shot.emit(shoot_point.global_position)
	shoot_timer.start()

	# A slightly different pitch every time keeps the sound from getting boring.
	shoot_sound.pitch_scale = randf_range(0.9, 1.1)
	shoot_sound.play()

	if muzzle_flash_enabled:
		# Pop the flash to full size, then shrink it to nothing.
		muzzle_flash.scale = Vector2.ONE
		var flash_tween = create_tween()
		flash_tween.tween_property(muzzle_flash, "scale", Vector2.ZERO, 0.08)

	if recoil_enabled:
		# Squash the ship for an instant, then let it spring back.
		sprite.scale = Vector2(1.2, 0.8)
		var recoil_tween = create_tween()
		recoil_tween.tween_property(sprite, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func start_invulnerability():
	invulnerable = true
	# Blink: fade out and back in, several times in a row.
	var tween = create_tween()
	tween.set_loops(blink_count)
	tween.tween_property(self, "modulate:a", 0.2, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	tween.finished.connect(_on_blink_tween_finished)


func _on_blink_tween_finished():
	invulnerable = false


func _on_area_entered(area):
	if invulnerable:
		return
	if area.is_in_group("enemies"):
		area.explode()
		hit.emit()
		start_invulnerability()
