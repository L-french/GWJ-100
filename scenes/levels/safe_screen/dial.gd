class_name Dial extends Node2D

enum Direction {
	CW,
	CCW,
}

@export var segment_count := 6
@export var segment_offset_degrees := 0.0

signal angle_changed(new_angle: float)
signal segment_changed(new_segment: int, direction: Direction)

var _dragging := false
var _start_angle := 0.0

var current_segment: int


func _ready() -> void:
	_recalculate_segment(false)


func _recalculate_segment(notify := true) -> void:
	var normalized_rotation: float = (
		fmod(rotation_degrees, 360)
		if rotation_degrees >= 0
		else 360 + fmod(rotation_degrees, 360)
	)
	var segment: int = segment_count - floor(
		(normalized_rotation + segment_offset_degrees) / 360 * segment_count
	)

	if segment != current_segment and notify:
		segment_changed.emit(segment, get_direction(current_segment, segment))

	current_segment = segment


func _input(event: InputEvent) -> void:
	if event.is_action("lock_drag"):
		_dragging = event.is_pressed()
		if _dragging:
			_start_angle = get_local_mouse_position().angle()

	elif _dragging and (event is InputEventMouseMotion or event is InputEventScreenDrag):
		var old_angle := rotation
		look_at(to_global(get_local_mouse_position().rotated(-1 * _start_angle)))
		_recalculate_segment()
		if old_angle != rotation:
			angle_changed.emit(rotation)


func get_direction(old_segment: int, new_segment: int) -> Direction:
	var cw_distance = posmod(new_segment - old_segment, segment_count)
	var ccw_distance = segment_count - cw_distance

	if cw_distance < ccw_distance:
		return Direction.CW
	else:
		return Direction.CCW
