extends Node2D

signal safe_cracked()

const number_lines: Array[Array] = [
	[0, 1, 2, 4, 5, 6], # 0
	[2, 5], # 1
	[0, 2, 3, 4, 6], # 2
	[0, 2, 3, 5, 6], # 3
	[1, 2, 3, 5], # 4
	[0, 1, 3, 5, 6], # 5
	[0, 1, 3, 4, 5, 6], # 6
	[0, 2, 5], # 7
	[0, 1, 2, 3, 4, 5, 6], # 8
	[0, 1, 2, 3, 5], # 9
]

@onready var logos: Array[TextureRect] = [%EverStashLogo, %SmithsonsLogo, %LoktLogo]

@onready var number_label: Label = %NumberLabel
@onready var number_display: Control = %NumberDisplay
@onready var note_label: Label = %NoteLabel
@onready var reset_button: TextureButton = %ResetButton
@onready var closed_node: Node2D = %Closed
@onready var closed_ui: CanvasLayer = %ClosedUI
@onready var dial: Dial = %Dial
@onready var treasure_collect_label: Label = %TreasureCollectLabel

@onready var noise_sprite: Sprite2D = %NoiseSprite
var _noise_tween: Tween

@export var target_code: Array[int]

var current_code: Array[int]
var _last_direction: Dial.Direction = Dial.Direction.NONE

var _opened := false
var _click_positions: Array[int] = []

# TODOs:
# - Instead of checking for the correct combo every new tick, add a "Open" button
# (this makes it so the last digit can't be brute forced by spinning the dial 360 degrees)
# - Treasure & collection


func animate_click() -> void:
	AudioBus.click_player.play()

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

		for i in range(logos.size()):
			logos[i].visible = i == int(def.tier)

		if RunData.state.last_safe.treasure == 0:
			%TreasureButton.visible = false
		if RunData.state.last_safe.note == "":
			%NoteButton.visible = false

	if _opened:
		closed_node.visible = false
		closed_ui.visible = false

	refresh_click_positions()


func _on_dial_segment_changed(new_segment: int, direction: Dial.Direction) -> void:
	if direction >= 0 and direction != _last_direction:
		if current_code.size() == 3:
			current_code.pop_front()
		current_code.push_back(new_segment)
	else:
		if current_code.is_empty():
			current_code.push_back(0)
		current_code[current_code.size() - 1] = new_segment

	_last_direction = direction
	update_label(current_code)

	refresh_click_positions()
	if _click_positions.has(new_segment):
		animate_click()

	# if current_code == target_code:
	# 	safe_cracked.emit()


func refresh_click_positions() -> void:
	_click_positions.clear()

	if RunData.state.last_safe:
		if (
			RunData.state.last_safe.tier == RunData.SafeDefinition.Tier.ONE
			or RunData.state.last_safe.tier == RunData.SafeDefinition.Tier.THREE
		):
			return

	var target_index := 0
	if current_code.size() > 1 and current_code[0] == target_code[0]:
		target_index = 1
	if current_code.size() > 2 and current_code[1] == target_code[1]:
		target_index = 2

	match target_code[target_index]:
		0:
			_click_positions = []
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
		7:
			_click_positions = [1, 2, 3, 4, 5, 6, 7]
		8:
			_click_positions = [1, 2, 3, 4, 5, 6, 7, 8]
		9:
			_click_positions = [1, 2, 3, 4, 5, 6, 7, 8, 9]


func update_label(values: Array[int]) -> void:
	for i in range(3):
		var v: int = 0
		if values.size() > i:
			v = values[i]
		var num: Control = number_display.get_child(i)
		for l in range(7):
			var line: TextureRect = num.get_child(l)
			line.visible = number_lines[v].has(l)


func _on_reset_button_pressed() -> void:
	dial.rotation = 0.0
	dial.current_segment = 0
	_last_direction = Dial.Direction.NONE
	current_code = []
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


func _on_treasure_button_pressed() -> void:
	if RunData.state.last_safe:
		treasure_collect_label.text = "+%d" % RunData.state.last_safe.treasure
		RunData.state.score += RunData.state.last_safe.treasure
		RunData.state.last_safe.treasure = 0
	AudioBus.treasure_player.play()

	%TreasureButton.disabled = true
	treasure_collect_label.visible = true
	var tween := treasure_collect_label.create_tween()
	tween.tween_property(
		treasure_collect_label,
		"position",
		treasure_collect_label.position - Vector2(0, 30),
		1.0,
	)
	await tween.finished
	%TreasureButton.queue_free()


func _on_note_button_pressed() -> void:
	%NoteBackground.visible = not %NoteBackground.visible


func _on_submit_button_pressed() -> void:
	if current_code == target_code:
		safe_cracked.emit()
