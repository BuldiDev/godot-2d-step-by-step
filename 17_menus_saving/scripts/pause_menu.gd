extends CanvasLayer

var can_pause = true

@onready var panel = $Overlay/Panel
@onready var resume_button = $Overlay/Panel/Menu/ResumeButton


func _ready():
	hide()


func _unhandled_input(event):
	if event.is_action_pressed("pause") and can_pause:
		if get_tree().paused:
			Game.play_back()
			resume()
		else:
			Game.play_confirm()
			open()
		get_viewport().set_input_as_handled()


func open():
	get_tree().paused = true
	show()
	resume_button.grab_focus()
	# Pop the panel in
	panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	panel.scale = Vector2(0.8, 0.8)
	var tween = create_tween()
	tween.tween_property(panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func resume():
	get_tree().paused = false
	hide()


func _on_resume_button_pressed():
	resume()


func _on_main_menu_button_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
