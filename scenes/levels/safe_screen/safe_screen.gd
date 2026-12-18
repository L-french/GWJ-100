extends Node2D

signal safe_cracked()

@onready var number_label: Label = %NumberLabel
@onready var code_label: Label = %CodeLabel
@onready var note_label: Label = %NoteLabel
@onready var reset_button: Button = %ResetButton
@onready var closed_node: Node2D = %Closed
@onready var closed_ui: CanvasLayer = %ClosedUI

@export var target_code: Vector3i

var current_code := Vector3i.ZERO
var code_position := 0

var _opened := false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if RunData.state.last_safe:
		var def := RunData.state.last_safe
		target_code = def.code
		number_label.text = "#%02d" % def.number
		note_label.text = def.note
		_opened = def.is_opened

	if _opened:
		closed_node.visible = false
		closed_ui.visible = false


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


func _on_safe_cracked() -> void:
	print("Opened!")
	closed_node.visible = false
	closed_ui.visible = false

	# TODO: We probably want an easier way of getting a safe of a particular number
	for safe in RunData.state.layout.safes:
		if safe.number == RunData.state.last_safe.number:
			safe.is_opened = true

	if RunData.state.last_safe.is_goal:
		RunData.state.is_escape_possible = true


func _on_return_button_pressed() -> void:
	SceneChanger.change_scene_to_file("uid://b7u1eu6resxxw")
