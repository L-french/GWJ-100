class_name Manual extends PanelContainer

var dragging := false
var drag_initial_position := Vector2.ZERO

var pages: Array[ManualPage] = [
	load("res://data/01_intro_page.tres"),
	load("res://data/01_intro_page.tres"),
	load("res://data/01_intro_page.tres"),
]
var page_index := 0

@onready var contents: RichTextLabel = %Contents
@onready var left_button: Button = %LeftButton
@onready var right_button: Button = %RightButton


func update_visuals() -> void:
	contents.text = pages[page_index].contents
	left_button.disabled = page_index == 0
	right_button.disabled = page_index == pages.size() - 1
	RunData.state.last_manual_page = page_index


func _ready() -> void:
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
			global_position += event.relative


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
