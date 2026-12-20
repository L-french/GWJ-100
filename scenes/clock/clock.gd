extends MarginContainer

const TIME_LIMIT = 10 * 60 * 1000

@onready var label: Label = %Label


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var milis_remaining := TIME_LIMIT - (Time.get_ticks_msec() - RunData.state.clock_start)
	var minutes_remaining: int = floor(milis_remaining / 1000.0 / 60.0)
	var seconds_remaining: int = int(milis_remaining / 1000.0) % 60
	label.text = "%d:%02d" % [minutes_remaining, seconds_remaining]

	if milis_remaining <= 0:
		SceneChanger.change_scene_to_file("uid://dmaemjxmrhg48")
