extends PanelContainer


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().current_scene is Level and get_tree().current_scene.pausable:
		if event.is_action_pressed("pause"):
			if visible:
				get_tree().paused = false
				visible = false
			else:
				get_tree().paused = true
				visible = true


func _on_quit_button_pressed() -> void:
	pass # Replace with function body.


func _on_options_button_pressed() -> void:
	PopupMenus.settings_menu.show()
	if not PopupMenus.settings_menu.closed.is_connected(_on_settings_closed):
		PopupMenus.settings_menu.closed.connect(_on_settings_closed)


func _on_resume_button_pressed() -> void:
	visible = false
	get_tree().paused = true


func _on_scene_changed():
	if visible:
		get_tree().paused = false
		visible = false


func _ready() -> void:
	get_tree().scene_changed.connect(_on_scene_changed)
	%ResumeButton.grab_focus(true)


func _on_settings_closed():
	if visible:
		%ResumeButton.grab_focus(true)
