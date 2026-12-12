extends Control

@onready var loading_label: Label = %LoadingLabel

var animation_delay := 0.3


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween := create_tween()
	tween.tween_callback(
		func() -> void:
			loading_label.text = "Loading",
	)
	tween.tween_interval(animation_delay)
	tween.tween_callback(
		func() -> void:
			loading_label.text = "Loading.",
	)
	tween.tween_interval(animation_delay)
	tween.tween_callback(
		func() -> void:
			loading_label.text = "Loading..",
	)
	tween.tween_interval(animation_delay)
	tween.tween_callback(
		func() -> void:
			loading_label.text = "Loading...",
	)
	tween.tween_interval(animation_delay)
	tween.set_loops()
