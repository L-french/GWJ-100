extends PanelContainer

signal closed()

# @onready var window_mode_button: OptionButton = %WindowModeButton
@onready var main_vol_slider: Slider = %MainVolSlider
@onready var sfx_vol_slider: Slider = %SFXVolSlider
@onready var music_vol_slider: Slider = %MusicVolSlider


func show() -> void:
	visible = true
	# window_mode_button.grab_focus(true)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# TODO: Restore from persistentdata
	pass # Replace with function body.


func _on_music_vol_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), value)


func _on_sfx_vol_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), value)


func _on_main_vol_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), value)

# func _on_window_mode_button_item_selected(index: int) -> void:
# 	var text = window_mode_button.get_item_text(index)
# 	match text:
# 		"Exclusive Fullscreen":
# 			get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN
# 		"Windowed":
# 			get_window().mode = Window.MODE_MAXIMIZED
# 		_:
# 			get_window().mode = Window.MODE_FULLSCREEN


func _on_close_button_pressed() -> void:
	visible = false
	closed.emit()


func _on_vsync_button_toggled(toggled_on: bool) -> void:
	var mode = DisplayServer.VSYNC_ENABLED if toggled_on else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(mode)
