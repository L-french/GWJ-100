extends Control

@onready var win_label: Label = %WinLabel
@onready var score_label: Label = %ScoreLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	win_label.text = "Winner!" if RunData.state.run_won else "Too slow!"
	score_label.text = "Score: %d" % RunData.state.score


func _on_return_button_pressed() -> void:
	RunData.new_run()
	SceneChanger.change_scene_to_file("uid://c5ntwkwb28bn8")
