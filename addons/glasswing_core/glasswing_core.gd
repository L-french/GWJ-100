@tool
extends EditorPlugin

const RUNDATA_NAME = "RunData"
const PERSISTENTDATA_NAME = "PersistentData"


func _enable_plugin() -> void:
	# add_custom_type("Level", "Node", "res://addons/glasswing_core/classes/level.gd")
	add_autoload_singleton(RUNDATA_NAME, "res://addons/glasswing_core/autoloads/run_data.gd")
	add_autoload_singleton(
		PERSISTENTDATA_NAME,
		"res://addons/glasswing_core/autoloads/persistent_data.gd",
	)


func _disable_plugin() -> void:
	# Remove autoloads here.
	remove_autoload_singleton(PERSISTENTDATA_NAME)
	remove_autoload_singleton(RUNDATA_NAME)
