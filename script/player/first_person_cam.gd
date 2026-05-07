extends Node3D


@export var sensitivity: float = 0.2
@onready var camera: Camera3D = $Camera3D
@onready var ray_cast_3d: RayCast3D = $Camera3D/RayCast3D


var target

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not Global.menu_toggled:
		get_parent().rotate_y(deg_to_rad(-event.relative.x * sensitivity))
		rotate_x(deg_to_rad(-event.relative.y * sensitivity))
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))


func _physics_process(_delta: float) -> void:
	if ray_cast_3d.is_colliding():
		target = ray_cast_3d.get_collider()
		if target and target.has_method("holdable"):
			Global.current_object = target
		if target and not target.has_method("holdable"):
			Global.current_object = null
	else:
		Global.current_object = null
