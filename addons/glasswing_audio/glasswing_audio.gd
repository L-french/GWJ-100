@tool
extends EditorPlugin

const MUSIC_PLAYER_NAME = "MusicPlayer"


func _enable_plugin() -> void:
	add_autoload_singleton(MUSIC_PLAYER_NAME, "res://addons/glasswing_audio/music_player.gd")


func _disable_plugin() -> void:
	remove_autoload_singleton(MUSIC_PLAYER_NAME)
