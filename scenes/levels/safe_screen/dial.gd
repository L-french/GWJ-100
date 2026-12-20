class_name Dial extends Node2D

enum Direction {
	NONE = -1,
	CW,
	CCW,
}

@export var segment_count := 10
@export var segment_offset_degrees := 0.0

signal angle_changed(new_angle: float)
signal segment_changed(new_segment: int, direction: Direction)

var _dragging := false
var _start_angle := 0.0

var current_segment: int = 0


func _ready() -> void:
	_recalculate_segment(_start_angle, _start_angle, false)


func _recalculate_segment(last_angle: float, new_angle: float, notify := true) -> void:
	var dir: Direction = Direction.CW if last_angle > new_angle else Direction.CCW
	last_angle = fposmod(last_angle, TAU)
	new_angle = fposmod(new_angle, TAU)
	var crossed_start: bool = last_angle < new_angle if dir == Direction.CW else last_angle > new_angle
	
	var passed_ticks: Array[int]
	for i in range(segment_count):
		var tick_angle: float = TAU / segment_count * i + deg_to_rad(segment_offset_degrees)
		var within_range: bool = tick_angle >= min(last_angle, new_angle) and tick_angle <= max(last_angle, new_angle)
		if crossed_start: within_range = not within_range
		if within_range:
			passed_ticks.push_back((segment_count - i) % 10)
	
	var segment: int = current_segment
	if not passed_ticks.is_empty():
		if dir == Direction.CW:
			segment = passed_ticks.front()
		else:
			segment = passed_ticks.back()
		
		if segment != current_segment and notify:
			segment_changed.emit(segment, dir)
	
	current_segment = segment


func _input(event: InputEvent) -> void:
	if event.is_action("lock_drag"):
		_dragging = event.is_pressed()
		if _dragging:
			_start_angle = get_local_mouse_position().angle()

	elif _dragging and (event is InputEventMouseMotion or event is InputEventScreenDrag):
		var old_angle := rotation
		look_at(to_global(get_local_mouse_position().rotated(-1 * _start_angle)))
		_recalculate_segment(old_angle, rotation)
		if old_angle != rotation:
			angle_changed.emit(rotation)
