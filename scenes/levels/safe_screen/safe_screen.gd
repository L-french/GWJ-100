extends Node2D

signal safe_cracked()

@onready var number_label: Label = %NumberLabel
@onready var code_label: Label = %CodeLabel
@onready var note_label: Label = %NoteLabel
@onready var reset_button: Button = %ResetButton
@onready var closed_node: Node2D = %Closed
@onready var closed_ui: CanvasLayer = %ClosedUI

@onready var noise_sprite: Sprite2D = %NoiseSprite
var _noise_tween: Tween

@export var target_code: Vector3i

var current_code := Vector3i.ZERO
var code_position := 0

var _opened := false
var _click_positions: Array[int] = []

# TODOs:
# - Instead of checking for the correct combo every new tick, add a "Open" button
# (this makes it so the last digit can't be brute forced by spinning the dial 360 degrees)
# - Treasure & collection


func animate_click() -> void:
	if _noise_tween:
		_noise_tween.kill()
	_noise_tween = create_tween() \
			.set_ease(Tween.EASE_OUT) \
			.set_trans(Tween.TRANS_EXPO) \
			.set_parallel()
	noise_sprite.self_modulate.a = 1.0
	var inital_pos := noise_sprite.position
	var initial_scale := noise_sprite.scale

	noise_sprite.position += Vector2(10, -10)
	noise_sprite.scale = Vector2(initial_scale.x * 1.1, initial_scale.y * 1.1)

	_noise_tween.tween_property(noise_sprite, "self_modulate:a", 0.0, 0.5)
	_noise_tween.tween_property(noise_sprite, "position", inital_pos, 0.5)
	_noise_tween.tween_property(noise_sprite, "scale", initial_scale, 0.5)
	await _noise_tween.finished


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
	refresh_click_positions()
	if _click_positions.has(new_segment):
		animate_click()

	if current_code == target_code:
		safe_cracked.emit()


func refresh_click_positions() -> void:
	_click_positions.clear()
	var target: int
	match code_position:
		0:
			target = target_code.x
		1:
			target = target_code.y
		_:
			target = target_code.z

	match target:
		1:
			_click_positions = [1]
		2:
			_click_positions = [1, 4]
		3:
			_click_positions = [1, 3, 5]
		4:
			_click_positions = [2, 3, 5, 6]
		5:
			_click_positions = [1, 2, 3, 4, 5]
		6:
			_click_positions = [1, 2, 3, 4, 5, 6]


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
