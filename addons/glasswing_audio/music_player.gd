extends Node

const ATTENUATED_LEVEL = 0.6
const UNATTENUATED_LEVEL = 1.0

@onready var music_scene: PackedScene = preload("res://addons/glasswing_audio/music_stream.tscn")

var music_stream: AudioStreamPlayer
# var target_level := 1.0:
# 	set(val):
# 		target_level = val
# 		if is_instance_valid(music_stream):
# 			music_stream.volume_linear = val

var tween: Tween


func crossfade_into(stream: AudioStream, length := 2.0, overlap := 0.0):
	var new_stream: AudioStreamPlayer = music_scene.instantiate()
	new_stream.stream = stream
	new_stream.volume_linear = 0.0
	add_child(new_stream)
	new_stream.play()

	if is_instance_valid(music_stream):
		if tween:
			tween.kill()
		tween = create_tween()
		tween.tween_property(music_stream, "volume_linear", 0.0, length / 2 + overlap / 2)
		tween.tween_callback(music_stream.queue_free)

	music_stream = new_stream

	var new_tween = create_tween()
	new_tween.tween_interval(length / 2 - overlap / 2)
	new_tween.tween_property(
		music_stream,
		"volume_linear",
		get_target_level(),
		length / 2 + overlap / 2,
	)


func play_music(stream: AudioStream):
	if is_instance_valid(music_stream):
		music_stream.stream = stream
		music_stream.play()


func _on_scene_changed():
	if get_tree().current_scene is Level:
		if get_target_level() != music_stream.volume_linear:
			if tween:
				tween.kill()
			tween = create_tween()
			tween.tween_property(music_stream, "volume_linear", get_target_level(), 1.0)


func get_target_level():
	if get_tree().current_scene is Level:
		return ATTENUATED_LEVEL if get_tree().current_scene.attenuate_music else UNATTENUATED_LEVEL
	return 1.0


func _ready() -> void:
	music_stream = music_scene.instantiate()
	add_child(music_stream)

	get_tree().scene_changed.connect(_on_scene_changed)
