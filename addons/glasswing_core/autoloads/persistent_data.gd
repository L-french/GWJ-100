extends Node

var state := PersistentState.new()
var _storage_path := "user://persistent.tres"


func save():
	if OS.has_feature("editor"):
		return

	ResourceSaver.save(state, _storage_path)


func _ready() -> void:
	if OS.has_feature("editor"):
		return

	if ResourceLoader.exists(_storage_path):
		var disk_state = ResourceLoader.load(_storage_path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if disk_state is PersistentState:
			state = disk_state


class PersistentState extends Resource:
	# TODO: should this be a dictionary? Would enable safer serialization
	var main_audio_vol := 1.0
