extends Node2D

const OUTLINE_COLORS = [Color("#EF5B5B"), Color("#478CBF"), Color("#F7B538"), Color("#2B2541")]
# The three sprites are drawn twice as large as their textures.
const SPRITE_SCALE = Vector2(2, 2)

@export var flash_duration = 0.25
@export var dissolve_duration = 1.2
@export var crt_duration = 0.4
@export var squash_enabled = true

var outline_index = 0
var dissolved = false
var crt_on = false
var dissolve_tween

@onready var flash_ship = $FlashShip
@onready var outline_hero = $OutlineHero
@onready var dissolve_coin = $DissolveCoin
@onready var crt = $CRTLayer/CRT


func _unhandled_input(event):
	if event.is_action_pressed("flash"):
		flash()
	elif event.is_action_pressed("outline_color"):
		next_outline_color()
	elif event.is_action_pressed("dissolve"):
		toggle_dissolve()
	elif event.is_action_pressed("crt"):
		toggle_crt()


func flash():
	# Start completely white, then fade back to the normal colors.
	flash_ship.material.set_shader_parameter("flash_amount", 1.0)
	var tween = create_tween()
	tween.tween_property(flash_ship, "material:shader_parameter/flash_amount", 0.0, flash_duration)
	squash(flash_ship)


func next_outline_color():
	# Go to the next color of the list, and back to the first after the last.
	outline_index = (outline_index + 1) % OUTLINE_COLORS.size()
	outline_hero.material.set_shader_parameter("outline_color", OUTLINE_COLORS[outline_index])
	squash(outline_hero)


func toggle_dissolve():
	dissolved = not dissolved
	var target = 0.0
	if dissolved:
		target = 1.0
	# Stop a dissolve that is still running before starting a new one.
	if dissolve_tween:
		dissolve_tween.kill()
	dissolve_tween = create_tween()
	dissolve_tween.tween_property(dissolve_coin, "material:shader_parameter/progress", target, dissolve_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func toggle_crt():
	crt_on = not crt_on
	var target = 0.0
	if crt_on:
		target = 1.0
	var tween = create_tween()
	tween.tween_property(crt, "material:shader_parameter/strength", target, crt_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func squash(sprite):
	if squash_enabled:
		# Squash the sprite, then let it wobble back to its normal shape.
		sprite.scale = SPRITE_SCALE * Vector2(1.25, 0.8)
		var tween = create_tween()
		tween.tween_property(sprite, "scale", SPRITE_SCALE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
