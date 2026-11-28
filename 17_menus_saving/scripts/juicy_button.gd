extends Button

# A menu button that follows the mouse with the keyboard focus and pops when focused

@export var pop_scale = 1.08
@export var is_back_button = false


func _ready():
	mouse_entered.connect(grab_focus)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	pressed.connect(_on_pressed)


func _on_focus_entered():
	pivot_offset_ratio = Vector2(0.5, 0.5)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(pop_scale, pop_scale), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Game.play_click(1.2)


func _on_focus_exited():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)


func _on_pressed():
	if is_back_button:
		Game.play_back()
	else:
		Game.play_confirm()
