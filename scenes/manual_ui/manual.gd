class_name Manual extends Control

var dragging := false
var drag_initial_position := Vector2.ZERO

var pages: Array[Control]
var page_index := 0

@onready var left_button: TextureButton = %LeftButton
@onready var right_button: TextureButton = %RightButton
@onready var pages_container: Control = %Pages


func update_visuals() -> void:
	left_button.disabled = page_index == 0
	right_button.disabled = page_index == pages.size() - 1
	RunData.state.last_manual_page = page_index
	for p in pages:
		p.visible = p.get_index() == page_index


func _ready() -> void:
	for child in pages_container.get_children():
		if child is Control:
			pages.push_back(child)
	update_visuals()


func _gui_input(event: InputEvent) -> void:
	if event.is_action("manual_drag"):
		if event.is_pressed():
			dragging = true
			drag_initial_position = get_global_mouse_position()
		else:
			dragging = false
	elif event is InputEventMouseMotion:
		if dragging:
			global_position = (global_position + event.relative).clamp(Vector2.ZERO, get_viewport_rect().size - size)


func _on_right_button_pressed() -> void:
	page_index = posmod(page_index + 1, pages.size())
	update_visuals()


func _on_left_button_pressed() -> void:
	page_index = posmod(page_index - 1, pages.size())
	update_visuals()


func _on_close_button_pressed() -> void:
	visible = false


func _on_toggle_button_pressed() -> void:
	visible = not visible
