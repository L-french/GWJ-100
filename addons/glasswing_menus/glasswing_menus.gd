@tool
extends EditorPlugin

const MENU_NAME = "PopupMenus"


func _enable_plugin() -> void:
	add_autoload_singleton(MENU_NAME, "res://addons/glasswing_menus/autoload/popup_menus.gd")


func _disable_plugin() -> void:
	remove_autoload_singleton(MENU_NAME)
