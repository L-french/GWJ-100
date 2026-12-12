extends Node

signal input_method_changed(is_controller: bool)

var using_controller := false:
	set(val):
		if val != using_controller:
			input_method_changed.emit(val)
		using_controller = val


func set_input_method(controller: bool):
	using_controller = controller
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if controller else Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if using_controller:
		if (
			(event is InputEventKey and event.is_pressed())
			or (event is InputEventMouseMotion and event.screen_velocity.length_squared() > 1000)
		):
			set_input_method(false)
	else:
		if event is InputEventJoypadButton:
			set_input_method(true)
