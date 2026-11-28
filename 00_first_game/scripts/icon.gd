extends Sprite2D

# How fast the icon spins, in radians per second.
var rotation_speed = 2.0


# Called once, when the node enters the scene tree.
func _ready():
	print("The game has started.")


# Called every frame. delta is the time since the previous frame.
func _process(delta):
	rotation += rotation_speed * delta
