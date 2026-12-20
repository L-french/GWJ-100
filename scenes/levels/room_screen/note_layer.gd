extends CanvasLayer

const NOTE_OPEN_POSITION := Vector2(87.0, 66.0)
const NOTE_CLOSED_POSITION := Vector2(87.0, 492.0)

@onready var screen_blocker: Panel = %ScreenBlocker
@onready var starting_note_button: Button = %StartingNoteButton

var _open: bool = false


func _ready() -> void:
	if RunData.state.starting_note_read == false:
		_open_note(false)
		RunData.state.starting_note_read = true


func _open_note(animate: bool = true) -> void:
	if _open: return
	_open = true
	
	starting_note_button.offset_transform_position = Vector2.ZERO
	screen_blocker.show()
	if animate:
		var tween := create_tween().set_ease(Tween.EASE_IN)
		tween.tween_property(starting_note_button, "position", NOTE_OPEN_POSITION, 0.2)
	else:
		starting_note_button.position = NOTE_OPEN_POSITION


func _close_note(animate: bool = true) -> void:
	if not _open: return
	_open = false
	
	screen_blocker.hide()
	if animate:
		var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(starting_note_button, "position", NOTE_CLOSED_POSITION, 0.2)
	else:
		starting_note_button.position = NOTE_CLOSED_POSITION


func _on_screen_blocker_gui_input(event: InputEvent) -> void:
	var blocker_clicked: bool = false
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			blocker_clicked = true
	elif event is InputEventScreenTouch:
		blocker_clicked = true
	
	if blocker_clicked:
		_close_note()


func _on_starting_note_button_pressed() -> void:
	_open_note()


func _on_starting_note_button_mouse_entered() -> void:
	if _open: return
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(starting_note_button, "offset_transform_position", Vector2(0.0, -20.0), 0.2)


func _on_starting_note_button_mouse_exited() -> void:
	if _open: return
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(starting_note_button, "offset_transform_position", Vector2.ZERO, 0.2)
