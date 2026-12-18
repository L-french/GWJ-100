extends Node

@onready var loading_screen: PackedScene = preload("uid://6ocv24afkn4")
@onready var loading_fade: PackedScene = preload("uid://bapwsvncqbfyv")

signal scene_changed(new_node: Node)


func change_scene_to_file(path: String, fade_length := 0.0, pause_scene := true) -> void:
	var err := ResourceLoader.load_threaded_request(path)
	if err:
		push_error("Could not load scene: ", path, ". Reason: ", error_string(err))
		return

	var old_process_mode := get_tree().current_scene.process_mode
	if pause_scene:
		get_tree().current_scene.process_mode = Node.PROCESS_MODE_DISABLED
	if fade_length > 0.0:
		await _fade_out(fade_length)

	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
		get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(path))
	else:
		get_tree().change_scene_to_packed(loading_screen)
		var new_scene: PackedScene = ResourceLoader.load_threaded_get(path)
		get_tree().change_scene_to_packed(new_scene)

	scene_changed.emit(get_tree().current_scene)

	if fade_length > 0.0:
		await _fade_in(fade_length)
	# if pause_scene:
	# 	get_tree().current_scene.process_mode = old_process_mode


func _fade_in(length: float) -> void:
	var fade: CanvasLayer = loading_fade.instantiate()
	fade.get_node("ColorRect").modulate.a = 1.0
	scene_changed.connect(fade.queue_free.unbind(1))
	add_child(fade)

	var tween_in := get_tree().create_tween()
	tween_in.tween_property(fade.get_node("ColorRect"), "modulate:a", 0.0, length)
	await tween_in.finished


func _fade_out(length: float) -> void:
	var fade: CanvasLayer = loading_fade.instantiate()
	scene_changed.connect(fade.queue_free.unbind(1))
	add_child(fade)

	var tween_out := get_tree().create_tween()
	tween_out.tween_property(fade.get_node("ColorRect"), "modulate:a", 1.0, length)
	await tween_out.finished
