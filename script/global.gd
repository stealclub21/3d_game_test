extends Node


var menu_toggled: bool = false
var current_object: RigidBody3D

func _ready() -> void:
	menu_toggled = false


func _process(_delta: float) -> void:
	toggle_menu()


func toggle_menu():
	if Input.is_action_just_pressed("ESC"):
		if menu_toggled:
			menu_toggled = false
		else:
			menu_toggled = true
	change_mouse_visibility()


func change_mouse_visibility():
	if not menu_toggled:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
