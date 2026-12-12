@tool
extends EditorPlugin

const SWITCHER_NAME := "InputSwitcher"


func _enable_plugin() -> void:
	add_autoload_singleton(SWITCHER_NAME, "res://addons/glasswing_input/input_switcher.gd")


func _disable_plugin() -> void:
	remove_autoload_singleton(SWITCHER_NAME)
