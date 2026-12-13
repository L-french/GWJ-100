extends Node2D

signal safe_cracked()

@onready var code_label: Label = %CodeLabel
@onready var reset_button: Button = %ResetButton

@export var target_code: Vector3i

var current_code := Vector3i.ZERO
var code_position := 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_dial_segment_changed(new_segment: int, direction: Dial.Direction) -> void:
	# Update which part of the code is being entered:
	match code_position:
		0:
			if current_code.x > 0 and direction == Dial.Direction.CCW:
				code_position = 1
		1:
			if current_code.y > 0 and direction == Dial.Direction.CW:
				code_position = 2

	# Change the relevant portion of the code
	match code_position:
		0:
			if direction == Dial.Direction.CW:
				current_code.x = new_segment
		1:
			if direction == Dial.Direction.CCW:
				current_code.y = new_segment
		2:
			if direction == Dial.Direction.CW:
				current_code.z = new_segment

	update_label(current_code)

	if current_code == target_code:
		safe_cracked.emit()


func update_label(value: Vector3i) -> void:
	var x: String = "#" if value.x == 0 else "%d" % value.x
	var y: String = "#" if value.y == 0 else "%d" % value.y
	var z: String = "#" if value.z == 0 else "%d" % value.z

	code_label.text = "%s-%s-%s" % [x, y, z]


func _on_reset_button_pressed() -> void:
	current_code = Vector3i.ZERO
	code_position = 0
	update_label(current_code)
