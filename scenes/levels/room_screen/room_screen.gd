extends Node2D

signal safe_selected(safe_num: int)

@export var rows := 5
@export var columns := 5

@onready var safe_button: PackedScene = load("uid://cxrc4eno5xeis")
@onready var safe_container: GridContainer = %SafeContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Delete reference button, since it's just for the editor
	%SafeButton.queue_free()
	%RopeButton.visible = RunData.state.is_escape_possible

	for def in RunData.state.layout.safes:
		var callback := func() -> void:
			safe_selected.emit(def.number)
		var button: Button = safe_button.instantiate()
		button.text = "%02d" % def.number
		if def.is_opened:
			button.text += " (open)"
		match def.tier:
			RunData.SafeDefinition.Tier.ONE:
				button.self_modulate = Color.GREEN
			RunData.SafeDefinition.Tier.TWO:
				button.self_modulate = Color.BLUE
			RunData.SafeDefinition.Tier.THREE:
				button.self_modulate = Color.RED
		button.pressed.connect(callback)
		safe_container.add_child(button)


func _on_safe_selected(safe_num: int) -> void:
	for safe in RunData.state.layout.safes:
		if safe.number == safe_num:
			RunData.state.last_safe = safe
			SceneChanger.change_scene_to_file("uid://6uj1w03nx6w8")


func _on_rope_button_pressed() -> void:
	RunData.state.run_won = true
	SceneChanger.change_scene_to_file("uid://dmaemjxmrhg48")
