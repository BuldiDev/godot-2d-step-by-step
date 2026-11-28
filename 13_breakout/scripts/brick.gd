extends StaticBody2D

signal destroyed(points)

const TILE_SIZE = 18

@export var juice_particles = true

var points = 10
var tile = Vector2i(9, 0)
var color = Color.WHITE

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D
@onready var break_particles = $BreakParticles


func _ready():
	# Show the tile of tilemap_packed.png that Main chose for this row.
	sprite.region_rect = Rect2(tile.x * TILE_SIZE, tile.y * TILE_SIZE, TILE_SIZE, TILE_SIZE)
	break_particles.color = color


func hit():
	# The ball cannot hit this brick again.
	collision_shape.set_deferred("disabled", true)
	destroyed.emit(points)
	if juice_particles:
		break_particles.restart()

	# Flash white, grow, then fade away.
	sprite.modulate = Color(4, 4, 4)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.08)
	tween.parallel().tween_property(sprite, "scale", Vector2(1.3, 1.3), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.12)
	tween.tween_interval(0.5)
	tween.tween_callback(queue_free)
