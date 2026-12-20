extends Control

@onready var dial: Sprite2D = %DialBackground


func _ready() -> void:
	# We don't want a quit button when playing in a web browser
	if OS.has_feature("web"):
		%QuitButton.queue_free()


func _process(delta: float) -> void:
	dial.rotation_degrees += delta * 20


func _on_start_button_pressed() -> void:
	RunData.new_run()
	SceneChanger.change_scene_to_file("uid://b7u1eu6resxxw")


func _on_options_button_pressed() -> void:
	PopupMenus.settings_menu.show()


func _on_quit_button_pressed() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()
