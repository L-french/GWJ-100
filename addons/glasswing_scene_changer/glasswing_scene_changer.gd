@tool
extends EditorPlugin

const SCENE_CHANGER_NAME = "SceneChanger"


func _enable_plugin() -> void:
	add_autoload_singleton(
		SCENE_CHANGER_NAME,
		"res://addons/glasswing_scene_changer/autoloads/scene_changer.gd",
	)


func _disable_plugin() -> void:
	remove_autoload_singleton(SCENE_CHANGER_NAME)
