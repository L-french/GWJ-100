extends Node

@onready var pause_menu_scene: PackedScene = load(
	"res://addons/glasswing_menus/pause_menu/pause_menu.tscn"
)
@onready var settings_menu_scene: PackedScene = load(
	"res://addons/glasswing_menus/settings_menu/settings_menu.tscn"
)

# TODO: should we decouple the menus so they don't break if one is disabled?
# Would require injecting the settings menu into the pause menu after boot up
@onready var menu_canvas = CanvasLayer.new()

var pause_menu: Node
var settings_menu: Node


func _ready() -> void:
	menu_canvas.follow_viewport_enabled = true
	menu_canvas.layer = 1000
	add_child(menu_canvas)

	pause_menu = pause_menu_scene.instantiate()
	menu_canvas.add_child(pause_menu)
	settings_menu = settings_menu_scene.instantiate()
	menu_canvas.add_child(settings_menu)
