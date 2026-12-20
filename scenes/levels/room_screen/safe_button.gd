class_name SafeButton extends Button

@onready var number_label: Label = %NumberLabel
@onready var closed_tex_rect: TextureRect = %ClosedTextureRect
@onready var open_tex_rect: TextureRect = %OpenTextureRect

@export var label_text: String: set = _set_label_text
@export var open: bool = false: set = _set_safe_open


func _set_label_text(value: String) -> void:
	label_text = value
	number_label.text = value


func _set_safe_open(value: bool) -> void:
	open = value
	closed_tex_rect.visible = not value
	number_label.visible = not value
	open_tex_rect.visible = value
